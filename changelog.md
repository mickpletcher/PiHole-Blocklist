# Changelog

## 2026-12-31

- Protect Balanced and Strict with separate verified November 27 snapshots through January. Keep live checks, allowlist precedence and output limits; report restored counts and verify exact coverage in CI.
- Retain the checked PR #17 preview for seven days for isolated testing only. Fail on comparison errors for both profiles.

## 2026-12-17

- Reviewed the full HaGeZi TIF upstream release and manually corrected its stale expected count from 2,224,519 to 834,840; retain 50% tolerance and the original URL, enablement and profile membership.
- Added opt-in AdblockCounted payload consistency validation: a valid leading Adblock header and one positive declared entry count matching parsed unique domains are required in addition to both configured baseline bounds. Retry budget and fail-closed publication remain unchanged.
- Regenerated source catalogs; added regression tests for complete responses, in-range truncation, invalid or missing declarations, duplicate/unsupported rules, out-of-range self-consistent lists, exhaustion and recovery, unchanged artifacts and the TIF configuration.
- Corrected the new final-attempt recovery fixture after initial CI (54/55 tests passed); use a deterministic queue rather than a mock-scoped counter. Production safeguards are unchanged.
- Added all-profile live build validation to the read-only validation workflow, without changing the publishing workflow.
- Reviewed README, assessment and changelog together. Last verified publication was November 27; successful remote validation and a new generated snapshot are required to declare recovery.


## 2026-11-05

- Disabled retired URLhaus and ThreatFox hostfile feeds with explicit coverage-loss caveats, without claiming equivalent protection from remaining sources.
- Limited live HTTP checks to enabled sources while retaining all-row metadata, URL syntax and catalog parity validation and fail-closed builds.
- Regenerated source catalogs and added regression tests for disabled and failing enabled URLs. All 40 tests, analyzer, Markdown, inventory/parity, 42 enabled URL checks and all four fresh profile builds passed locally.

- Added community contribution, conduct, support, security and accessibility guidance.
- Added bug, source proposal and accessibility issue templates and a pull request checklist.
- Added descriptive license, PowerShell, contribution and accessibility-guidance badges, plus labeled subscription links.
- Documented the retired URLhaus/ThreatFox endpoints and authenticated-export migration requirement and preserved deployment-branch URLs, existing licensing and validation requirements.
- Reviewed README, assessment and changelog together; documented the reduced Balanced/Strict inputs and unchanged Device/Policy inputs.

## 2026-10-15

- Follow-up validation passed all 37 tests, analyzer, Markdown, inventory, catalog parity, and live URL checks; full-build limitations remain unchanged.
- Fixed the PR review finding that malformed URLs could expose secrets in URI parameter-binding errors; use nonthrowing URL parsing and test full error-record/wrapper diagnostics with synthetic secrets and zero requests/retries.

- Retry invalid upstream responses within the existing per-source attempt budget, with bounded exponential backoff and sanitized diagnostics.
- Preserve baseline validation, source URLs, CNAME parsing, and fail-closed output/publication behavior.
- Add regression coverage for HTTP-200 rate limits, recovery, exhaustion, empty/malformed responses, configuration errors, size limits, diagnostic sanitization, and the archived CNAME fixture.
- Reviewed README setup, commands, outputs, and limitations; updated build safety and assessment.
- Passed 36 Pester tests, analyzer, Markdown, inventory/catalog parity, and 45 live URL checks. Local Device/Policy builds passed; Balanced/Strict safely exhausted retries on the ongoing TIF rate-limit body.

## 2026-10-11

- Replaced the unavailable NextDNS CNAME Cloaking Blocklist URL with the immutable 35-domain snapshot already preserved in this repository.
- Verified that the recovered upstream domain set and archived snapshot are identical; retained all source assignments, count baselines, and fail-closed checks.
- Regenerated both source catalogs and documented the frozen-source limitation and pinned-history dependency.
- Reviewed and updated `README.md` and `assessment.md`; setup, commands, outputs, and publication behavior remain unchanged.
- Passed all 45 live URL checks, 19 Pester tests, analyzer and Markdown checks, and isolated builds plus output audits for all four profiles.

## 2026-09-11

- Promoted 14 reviewed exact deny rules into the maintained project denylist.
- Added `mask-h2.icloud.com` beside `mask.icloud.com` for the documented iCloud Private Relay policy.
- Removed eight Apple service domains from Candidate blocklist 2 because they can affect RCS, iCloud DNS, or Private Cloud Compute.
- Reduced Candidate blocklist 2 from 97 to 89 domains and updated publication validation and documentation.
- Promoted nine permanent functional exceptions from local exact allows into the maintained project allowlist.
- Documented that six allowlisted URL shorteners deliberately override the Policy list and do not validate destination safety.

## 2026-09-10

- Added the 97-domain `candidate-blocklist-2.txt` source as an independent subscribed Pi-hole denylist.
- Added CI validation for exact count, duplicates, sorting, and domain syntax.
- Published the list separately on the history-limited `generated` branch without changing existing profiles or project lists.

## 2026-09-03

- Added the empty-by-default `project-denylist.txt` input for domains approved after local OpenClaw canary testing.
- Published the reviewed project denylist separately as `curated-project-denylist.txt` so Pi-hole can disable or unassign it independently.
- Removed exact project allowlist collisions from the project denylist and recorded the resulting counts in build metadata.
- Added tests, workflow publication, setup guidance, rollback behavior, risks, and maintenance documentation for the independent denylist.
- Migrated four HaGeZi native tracker sources from retired legacy hosts URLs to the current official Adblock URLs and refreshed their count baselines.

## 2026-08-11

- Added `DisabledReason` to every source row, required it for disabled sources, rejected it for enabled sources, and exposed it in both generated source catalogs.
- Re-enabled 21 moderate-risk sources in Balanced and Strict and four high-risk HaGeZi specialty sources in Policy.
- Kept HaGeZi Spam TLDs disabled with the recorded reason that TLD-wide rules cannot be represented in plain-domain output.
- Updated profile counts to Balanced 23, Strict 24, Device 11, and Policy 9.
- Added a prominent README source inventory with total, enabled, and disabled counts plus direct links to the CSV source of truth and both human-readable catalogs.
- Squash integrated the current `generated` branch publication into `main` to restore the legacy raw blocklist and allowlist URLs.
- Preserved the source repository README and source files while adding the generated profile lists, JSON build metadata, and validation report.
- Documented that the `main` artifacts are compatibility snapshots and the daily workflow continues refreshing only the canonical `generated` branch.
- Replaced the monolithic all-source build with Balanced, Strict, Device, and Policy profiles.
- Made Balanced the default using HaGeZi Threat Intelligence Feeds and HaGeZi Pro.
- Moved device and policy-enforcement sources into separate opt-in outputs.
- Added source enablement, profile, format, risk, expected-domain, and maximum-change metadata to the CSV source of truth.
- Removed the stale third-party whitelist source and added an empty project-owned `project-allowlist.txt`.
- Fixed byte-array response decoding. Disconnect.me Simple Tracking now yields 34 domains when parsed correctly.
- Disabled HaGeZi Spam TLDs because its dotless rules cannot be represented as plain Pi-hole domains.
- Added retries, response-size limits, profile-size limits, strict DNS validation, count baselines, and fail-closed exit behavior.
- Changed output writes to atomic replacement after every selected source succeeds.
- Replaced PowerShell `Sort-Object` over millions of domains with .NET hash-set and array sorting, reducing observed large-build memory from about 3.5 GiB to about 718 MiB.
- Added JSON build metadata with per-source counts, exclusive contribution, elapsed time, and output SHA-256.
- Added 18 Pester tests for decoding, byte-order marks, domain and IP validation, parsing, retries, baseline failures, atomic publication, sorting, and allowlist behavior.
- Added PSScriptAnalyzer, generated-documentation, inventory, Markdown, and live URL checks for pull requests and `main`.
- Moved generated outputs off `main` to a history-limited orphan `generated` branch with lease-protected publication.
- Removed tracked per-source files, curated outputs, the saved root validation report, and the duplicate legacy README from `main`.
- Updated generated source documentation to show profile, enablement, risk, and format metadata.
- Updated `AGENTS.md`, `README.md`, `assessment.md`, and `completed-upgrades.md` for the new maintenance and publication model.
- Verified all 45 URLs and all four profile builds. Outputs contained zero invalid domains, duplicates, or sort-order errors.

## 2026-08-10

- Fixed CI failure in "Build and commit generated lists" job: five hagezi blocklist source URLs using `raw.githubusercontent.com/hagezi/dns-blocklists/main/` began returning HTTP 404 (`native.winoffice.txt`, `native.tiktok.txt`, `native.samsung.txt`, `native.lgwebos.txt`, `adblock/pro.txt`).
- Replaced all five with equivalent `cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/` URLs, consistent with the other hagezi entries already in the source list.
- Updated `assessment.md` to reflect the URL migration and current reachability status.
- Reviewed `README.md`; setup, commands, outputs, and limitations remain accurate because only source URLs changed.
- Regenerated both source indexes, validated all 46 URLs, and completed a full list build with all 46 sources succeeding.
- Manually verified the merged fix with GitHub Actions run `31413013230`; all steps passed and the workflow committed refreshed lists to `main`.

## 2026-07-29

- Added `assessment.md` with the current repository condition, source audit results, risks, and recommended next work.
- Added root `AGENTS.md` requiring every repository change to review and update `assessment.md`, `README.md`, and `changelog.md`.
- Updated `README.md` with the assessment and repository instruction files and the required documentation maintenance process.
- Documented the current source audit: all 46 URLs are reachable, while parser, overlap, policy-list, and third-party whitelist concerns remain.
- Added an update workflow status badge to `README.md`.
- Added a 15-minute timeout to the scheduled list-update job.
- Pinned `actions/checkout` to the v5 commit in the list-update workflow.

## 2026-06-04

- Added `LISTS.md` as a user-facing review page for blocklist and whitelist sources.
- Added `Update-ListSourceMarkdown.ps1` to regenerate source review markdown files from the CSV.
- Updated the GitHub Actions workflow to refresh source review markdown during scheduled list updates.
- Updated `.github/workflows/update-lists.yml` to use `actions/checkout@v5` to address the Node.js 20 deprecation warning in GitHub Actions.
- Cleaned up `README.md` by removing duplicate sections, normalizing path examples, and clarifying hosted curated list usage in Pi-hole.
- Updated `README.md` with clearer raw GitHub URL instructions for importing curated lists into Pi-hole.
- Added a GitHub Actions workflow to validate, rebuild, replace, and commit the `Lists` directory automatically.
- Updated `README.md` with direct GitHub raw URLs for curated blocklist and whitelist files and clearer Pi-hole linking steps.
- Removed `Lists` folder ignore rules so list outputs and per-source files can be committed to GitHub.
- Added a comprehensive root `README.md` with novice-friendly setup, validation, build, Pi-hole import, troubleshooting, and project history sections.
- Added a git ignore rule for `future-upgrades.md` so planning notes stay local and are not pushed.
- Added a git ignore rule for VS Code workspace files so local workspace settings are not pushed.
- Fixed the blocklist merger so single-domain parser results do not fail under strict mode.
- Changed merged list output to Pi-hole-ready text files.
- Changed merger output to write separate curated blocklist and whitelist files under `Lists`.
- Added per-source normalized text file output under `Lists\Sources` before final deduped merges.
- Added whitelist collision handling so whitelist domains are removed from the blocklist output.
- Renamed the markdown source index to `pihole-list-sources.md` to reflect both blocklist and whitelist sources.
- Hardened source validation with stricter URL checks and empty CSV handling.
- Regenerated the markdown source index from the CSV and refreshed stale docs.
- Removed the obsolete metadata artifact.
- Added CSV export for the curated Pi-hole blocklist source index.
- Replaced stale blocklist URLs with confirmed live RPiList sources and removed dead duplicates.
- Added a PowerShell validation script for markdown parity, duplicate detection, and URL health checks.
