# Security assessment and hardening recommendations

Scope: static review of the supplied historical RouterOS export. Priorities reflect plausible configuration risk, not a confirmed exploit or incident. Changes below are proposals, not applied settings.

| ID | Priority | Finding | Recommended action |
|---|---|---|---|
| S01 | High | Only `ether1` is in WAN; Internet PPPoE runs over `ether2`. WAN-scoped TCP scan and forward rules may miss the logical ingress. | Review all physical/logical WAN roles, correct list membership, and validate counters and permitted traffic with console recovery available. |
| S02 | High | Forwarding has no broad final deny; secondary peer allows `0.0.0.0/0`. | Define a least-privilege zone/peer matrix; scope peer AllowedIPs to expected sources where compatible, and explicitly enforce required inter-zone flows. Preserve the VPS egress role where a broad destination selector is intentional. |
| S03 | High | No verified tunnel failure policy or IPv6 equivalent of the IPv4 routing marks. | Define fail-open or fail-closed requirements, test outage behavior and IPv6 separately; do not claim a kill switch without evidence. |
| S04 | Medium | HTTP address-list fetch and non-transactional update; threshold checks raw candidates. | Verify source authenticity, validate unique CIDRs, stage updates and retain rollback. |
| S05 | Medium | SYN cookies and PSD do not constitute full DDoS mitigation. | Define a threat model, monitoring and upstream provider escalation; validate the separate [proposed DDoS controls](ddos-defense.md) in a lab; no remediation or effectiveness claim. |
| S06 | Medium | DNS recursion, NTP server and cloud DDNS enabled; only SSH, Telnet and HTTP explicitly disabled in `/ip service`. | Verify actual service exposure, restrict administration and DNS/NTP to trusted sources, disable unused services and DDNS if unnecessary. |
| S07 | Medium | UDP output exception labeled NTP has no destination-port restriction. | Align rule intent and match criteria; review the overall output policy before imposing restrictions. |
| S08 | Low | Static `router.lan` entry and unused/default DHCP pools differ from the active LAN. | Verify service dependencies and remove obsolete entries after testing. |
| S09 | Medium | No dedicated security logging policy or scan telemetry evidence supplied. | Establish selective, rate-conscious logging and central collection; inspect false positives and rule counters. |

## Existing positive controls

State-based filtering, invalid-state drops, restricted MAC WinBox to LAN, disabled generic MAC server and MAC ping, disabled SSH/Telnet/HTTP, SYN cookies, separate IPv6 filter baseline, WireGuard interfaces and disabled IPv4 FastTrack are all visible in the export. Their presence does not establish effective end-to-end hardening.

## Change safety

Use an isolated RouterOS lab or an authorized maintenance window. Keep console access, a securely stored recovery backup and a rollback plan. Do not import this published example. Verify the exact RouterOS version, support status and service defaults on the actual device. Do not expose the historical binary backup or live credentials.
