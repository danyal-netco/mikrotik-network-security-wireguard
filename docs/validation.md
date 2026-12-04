# Validation and troubleshooting plan

**Status: not executed.** These are proposed checks for an isolated, authorized RouterOS lab with synthetic endpoints and prefixes. No fabricated command output, counters, screenshots or performance measurements are provided.

## Read-only inspection

Run on a suitably configured test router. Redact peer keys, actual endpoints, subscriber information and device identifiers before sharing outputs.

```routeros
/interface list member print
/interface pppoe-client print
/ip firewall filter print stats
/ip firewall mangle print stats
/ip firewall nat print stats
/ip firewall address-list print where list=port-scanners
/ipv6 firewall filter print stats
/routing table print
/ip route print detail
/interface wireguard print
/interface wireguard peers print detail
/ip service print
/system scheduler print
/log print
```

## Acceptance matrix

| ID | Check | Expected observation / acceptance criterion | Status |
|---|---|---|---|
| V01 | PPPoE connectivity | Main default active and test endpoint reachable | Not run |
| V02 | Interface membership | Logical WAN ingress correctly covered by intended filter rules; source export has a mismatch | Not run |
| V03 | WireGuard | Recent handshake and bidirectional traffic with lab peer; remote routing confirmed | Not run |
| V04 | Direct destination | A synthetic exempt test prefix follows the intended main-table route | Not run |
| V05 | Selected destination | A non-local, non-exempt test prefix increments mangle counters and uses the tunnel egress | Not run |
| V06 | Secondary peer | Expected source policy applies; unauthorized access to other zones denied according to defined policy | Not run |
| V07 | Port scan classification | With a controlled, low-volume authorized lab probe, inspect PSD/list counters and subsequent drop behavior; no public targets | Not run |
| V08 | Management exposure | Allowed administrative access works; untrusted interfaces cannot reach management, DNS or NTP beyond policy | Not run |
| V09 | Tunnel outage | Observed behavior matches a documented fail-open/fail-closed requirement | Not run |
| V10 | IPv6 | Check actual IPv6 connectivity and whether its route matches policy requirements | Not run |
| V11 | Address-list update | Test valid/invalid synthetic datasets, short list rejection and rollback in an isolated clone | Not run |

## Proposed DDoS extension checks

See [DDoS defense](ddos-defense.md) for staging and rollback. Record normal traffic and controlled lab counters for each optional rule; check WireGuard handshakes, direct/tunnel egress, IPv6 essentials and resource impact. All checks remain **not run**.

## Troubleshooting approach

1. Check underlay link and PPPoE before diagnosing overlay routing.
2. Inspect WireGuard handshake and RX/TX counters, then verify the remote peer configuration.
3. Review mangle counters, destination-list membership and the selected routing table.
4. Inspect NAT and forward rules in order; distinguish input traffic from forwarded traffic.
5. Confirm WAN interface-list membership when scan-defense counters remain zero.
6. Check DNS, MTU and IPv6 separately if a service behaves differently from basic IPv4 tests.

For each test record the date, lab topology, expected result, observed result and sanitized evidence. Mark failures honestly and link any actual remediation to a separate commit. Avoid load/flood testing on production links or third-party infrastructure.
