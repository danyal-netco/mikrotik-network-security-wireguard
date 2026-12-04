# Layered DoS/DDoS defense extension

**Status: proposed configuration, added during portfolio review; not deployed or tested.** The historical export is unchanged except for anonymization. New example rules are isolated in [ddos-defense-proposed.rsc](../configs/ddos-defense-proposed.rsc) and disabled. Thresholds are illustrative, not benchmarks. No claim is made that this router can stop all DDoS attacks.

## Threat coverage and limits

| Threat | Proposed or existing control | Residual risk |
|---|---|---|
| TCP SYN flood | Existing SYN cookies on router; proposed per-pair new SYN control for future DNAT services | Established or distributed traffic, downstream TCP stacks and link saturation need other controls |
| SYN-ACK / abnormal TCP flags | Existing invalid-state drops; proposed RAW drop of two clearly contradictory TCP flag combinations | Not all SYN-ACK floods are invalid-flag packets; valid-looking traffic requires upstream/service controls |
| UDP flood / WireGuard | Optional new-UDP per-source control at the exposed listener; optional per-pair DNAT UDP limit | Established UDP and multiple-source floods can pass; thresholds can disrupt legitimate clients; remote VPS also needs protection |
| ICMP echo flood | Proposed scoped IPv4 and IPv6 echo-request rate controls | No blanket ICMP drop; preserve PMTU, error signaling and IPv6 neighbor discovery |
| DNS/NTP/other reflection or amplification | Restrict recursive DNS and NTP to trusted sources, verify non-LAN drops, restrict exposed services | Unsolicited replies, legitimate-looking traffic and upstream congestion require provider-side filtering |
| IP spoofing / malformed traffic | Review ingress anti-spoofing based on actual ISP addressing; existing invalid-state checks; proposed scoped RAW TCP sanity checks | Avoid strict reverse-path filtering without verifying policy routing and asymmetric paths |
| Port scans | Historical PSD/address-list logic; correct WAN membership first | Heuristic, not a distributed flood detector |
| Distributed low-rate or connection exhaustion | Track aggregate service rates, connection-table use and CPU; develop service-specific limits based on baseline | Per-source/pair limits alone cannot stop many-source attacks; upstream or endpoint defense needed |
| HTTP/TLS/application-layer flood | Reverse proxy/WAF, service rate limiting, caching and authentication at application edge where relevant | No HTTP service published in original export; encrypted/application traffic cannot be reliably classified by these rules |
| Volumetric saturation | ISP/VPS provider scrubbing and incident escalation; arrange upstream filtering before link saturation | Router cannot recover bandwidth already consumed upstream |

## Design and rule ordering

The optional rules use the recorded logical WAN `pppoe-out1` rather than the incomplete WAN list. They do not touch the `direct-ip` dataset, routing marks, NAT or WireGuard keys. The RAW checks run before connection tracking and do not use connection-state. Custom filter chains return traffic to the existing policy if under the example rate; excess packets are dropped only in the narrowly scoped chain. `dst-limit` counts matching packets, not unique connections. No automatic broad attacker blacklist is introduced: shared IPs, spoofing and DNAT address changes can produce collateral blocking. MikroTik's documented dynamic source/target-list approach is an alternative, not a tested deployment here.

The original WAN list contains only ether1. A separate proposed correction, after confirming physical/logical roles and whether the member already exists, is `/interface list member add interface=pppoe-out1 list=WAN`. This may alter both IPv4 and IPv6 policy; assess before applying. Do not remove ether1 without confirming its purpose.

In an isolated lab with recovery access: (1) review existing policies and record counters; (2) stage the relevant custom chains and position jumps ahead of the historical matching accepts, keeping jumps disabled until ready; (3) enable only the intended custom-chain rules first, then their corresponding jump; (4) verify allowed flows and counters before trying another control. RAW examples can be evaluated independently. The forward examples only match destination-NAT traffic, and the historical export has no destination-NAT service; leave them disabled unless an authorized lab publishes one. Do not enable all rules as a group. IPv6 example requires an actual IPv6 WAN policy. Do not rate-limit all WireGuard data; the optional listener rule is limited to packets classified NEW, and can still affect roaming/handshake behavior. Adjust or omit it based on evidence. Do not enable FastTrack for policy-routed IPv4 flows.

## Validation and rollback

Use low-volume authorized lab traffic only, with thresholds lowered in the lab if needed. Confirm normal and above-threshold counters, approved traffic, PPPoE, both WireGuard paths, DNS, IPv4/IPv6 PMTU, and direct/tunnel routing. Measure CPU, memory, connection tracking, packet loss and service responsiveness. Inspect `/ip firewall raw print stats`, `/ip firewall filter print stats` and `/ipv6 firewall filter print stats`. If legitimate traffic is affected, disable the relevant jump first, then the associated custom-chain rules or RAW rule; revert any WAN membership change separately if necessary. Keep a private recovery backup. No public or production flood testing is proposed.

For upstream saturation, preserve incident timestamps and aggregate telemetry, contact the ISP/VPS provider, and follow its mitigation process. Avoid unbounded packet logging on a resource-constrained router.

## References

- [MikroTik DDoS Protection](https://help.mikrotik.com/docs/spaces/ROS/pages/28606504/DDoS%2BProtection)
- [MikroTik Building Advanced Firewall](https://help.mikrotik.com/docs/spaces/ROS/pages/328513/Building%20Advanced%20Firewall)
- [MikroTik Firewall Matchers and Actions](https://help.mikrotik.com/docs/spaces/ROS/pages/250708064/Common%20Firewall%20Matchers%20and%20Actions)
