# Curated Pi-hole Lists

Review the profile scope before subscribing. Device and policy profiles deliberately block services beyond general advertising, tracking, and malware protection.

## Curated Output URLs

| Output | Raw URL |
|---|---|
| Balanced blocklist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist.txt |
| Strict blocklist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-strict.txt |
| Device blocklist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-device.txt |
| Policy blocklist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-blocklist-policy.txt |
| Project allowlist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/generated/Lists/curated-whitelist.txt |

## Inventory Summary

| Metric | Count |
|---|---:|
| Total source rows | 45 |
| Enabled source rows | 42 |
| Disabled source rows | 3 |
| Categories | 14 |

## Profiles

| Profile | Purpose | Source count |
|---|---|---:|
| Balanced | Default security, privacy, advertising, and tracking protection. | 21 |
| Strict | Balanced plus OISD Big for broader blocking. | 22 |
| Device | Opt-in device and service-specific restrictions. | 11 |
| Policy | Opt-in piracy, shortener, bypass, fake-news, and SafeSearch policy restrictions. | 9 |

## Suspicious / Spam

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | Auto | KADhosts | https://raw.githubusercontent.com/PolishFiltersTeam/KADhosts/master/KADhosts.txt |
| true | Balanced, Strict | N/A | Moderate | Auto | FadeMind Spam Extras | https://raw.githubusercontent.com/FadeMind/hosts.extras/master/add.Spam/hosts |
| true | Balanced, Strict | N/A | Moderate | Auto | w3kbl | https://v.firebog.net/hosts/static/w3kbl.txt |
| true | Balanced, Strict | N/A | Moderate | Domains | Matomo Referrer Spam Blacklist | https://raw.githubusercontent.com/matomo-org/referrer-spam-blacklist/master/spammers.txt |
| true | Balanced, Strict | N/A | Moderate | Hosts | Someone Who Cares Hosts Zero | https://someonewhocares.org/hosts/zero/hosts |
| true | Balanced, Strict | N/A | Moderate | Auto | RooneyMcNibNug SNAFU | https://raw.githubusercontent.com/RooneyMcNibNug/pihole-stuff/master/SNAFU.txt |

## Advertising

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | Hosts | AdAway | https://adaway.org/hosts.txt |
| true | Balanced, Strict | N/A | Moderate | Auto | HoSTS AdBlock | https://v.firebog.net/hosts/AdguardDNS.txt |
| true | Balanced, Strict | N/A | Moderate | Hosts | Peter Lowe's Ad and tracking server list | https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext |
| true | Balanced, Strict | N/A | Moderate | Hosts | FadeMind Ad Extras | https://raw.githubusercontent.com/FadeMind/hosts.extras/master/UncheckyAds/hosts |
| true | Balanced, Strict | N/A | Moderate | Domains | Disconnect.me Simple Ad | https://s3.amazonaws.com/lists.disconnect.me/simple_ad.txt |

## Tracking

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | Domains | Disconnect.me Simple Tracking | https://s3.amazonaws.com/lists.disconnect.me/simple_tracking.txt |
| true | Balanced, Strict | N/A | Moderate | Auto | EasyPrivacy | https://v.firebog.net/hosts/Easyprivacy.txt |
| true | Balanced, Strict | N/A | Moderate | Hosts | FadeMind Tracking Extras | https://raw.githubusercontent.com/FadeMind/hosts.extras/master/add.2o7Net/hosts |
| true | Balanced, Strict | N/A | Moderate | Domains | CNAME Cloaking Blocklist | https://raw.githubusercontent.com/mickpletcher/PiHole-Blocklist/ce64b1b6b771659ba7d0a8dd5d0f59aa86fed91a/Lists/Sources/blocklist/15-tracking-cname-cloaking-blocklist.txt |

## Malicious

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | AdblockCounted | Threat Intelligence Feeds | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.txt |
| true | Balanced, Strict | N/A | Moderate | Domains | Phishing URL Blocklist | https://phishing.army/download/phishing_army_blocklist_extended.txt |
| false | None | Legacy hostfile retired (HTTP 410); authenticated export not configured | Moderate | Hosts | URLhaus | https://urlhaus.abuse.ch/downloads/hostfile/ |
| false | None | Legacy hostfile retired (HTTP 410); authenticated export not configured | Moderate | Hosts | ThreatFox | https://threatfox.abuse.ch/downloads/hostfile/ |
| true | Balanced, Strict | N/A | Moderate | Auto | RPiList Phishing | https://raw.githubusercontent.com/RPiList/specials/master/Blocklisten/Phishing-Angriffe |
| true | Balanced, Strict | N/A | Moderate | Auto | RPiList Malware | https://raw.githubusercontent.com/RPiList/specials/master/Blocklisten/malware |

## Fake News

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Policy | N/A | High | Hosts | StevenBlack Fake News | https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/fakenews-only/hosts |

## Device Trackers

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Device | N/A | High | Auto | RPiList Amazon Video | https://raw.githubusercontent.com/RPiList/specials/master/Internet%20Services/Amazon-Video |
| true | Device | N/A | High | Auto | RPiList Apple Music | https://raw.githubusercontent.com/RPiList/specials/master/Internet%20Services/Apple-Music |
| true | Device | N/A | High | Auto | RPiList Apple iCloud | https://raw.githubusercontent.com/RPiList/specials/master/Internet%20Services/Apple-iCloud |
| true | Device | N/A | High | Auto | RPiList Apple iTunes | https://raw.githubusercontent.com/RPiList/specials/master/Internet%20Services/Apple-iTunes |
| true | Device | N/A | High | Auto | RPiList MS Office Telemetry | https://raw.githubusercontent.com/RPiList/specials/master/Blocklisten/MS-Office-Telemetry |
| true | Device | N/A | High | Adblock | Hagezi Windows / Office Native Tracker | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.winoffice.txt |
| true | Device | N/A | High | Adblock | Hagezi TikTok Native Tracker | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.tiktok.txt |
| true | Device | N/A | High | Auto | RPiList Microsoft Office 365 | https://raw.githubusercontent.com/RPiList/specials/master/Internet%20Services/Microsoft%20Office%20365 |

## Smart TV / IoT

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Device | N/A | High | Auto | Perflyst SmartTV | https://raw.githubusercontent.com/Perflyst/PiHoleBlocklist/master/SmartTV.txt |
| true | Device | N/A | High | Adblock | Hagezi Samsung Native Tracker | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.samsung.txt |
| true | Device | N/A | High | Adblock | Hagezi LG WebOS Native Tracker | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/native.lgwebos.txt |

## Fake DNS / DynDNS

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Policy | N/A | High | Adblock | Hagezi DynDNS Blocklist | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/dyndns.txt |
| true | Policy | N/A | High | Adblock | Hagezi Badware Hoster | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/hoster.txt |

## Piracy

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Policy | N/A | High | Adblock | Hagezi Anti-Piracy | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/anti.piracy.txt |

## URL Shorteners

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Policy | N/A | High | Adblock | Hagezi URL Shortener Blocklist | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/urlshortener.txt |

## Encrypted DNS / VPN Bypass

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Policy | N/A | High | Adblock | Hagezi Encrypted DNS/VPN/TOR Bypass | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/doh-vpn-proxy-bypass.txt |

## Hagezi DNS Blocklists (Multi-category)

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | Adblock | Hagezi Pro | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt |
| true | Policy | N/A | High | Adblock | Hagezi Fake DNS Blocklist | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/fake.txt |
| true | Policy | N/A | High | Adblock | Hagezi Pop-Up Ads | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/popupads.txt |
| true | Policy | N/A | High | Adblock | Hagezi SafeSearch Not Supported | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/nosafesearch.txt |
| false | None | Unsupported TLD-wide rules in plain-domain output | High | AdblockTld | Hagezi Spam TLDs | https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/spam-tlds-adblock.txt |

## OISD

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Strict | N/A | Moderate | Auto | OISD Big | https://big.oisd.nl/ |

## Other / Unified

| Enabled | Profiles | Disabled reason | Risk | Format | Source | URL |
|---|---|---|---|---|---|---|
| true | Balanced, Strict | N/A | Moderate | Hosts | StevenBlack Unified Hosts | https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts |
