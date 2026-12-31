# Pi-hole Blocklist Builder

[![Validate](https://github.com/mickpletcher/PiHole-Blocklist/actions/workflows/validate.yml/badge.svg)](https://github.com/mickpletcher/PiHole-Blocklist/actions/workflows/validate.yml)
[![Update Pi-hole lists](https://github.com/mickpletcher/PiHole-Blocklist/actions/workflows/update-lists.yml/badge.svg)](https://github.com/mickpletcher/PiHole-Blocklist/actions/workflows/update-lists.yml)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PowerShell 7](https://img.shields.io/badge/PowerShell-7-blue.svg)](https://learn.microsoft.com/powershell/)
[![Contributing guide](https://img.shields.io/badge/Contributions-guide-blue.svg)](CONTRIBUTING.md)
[![Accessibility guidance](https://img.shields.io/badge/Accessibility-guidance-blue.svg)](ACCESSIBILITY.md)

PowerShell 7 tooling for validated, profile-based Pi-hole blocklists.

The Balanced list includes every supported moderate-risk source. Device and high-risk policy restrictions remain separate opt-in subscriptions.

## Community and accessibility

Read the [contribution guide](CONTRIBUTING.md), [code of conduct](CODE_OF_CONDUCT.md), [support guide](SUPPORT.md), [security policy](SECURITY.md) and [accessibility guidance](ACCESSIBILITY.md). Use the [issue templates](https://github.com/mickpletcher/PiHole-Blocklist/issues/new/choose) to report bugs, false positives, source proposals or accessibility barriers.

Badges link to workflow results, the existing MIT license and project guidance. The accessibility badge indicates documentation, not certification. Workflow success and publication freshness are separate: check the latest update run and generated metadata. Existing `main` copies are compatibility snapshots, not daily refreshes; consult the `generated` metadata for the last successful publication.

URLhaus and ThreatFox legacy hostfile feeds are disabled after returning HTTP 410. Balanced and Strict retain the other malware/phishing sources, including HaGeZi TIF, but equivalent coverage is not established. Device and Policy inputs are unchanged. In the October 21 build, the two feeds contributed at most 27,609 of roughly 3.07 million Balanced entries; later sources may overlap, so this is not a measured unique coverage loss.

Disabled rows retain their upstream URLs and reasons for audit. Live HTTP checks cover enabled sources only; metadata, URL syntax and catalog parity still cover all rows. Enabled-source download, parsing and count failures still prevent publication. No stale cached feed or authenticated URL is substituted.

Both [URLhaus](https://urlhaus.abuse.ch/api/) and [ThreatFox](https://threatfox.abuse.ch/export/) now document a required abuse.ch Auth-Key. Do not put credentials or authenticated feed URLs in the public CSV, documentation or logs. Credential setup and source replacement are not included in this change.

## Hosted Lists

Use the raw URLs from the history-limited `generated` branch.

| Profile | Raw URL | Scope |
|---|---|---|
| Balanced | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist.txt` | Default security, privacy, advertising, and tracking protection |
| Strict | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-strict.txt` | Balanced plus OISD Big |
| Device | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-device.txt` | Device and service-specific restrictions |
| Policy | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-policy.txt` | Piracy, shortener, bypass, fake-news, and SafeSearch policy restrictions |
| Project allowlist | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-whitelist.txt` | Reviewed permanent functional exceptions |
| OpenClaw denylist | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-project-denylist.txt` | Reviewed domains promoted after local canary testing |
| Candidate blocklist 2 | `https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/candidate-blocklist-2.txt` | User-approved standalone advertising, tracking, and analytics restrictions |

For a simpler alternative to the table, use these direct subscription links:

- [Balanced blocklist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist.txt): recommended starting point.
- [Strict blocklist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-strict.txt): Balanced plus OISD Big.
- [Device blocklist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-device.txt): optional device restrictions.
- [Policy blocklist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-policy.txt): optional policy restrictions.
- [Project allowlist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-whitelist.txt): reviewed functional exceptions.
- [OpenClaw denylist](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-project-denylist.txt): separate reviewed restrictions.
- [Candidate blocklist 2](https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/candidate-blocklist-2.txt): separate 89-domain subscription.

The generated snapshot is also tracked on `main` to restore these legacy subscription URLs:

```text
https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/refs/heads/main/Lists/curated-blocklist.txt
https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/refs/heads/main/Lists/curated-whitelist.txt
```

The daily workflow refreshes the `generated` branch. The `main` copies remain compatibility snapshots until publication to `main` is automated or subscribers migrate to the canonical URLs above.

Start with Balanced. Add Device or Policy only when those restrictions are wanted.

Keep the OpenClaw denylist as a separate Pi-hole subscription assigned only to
the intended client group. Disable that subscription and update gravity for an
immediate list-level rollback. Do not merge untested recommendations into a
profile.

Keep Candidate blocklist 2 as a separate subscribed denylist. It contains 89
reviewed parent domains and remains independent from every profile and the
OpenClaw denylist so it can be disabled without changing other subscriptions.

The OpenClaw denylist contains the reviewed local exceptions plus the two Apple
hostnames recommended for intentionally disabling iCloud Private Relay:
`mask.icloud.com` and `mask-h2.icloud.com`. Other Apple relay and DNS service
hosts are not included because blocking them can affect RCS, iCloud DNS, or
Private Cloud Compute.

The project allowlist contains nine reviewed permanent exceptions. Six are URL
shorteners that deliberately override the Policy list. Treat their destinations
as untrusted because DNS allowlisting cannot reveal or validate the final URL.

Pi-hole setup:

1. Add the selected blocklist URL as a subscribed denylist.
2. Add the project allowlist URL as a subscribed allowlist if needed.
3. Run a gravity update.

```bash
pihole -g
```

## Profiles

### Balanced

Balanced is the hosted default. It combines 23 moderate-risk spam, advertising, tracking, malicious-domain, and aggregate sources.

### Strict

Strict includes the Balanced sources plus OISD Big. It is broader and more likely to require local exceptions.

### Device

Device contains opt-in Apple, Microsoft, TikTok, Smart TV, and similar service restrictions. It is not a general advertising list.

### Policy

Policy contains nine opt-in high-risk sources for piracy, URL shorteners, encrypted DNS or VPN bypass, fake news, unsupported SafeSearch, DynDNS, badware hosting, fake DNS, and pop-up ads.

## Source Inventory

Review the complete source inventory before subscribing or changing profiles.

| Inventory status | Count |
|---|---:|
| Total sources | 45 |
| Enabled sources | 44 |
| Disabled sources | 1 |

- [View the complete human-readable source catalog](LISTS.md), including enabled status, assigned profiles, risk, format, and upstream URL.
- [Open the CSV source of truth](pihole-blocklist-sources.csv) used by validation and list generation.
- [View the generated technical source catalog](pihole-list-sources.md).

The CSV `Enabled` and `Profiles` fields control publication. `DisabledReason` is required when a row is disabled and must be blank when it is enabled. HaGeZi Spam TLDs is the only disabled source because TLD-wide rules cannot be represented in the plain-domain outputs.

### Archived CNAME Cloaking Source

Reviewed on 2026-10-11: the NextDNS CNAME Cloaking Blocklist upstream URL
returns HTTP 404. Balanced and Strict now read the original 35 domains from
[this repository's immutable 2026-08-11 snapshot](https://github.com/mickpletcher/PiHole-Blocklist/blob/ce64b1b6b771659ba7d0a8dd5d0f59aa86fed91a/Lists/Sources/blocklist/15-tracking-cname-cloaking-blocklist.txt).
The domain set matches the preserved upstream commit
`d86cbb9fc05f768fe18adeffd7c936a63486702a`. Profiles, expected counts,
change thresholds, and fail-closed publication checks are unchanged.

This source is frozen and does not receive new upstream entries. Review an
upstream replacement before changing it. Preserve this pinned commit or move
the verified snapshot before any repository history cleanup. A failed snapshot
download still stops publication; feeds are never silently skipped.

## Requirements

- PowerShell 7.4 or later
- Internet access for URL validation and list builds
- Git only when publishing repository changes

Windows PowerShell 5.1 is not supported.

## Temporary coverage protection (December 31, 2026)

For Balanced and Strict with the shipped TIF inventory, each successful live build also includes that profile's November 27 published domains before applying the current project allowlist. This is a fixed snapshot, not a rolling union. It can retain obsolete blocks. Device and Policy do not use it. Live feed validation still runs first; a failed download never falls back to an old list.

Both workflows stage the snapshot automatically. For local builds from the repository root, first run:

```sh
git fetch origin 1aa37ad9eb1f633acedbc937a46866594b559a3d
git worktree add --detach .recovery 1aa37ad9eb1f633acedbc937a46866594b559a3d
```

PR #17 validation saves a seven-day preview artifact after sorted, unique output and exact coverage checks pass for both profiles. Compare each file's SHA-256 against its profile metadata before isolated testing. Never subscribe a live resolver to the preview.

Keep this worktree out of commits. The build checks pinned SHA-256 and line counts, enforces the union size limit, and reports `restoredBeforeAllowlist` and `recoverySnapshotSha256` in profile metadata. A missing or invalid snapshot stops the build. At 00:00 UTC February 1, 2027 recovery builds stop pending explicit review; the snapshot is not silently dropped.

## HaGeZi TIF baseline review (December 17, 2026)

The full TIF list remains enabled for Balanced and Strict at its existing URL. Its reviewed baseline was reset to 834,840 unique domains (50% tolerance, accepted range 417,420–1,252,260) after the [upstream file header](https://github.com/hagezi/dns-blocklists/blob/de32df1caef2ceacb1b7d0587aa8b4d2881e818a/adblock/tif.txt#L1-L14) and [upstream README](https://github.com/hagezi/dns-blocklists/blob/de32df1caef2ceacb1b7d0587aa8b4d2881e818a/README.md#tif) independently confirmed the count in the [failed job](https://github.com/mickpletcher/PiHole-Blocklist/actions/runs/50028207655/job/154218856587). The prior baseline rejected all three complete-looking downloads. A smaller upstream list does not itself establish equivalent protection.

The CSV format `AdblockCounted` uses the ordinary Adblock parser but additionally requires the leading `[Adblock Plus]` header and exactly one positive `! Number of entries:` declaration in its comment header, matching the actual deduplicated valid domain count. Missing, malformed, conflicting/duplicate, or mismatched declarations fail within the existing retry budget. The reviewed lower and upper count bounds still apply even to self-consistent declarations; the upstream number never changes the baseline automatically. Other formats do not require this provider-specific header. This is a consistency check, not an authenticity guarantee.

If a source count drifts outside its baseline, inspect the job logs and compare upstream release documentation, header and a full parsed download. Review the coverage impact before proposing a source-specific baseline change in the CSV. Do not widen thresholds, skip feeds or substitute stale cached data merely to restore a green workflow. After an approved repair, verify all four profile builds, run the publication workflow on main, and check the generated branch README and per-profile metadata for a new timestamp and commit. The November 27 snapshot remains live until a fully successful publication. The validation workflow also checks successful retrieval on the third attempt using a deterministic mock response sequence.

## Local Validation

Regenerate the source documentation and validate metadata:

```powershell
.\Update-ListSourceMarkdown.ps1
.\Validate-BlocklistSources.ps1 -SkipUrlChecks
```

Run live URL checks:

```powershell
.\Validate-BlocklistSources.ps1 -TimeoutSeconds 20
```

Build a profile outside the repository:

```powershell
$output = Join-Path $env:TEMP 'PiHole-Blocklist-build'
.\Merge-PiholeBlocklists.ps1 `
    -SourceCsv .\pihole-blocklist-sources.csv `
    -ProjectAllowlistPath .\project-allowlist.txt `
    -ProjectDenylistPath .\project-denylist.txt `
    -BuildProfile Balanced `
    -OutputDirectory $output
```

Supported profile names are `Balanced`, `Strict`, `Device`, and `Policy`.

## Build Safety

The builder:

- Makes up to three attempts per source by default (`MaxAttempts`), retrying
  transport failures and invalid responses, including HTTP-200 rate-limit/error
  pages, empty lists, and counts outside the unchanged baseline.
- Backs off for 1 then 2 seconds by default; higher attempt settings cap each
  delay at 30 seconds. Exhaustion still fails the build before output writes.
- Reports host, attempt, payload category, byte size, and parsed/baseline counts
  without logging response bodies or URL credentials, paths, queries, or fragments.
- Fails immediately for invalid source configuration and oversized responses.
  Malformed URLs are parsed without throwing and receive a fixed error message
  that does not expose the URL in parameter-binding diagnostics.
- Decodes byte responses using the declared charset or UTF-8 fallback.
- Accepts hosts, AdBlock, and plain-domain input formats.
- Rejects invalid DNS hostnames, including underscore labels.
- Deduplicates with ordinal, case-insensitive matching.
- Fails when a selected source parses zero domains.
- Fails when a parsed count leaves its reviewed baseline range.
- Fails when a response or final profile exceeds configured safety limits.
- Requires every disabled source to record `DisabledReason` and rejects reasons on enabled sources.
- Writes final files atomically only after every selected source succeeds.
- Applies only the repository-owned `project-allowlist.txt`.
- Publishes `project-denylist.txt` separately and removes any exact collision
  with the project allowlist.
- Writes a JSON build report with counts, exclusive contribution, elapsed time, and output SHA-256.

Dotless TLD rules such as `||actor^` cannot be represented in a Pi-hole plain-domain list. The HaGeZi Spam TLD source remains documented but disabled.

## Main Files

| File | Purpose |
|---|---|
| `pihole-blocklist-sources.csv` | Source of truth for metadata, profiles, baselines, enablement, and disabled reasons |
| `pihole-list-sources.md` | Generated complete source catalog |
| `LISTS.md` | User-facing profile and source review page |
| `project-allowlist.txt` | Nine reviewed permanent functional exceptions |
| `project-denylist.txt` | Domains approved after local canary testing and intentional local policy blocks |
| `candidate-blocklist-2.txt` | Standalone 89-domain denylist published without merging it into another profile |
| `PiHoleBlocklist.psm1` | Parser and fail-closed build implementation |
| `Merge-PiholeBlocklists.ps1` | Profile build command |
| `Validate-BlocklistSources.ps1` | Inventory, metadata, parity, duplicate, and live URL validation |
| `Update-ListSourceMarkdown.ps1` | Regenerates both source review files |
| `Test-Markdown.ps1` | Repository Markdown checks |
| `tests/PiHoleBlocklist.Tests.ps1` | Pester parser and fail-closed build tests |
| `Lists/*.txt` | Generated profile and allowlist compatibility snapshots tracked on `main` |
| `Lists/build-metadata-*.json` | Build metadata for the compatibility snapshots |
| `validation-report.txt` | Live source validation captured with the compatibility snapshots |
| `.github/workflows/validate.yml` | Pull request and main validation |
| `.github/workflows/update-lists.yml` | Daily history-limited list publication |

## Adding or Changing Sources

1. Edit `pihole-blocklist-sources.csv`.
2. Set `Enabled`, `Profiles`, `Format`, `Risk`, `ExpectedDomains`, `MaxChangePercent`, and `DisabledReason` deliberately.
3. Run the source documentation generator.
4. Run local metadata validation.
5. Run live URL validation.
6. Build every affected profile.
7. Update `assessment.md`, `README.md`, and `changelog.md`.

Do not enable a source with `Format=AdblockTld`. Create a separate Pi-hole regex design first.

## Automation

The `Validate` workflow runs on pull requests and pushes to `main`. It checks generated documentation, inventory metadata, Pester tests, PowerShell analysis, Markdown formatting, live source URLs, and all four live profile builds in a temporary directory. Validation does not publish lists.

The daily update workflow builds every profile in a temporary directory. A successful run replaces the orphan `generated` branch using a lease-protected force push. A generated snapshot is also tracked on `main` for legacy URL compatibility, but the workflow does not refresh that snapshot.

The update workflow never publishes partial output. Failed downloads, unexpected parsed counts, invalid content, or safety-limit violations stop publication and leave the previous generated branch intact.

## Known Limitations

- Plain-domain outputs cannot express TLD-wide or regex rules.
- Source baselines require manual review when a legitimate upstream change exceeds the configured threshold.
- Broad upstream aggregates can still produce false positives. Use local Pi-hole allowlisting for site-specific exceptions.
- The OpenClaw denylist is intentionally manual. A report recommendation never publishes or blocks a domain by itself.
- Legacy `main` URLs point to a compatibility snapshot and can become stale after the next successful `generated` branch publication.
- Old generated commits remain in the existing Git history. The new publication model stops future daily feed growth but does not rewrite past history.

## Repository Maintenance

Every source-code or configuration change must review and update:

- `assessment.md`
- `README.md`
- `changelog.md`

Generated deployments on the `generated` branch are publication artifacts. Changes to their behavior or structure still require the documentation updates above on `main`.

See [assessment.md](assessment.md), [changelog.md](changelog.md), and [completed-upgrades.md](completed-upgrades.md).
