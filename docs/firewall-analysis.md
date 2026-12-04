# Firewall analysis

This review describes the exported rules in their original order. Rule numbering below is local to this document; RouterOS runtime indices can differ.

## IPv4 input (traffic addressed to the router)

| Order | Rule behavior | Review |
|---|---|---|
| 1 | Permit UDP 51821 on `pppoe-out1` | WireGuard listener exception; confirm exposure is intended |
| 2 | Accept established, related, untracked | State-based handling; not a new-connection allowlist |
| 3 | Drop invalid | Reject invalid state; asymmetric routing requires care |
| 4 | Permit ICMP | Useful diagnostics; no explicit rate policy shown |
| 5 | Drop new TCP sources in `port-scanners` on WAN list | Depends on correct logical WAN membership |
| 6 | Add new TCP sources matching `psd=21,3s,3,1` to `port-scanners` for one hour | Heuristic classifier; not an IDS or proof of detection |
| 7 | Accept loopback destination | Historical CAPsMAN-related rule |
| 8 | Drop input not arriving from LAN list | LAN is broadly trusted by this rule set; consider least privilege |

The output rule is interleaved in the export but is a separate chain. It permits UDP on PPPoE without a destination-port match, despite its NTP comment. There is no final explicit output deny in the export.

## IPv4 forward (transit traffic)

| Order | Rule behavior | Review |
|---|---|---|
| 1–2 | Accept matching inbound/outbound IPsec policy | Rules alone do not prove an active IPsec tunnel |
| 3 | FastTrack established/related | Disabled in the source; appropriate to avoid bypassing non-main routing marks |
| 4 | Accept established/related/untracked | Stateful return/transit handling |
| 5 | Drop invalid | Review asymmetric flow behavior if relevant |
| 6 | Drop new, non-dstnatted traffic from WAN list | PPPoE is not on the list; scope requires correction/validation |

There is no general explicit final forward deny. Unmatched traffic is accepted by default. Tunnel-to-LAN and other inter-interface transit restrictions must therefore be reviewed against the intended trust model.

## IPv6

The export contains a separate IPv6 input and forward baseline: state checks, ICMPv6 exceptions, invalid/special-address filtering, IPsec-related exceptions and non-LAN drops. IPv6 FastTrack is enabled in the export. No IPv6 WireGuard address or IPv6 equivalent of the destination-routing policy is shown. Do not infer IPv6 tunnel enforcement or runtime IPv6 reachability.

## Port scan and denial-of-service controls

PSD classifies a source based on weighted destination-port activity within a configured time window. Here it applies to new TCP traffic in the input chain from the WAN interface list. The drop rule precedes the classifier, so listed sources may be blocked on subsequent matching packets. The detector itself adds a list entry; it does not explicitly drop the triggering packet. This is not a forwarded-traffic scan detection policy. No runtime counters or attack tests were supplied.

`tcp-syncookies=yes` enables SYN-cookie handling for certain TCP SYN backlog conditions on the router. It does not demonstrate protection of downstream services, upstream link capacity or general DDoS mitigation. No dedicated DDoS rate-classification/raw drop policy is present in the historical export. A separate [proposed defense extension](ddos-defense.md) is supplied for lab evaluation only.

See [security assessment](security-assessment.md) for proposed improvements and [validation](validation.md) for a lab-only verification plan.
