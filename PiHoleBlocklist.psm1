Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:DomainPattern = [regex]::new(
    '^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$',
    [System.Text.RegularExpressions.RegexOptions]::Compiled -bor [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
)
$script:ReservedDomains = [System.Collections.Generic.HashSet[string]]::new(
    [string[]]@('localhost', 'localhost.localdomain', 'broadcasthost', 'ip6-localhost', 'ip6-loopback'),
    [System.StringComparer]::OrdinalIgnoreCase
)

function ConvertTo-ListText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [object]$Content,

        [AllowEmptyString()]
        [string]$ContentType = ''
    )

    if ($Content -is [string]) {
        return $Content.TrimStart([char]0xFEFF)
    }

    if ($Content -isnot [byte[]]) {
        return ([string]$Content).TrimStart([char]0xFEFF)
    }

    $encoding = [System.Text.UTF8Encoding]::new($false, $true)
    if ($ContentType -match '(?i)charset\s*=\s*["'']?([^;"'']+)') {
        try {
            $encoding = [System.Text.Encoding]::GetEncoding($Matches[1].Trim())
        }
        catch {
            $encoding = [System.Text.UTF8Encoding]::new($false, $true)
        }
    }

    try {
        return $encoding.GetString($Content).TrimStart([char]0xFEFF)
    }
    catch [System.Text.DecoderFallbackException] {
        return [System.Text.Encoding]::Latin1.GetString($Content).TrimStart([char]0xFEFF)
    }
}

function Test-DomainName {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Domain
    )

    $address = $null
    if ([System.Net.IPAddress]::TryParse($Domain, [ref]$address)) {
        return $false
    }

    return -not $script:ReservedDomains.Contains($Domain) -and $script:DomainPattern.IsMatch($Domain)
}

function Get-DomainsFromContent {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Content,

        [ValidateSet('Auto', 'Hosts', 'Adblock', 'Domains')]
        [string]$Format = 'Auto'
    )

    $domains = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase
    )

    foreach ($rawLine in ($Content -split '\r?\n')) {
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line -match '^[#!\[]') {
            continue
        }

        $domain = $null
        if ($Format -in @('Auto', 'Hosts') -and $line -match '^(?:0\.0\.0\.0|127\.0\.0\.1)\s+(\S+)') {
            $domain = $Matches[1]
        }
        elseif ($Format -in @('Auto', 'Adblock') -and $line -match '^\|\|([^\^/$*]+)\^') {
            $domain = $Matches[1]
        }
        elseif ($Format -in @('Auto', 'Domains') -and $line -notmatch '\s') {
            $domain = $line
        }

        if ([string]::IsNullOrWhiteSpace($domain)) {
            continue
        }

        $domain = $domain.ToLowerInvariant().Trim('.')
        if (Test-DomainName -Domain $domain) {
            [void]$domains.Add($domain)
        }
    }

    return ,$domains
}

function Get-SourceProfileList {
    param([string]$Profiles)

    if ([string]::IsNullOrWhiteSpace($Profiles)) {
        return @()
    }

    return @($Profiles -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Get-SourceInventory {
    param([string]$Path)

    $rows = @(Import-Csv -LiteralPath $Path)
    if ($rows.Count -eq 0) {
        throw "Source CSV has no rows: $Path"
    }

    $requiredColumns = @(
        'Category', 'Source', 'URL', 'Enabled', 'Profiles', 'Format', 'Risk',
        'ExpectedDomains', 'MaxChangePercent', 'DisabledReason'
    )
    foreach ($column in $requiredColumns) {
        if ($column -notin $rows[0].PSObject.Properties.Name) {
            throw "Source CSV is missing required column: $column"
        }
    }

    return $rows
}

# Counted Adblock feeds provide a count in the leading comment header.
# Treat absent, malformed, duplicated, and overflowing declarations as invalid.
function Get-AdblockDeclaredEntryCount {
    param([string]$Content)

    $reader = [System.IO.StringReader]::new($Content)
    try {
        if ($reader.ReadLine() -cne '[Adblock Plus]') {
            return $null
        }

        $declaredCount = $null
        while ($null -ne ($line = $reader.ReadLine())) {
            $line = $line.Trim()
            if ($line.Length -eq 0) {
                continue
            }
            if (-not $line.StartsWith('!')) {
                break
            }
            if ($line -notmatch '^!\s*Number of entries\b') {
                continue
            }
            $declaration = [regex]::Match($line, '^!\s*Number of entries\s*:\s*([0-9]+)$', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            $candidate = 0L
            if ($null -ne $declaredCount -or
                -not $declaration.Success -or
                -not [long]::TryParse($declaration.Groups[1].Value, [ref]$candidate) -or
                $candidate -le 0) {
                return $null
            }
            $declaredCount = $candidate
        }
        return $declaredCount
    }
    finally {
        $reader.Dispose()
    }
}

function Get-ListResponse {
    param(
        [string]$Url,
        [int]$TimeoutSeconds,
        [ValidateRange(1, 10)]
        [int]$MaxAttempts,
        [ValidateSet('Auto', 'Hosts', 'Adblock', 'Domains', 'AdblockCounted')]
        [string]$Format,
        [ValidateScript({ $_ -gt 0 })]
        [long]$ExpectedDomains,
        [ValidateScript({ $_ -gt 0 -and $_ -le 1000 })]
        [double]$MaxChangePercent,
        [int]$MaxResponseBytes
    )

    # Validate configuration before any request; never retry local configuration errors.
    $sourceUri = $null
    if (-not [uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$sourceUri) -or
        $sourceUri.Scheme -notin @('http', 'https')) {
        throw 'Source URL must be an absolute HTTP or HTTPS URL.'
    }
    $lowerBound = [Math]::Max(1, [Math]::Ceiling($ExpectedDomains * (1 - ($MaxChangePercent / 100))))
    $upperBound = [Math]::Ceiling($ExpectedDomains * (1 + ($MaxChangePercent / 100)))
    # Host only: omit credentials, path, query, fragments and untrusted response text.
    $sourceHost = $sourceUri.DnsSafeHost
    $lastError = ''
    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        $response = $null
        try {
            $response = Invoke-WebRequest `
                -Uri $sourceUri `
                -TimeoutSec $TimeoutSeconds `
                -UserAgent 'PiHole-Blocklist/1.0' `
                -UseBasicParsing `
                -ErrorAction Stop
        }
        catch {
            $lastError = 'Transport or HTTP failure'
        }

        if ($null -ne $response) {
            $content = $response.Content
            $contentLength = if ($content -is [byte[]]) {
                $content.Length
            }
            else {
                [System.Text.Encoding]::UTF8.GetByteCount([string]$content)
            }
            if ($contentLength -gt $MaxResponseBytes) {
                throw "Source response exceeds MaxResponseBytes: host=$sourceHost ($contentLength bytes)"
            }

            $contentType = [string]($response.Headers['Content-Type'] | Select-Object -First 1)
            $text = if ($null -eq $content) { '' } else {
                ConvertTo-ListText -Content $content -ContentType $contentType
            }
            $parserFormat = if ($Format -eq 'AdblockCounted') { 'Adblock' } else { $Format }
            $parsed = Get-DomainsFromContent -Content $text -Format $parserFormat
            $payloadKind = if ([string]::IsNullOrWhiteSpace($text)) { 'empty' }
            elseif ($text -match '(?i)^\s*(?:429(?=\s|:|$)|too many requests\b)') { 'rate-limit' }
            elseif ($text -match '(?i)^\s*(?:[45]\d{2}(?=\s|:|$)|<!doctype\s+html\b|<html\b)') { 'error-page' }
            else { 'list' }

            $declaredDiagnostic = ''
            if ($payloadKind -eq 'list' -and $Format -eq 'AdblockCounted') {
                $declaredCount = Get-AdblockDeclaredEntryCount -Content $text
                if ($null -eq $declaredCount) {
                    $payloadKind = 'invalid-declared-count'
                }
                else {
                    $declaredDiagnostic = " declared=$declaredCount"
                    if ($declaredCount -ne $parsed.Count) {
                        $payloadKind = 'declared-count-mismatch'
                    }
                }
            }

            # The upstream declaration cannot replace or relax the reviewed bounds.
            if ($payloadKind -eq 'list' -and $parsed.Count -ge $lowerBound -and $parsed.Count -le $upperBound) {
                return ,$parsed
            }
            $lastError = "Invalid payload ($payloadKind, bytes=$contentLength). Parsed count outside baseline or error payload: actual=$($parsed.Count) expected=$ExpectedDomains allowed=$lowerBound..$upperBound$declaredDiagnostic"
        }

        Write-Warning "Source host=$sourceHost attempt=$attempt/$MaxAttempts failed: $lastError"
        if ($attempt -lt $MaxAttempts) {
            Start-Sleep -Seconds ([Math]::Min(30, [Math]::Pow(2, $attempt - 1)))
        }
    }

    throw "Download failed after $MaxAttempts attempts: host=$sourceHost -- $lastError"
}

function Write-AtomicFile {
    param(
        [string]$Path,
        [string[]]$Lines
    )

    $resolvedPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $temporaryPath = "$resolvedPath.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [System.IO.File]::WriteAllLines(
            $temporaryPath,
            $Lines,
            [System.Text.UTF8Encoding]::new($false)
        )
        Move-Item -LiteralPath $temporaryPath -Destination $resolvedPath -Force
    }
    finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -LiteralPath $temporaryPath -Force
        }
    }
}

function ConvertTo-SortedArray {
    param([System.Collections.Generic.HashSet[string]]$Domains)

    $result = [string[]]::new($Domains.Count)
    $Domains.CopyTo($result)
    [Array]::Sort($result, [System.StringComparer]::Ordinal)
    return ,$result
}

function Add-RecoverySnapshot {
    param(
        [System.Collections.Generic.HashSet[string]]$Domains,
        [string]$Path,
        [string]$ExpectedHash,
        [int]$ExpectedCount,
        [int]$Limit
    )
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $ExpectedHash) {
        throw 'Recovery snapshot checksum mismatch.'
    }
    $before = $Domains.Count
    $lines = [System.IO.File]::ReadAllLines($Path)
    if ($lines.Length -ne $ExpectedCount) {
        throw 'Recovery snapshot count mismatch.'
    }
    $Domains.UnionWith($lines)
    if ($Domains.Count -gt $Limit) {
        throw "Recovery union exceeds MaxOutputDomains=$Limit"
    }
    return ($Domains.Count - $before)
}

function Invoke-PiHoleListBuild {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
        [string]$SourceCsv,

        [string]$OutputDirectory = './Lists',

        [ValidateSet('Balanced', 'Strict', 'Device', 'Policy')]
        [string]$BuildProfile = 'Balanced',

        [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
        [string]$ProjectAllowlistPath = './project-allowlist.txt',

        [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
        [string]$ProjectDenylistPath = './project-denylist.txt',

        [ValidateRange(1, 300)]
        [int]$TimeoutSeconds = 60,

        [ValidateRange(1, 10)]
        [int]$MaxAttempts = 3,

        [ValidateRange(1, 10000000)]
        [int]$MaxOutputDomains = 5000000,

        [ValidateRange(1, 1073741824)]
        [int]$MaxResponseBytes = 268435456
    )

    $startTime = Get-Date
    $sources = @(Get-SourceInventory -Path $SourceCsv)
    $selectedSources = @($sources | Where-Object {
        $_.Enabled -eq 'true' -and $BuildProfile -in @(Get-SourceProfileList -Profiles $_.Profiles)
    })
    if ($selectedSources.Count -eq 0) {
        throw "No enabled sources are assigned to profile: $BuildProfile"
    }

    $blockDomains = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase
    )
    $sourceResults = [System.Collections.Generic.List[object]]::new()

    foreach ($source in $selectedSources) {
        Write-Host "[$BuildProfile] Downloading $($source.Source)"
        $parsed = Get-ListResponse `
            -Url $source.URL `
            -TimeoutSeconds $TimeoutSeconds `
            -MaxAttempts $MaxAttempts `
            -Format $source.Format `
            -ExpectedDomains $source.ExpectedDomains `
            -MaxChangePercent $source.MaxChangePercent `
            -MaxResponseBytes $MaxResponseBytes
        $expected = [int64]$source.ExpectedDomains
        $changePercent = [double]$source.MaxChangePercent

        $beforeCount = $blockDomains.Count
        $blockDomains.UnionWith($parsed)
        if ($blockDomains.Count -gt $MaxOutputDomains) {
            throw "Profile $BuildProfile exceeds MaxOutputDomains=$MaxOutputDomains"
        }

        $sourceResults.Add([pscustomobject][ordered]@{
            source = $source.Source
            parsedDomains = $parsed.Count
            exclusiveDomains = $blockDomains.Count - $beforeCount
            expectedDomains = $expected
            maxChangePercent = $changePercent
        })
        Write-Host "[$BuildProfile] $($source.Source): $($parsed.Count) parsed"
    }

    # Never substitute the snapshot for a missing or invalid live feed.
    $recovered = 0
    $recoveryHash = $null
    if ($BuildProfile -in @('Balanced', 'Strict') -and
        'Threat Intelligence Feeds' -in $selectedSources.Source) {
        if ([datetime]::UtcNow -ge [datetime]::new(2027, 2, 1, 0, 0, 0, [DateTimeKind]::Utc)) {
            throw 'Recovery window ended. Review retained domains before publishing.'
        }
        $snapshot = if ($BuildProfile -eq 'Balanced') {
            @{ File = 'curated-blocklist.txt'; Count = 2359574; Hash = 'B62C11992A9FEDAC31611A6A8692409F7D31EDD3DBCD16E2DD8038A56F735051' }
        }
        else {
            @{ File = 'curated-blocklist-strict.txt'; Count = 2383222; Hash = 'CD6B81324B2A837AEA883F6BFBD5427DFC68727BE1186BE7E95885E56F8864C4' }
        }
        $recoveryHash = $snapshot.Hash
        $snapshotPath = Join-Path $PSScriptRoot ".recovery/Lists/$($snapshot.File)"
        $recovered = Add-RecoverySnapshot -Domains $blockDomains -Path $snapshotPath `
            -ExpectedHash $recoveryHash -ExpectedCount $snapshot.Count -Limit $MaxOutputDomains
        Write-Host "[$BuildProfile] Restored before allowlist: $recovered"
    }

    $allowlistContent = Get-Content -LiteralPath $ProjectAllowlistPath -Raw
    $allowlistDomains = Get-DomainsFromContent -Content $allowlistContent -Format Domains
    $projectDenylistContent = Get-Content -LiteralPath $ProjectDenylistPath -Raw
    $projectDenylistDomains = Get-DomainsFromContent -Content $projectDenylistContent -Format Domains
    $collisionCount = 0
    foreach ($domain in $allowlistDomains) {
        if ($blockDomains.Remove($domain)) {
            $collisionCount++
        }
    }

    $projectDenylistCollisionCount = 0
    foreach ($domain in $allowlistDomains) {
        if ($projectDenylistDomains.Remove($domain)) {
            $projectDenylistCollisionCount++
        }
    }

    if (-not (Test-Path -LiteralPath $OutputDirectory -PathType Container)) {
        New-Item -Path $OutputDirectory -ItemType Directory -Force | Out-Null
    }

    $profileSlug = $BuildProfile.ToLowerInvariant()
    $blocklistFileName = if ($BuildProfile -eq 'Balanced') {
        'curated-blocklist.txt'
    }
    else {
        "curated-blocklist-$profileSlug.txt"
    }
    $blocklistPath = Join-Path $OutputDirectory $blocklistFileName
    $sortedBlocklist = ConvertTo-SortedArray -Domains $blockDomains
    Write-AtomicFile -Path $blocklistPath -Lines $sortedBlocklist

    $whitelistPath = $null
    if ($BuildProfile -eq 'Balanced') {
        $whitelistPath = Join-Path $OutputDirectory 'curated-whitelist.txt'
        $sortedAllowlist = ConvertTo-SortedArray -Domains $allowlistDomains
        Write-AtomicFile -Path $whitelistPath -Lines $sortedAllowlist

        $projectDenylistOutputPath = Join-Path $OutputDirectory 'curated-project-denylist.txt'
        $sortedProjectDenylist = ConvertTo-SortedArray -Domains $projectDenylistDomains
        Write-AtomicFile -Path $projectDenylistOutputPath -Lines $sortedProjectDenylist
    }

    $metadata = [pscustomobject][ordered]@{
        generatedAtUtc = (Get-Date).ToUniversalTime().ToString('o')
        profile = $BuildProfile
        sourceCount = $selectedSources.Count
        recoverySnapshotSha256 = $recoveryHash
        restoredBeforeAllowlist = $recovered
        blocklistDomains = $blockDomains.Count
        allowlistDomains = $allowlistDomains.Count
        allowlistCollisionsRemoved = $collisionCount
        projectDenylistDomains = $projectDenylistDomains.Count
        projectDenylistCollisionsRemoved = $projectDenylistCollisionCount
        elapsedSeconds = [Math]::Round(((Get-Date) - $startTime).TotalSeconds, 2)
        outputFile = $blocklistFileName
        outputSha256 = (Get-FileHash -LiteralPath $blocklistPath -Algorithm SHA256).Hash
        sources = $sourceResults
    }
    $metadataPath = Join-Path $OutputDirectory "build-metadata-$profileSlug.json"
    $metadataJson = $metadata | ConvertTo-Json -Depth 5
    Write-AtomicFile -Path $metadataPath -Lines @($metadataJson)

    return $metadata
}

Export-ModuleMember -Function ConvertTo-ListText, Get-DomainsFromContent, Invoke-PiHoleListBuild, Test-DomainName
