# Architecture and traffic engineering

## Interface and address plan (anonymized)

| Role | Interface / network | Evidence |
|---|---|---|
| ISP underlay | `ether2` / `pppoe-out1` | PPPoE client adds a default route; uses peer DNS |
| WAN list | `ether1` | Only recorded member; PPPoE interface is absent |
| LAN | `bridge`, `192.168.50.0/24` | Router .1; DHCP pool .2–.254 |
| VPS tunnel | `wireguard-vps`, `10.200.10.0/24` | Router .2; anonymized endpoint 203.0.113.10 |
| Secondary tunnel | `wg1`, `10.200.20.0/24` | Router .1; one peer; inbound UDP 51821 permitted on PPPoE |
| Policy table | `to_vps-tunnel` | FIB enabled; IPv4 default via VPS interface |

The VPS peer label is `Ubuntu-VPS`; operating system configuration and remote peer routing/NAT were not supplied. The secondary peer's actual device and remote address assignment are unknown.

## Logical packet paths

1. LAN or secondary WireGuard traffic enters the router. For IPv4 destinations outside `direct-ip` and not local to the router, prerouting mangle assigns `to_vps-tunnel` with `passthrough=no`.
2. The marked packet is intended to use the custom table's default route via `wireguard-vps`; source NAT is applied on that egress. WireGuard encapsulation requires a reachable public peer via the underlay.
3. An exempt destination does not match those marking rules. Its route follows the remaining lookup policy, normally the main table (connected routes or PPPoE default). Exemption does not necessarily mean Internet egress: a connected destination stays local if routing permits it.
4. Return traffic depends on connection tracking, peer routing, firewall rules and the remote endpoint configuration. These were not tested from the export alone.

## Address classification

`direct-ip` includes private and special-use ranges, plus a historical regional destination dataset. This is IP prefix classification, not a DNS/domain or application-based policy. CDN address changes and IPv6 traffic can lead to different behavior. The published historical configuration retains all 1,747 original IR-AUTO entries; current geographic accuracy is not verified.

## Operational dependencies

- PPPoE service and usable main-table default route.
- Valid WireGuard key material, reachable endpoint and compatible remote configuration.
- Remote gateway forwarding/NAT where Internet egress is required.
- Correct routing table selection and appropriate MTU; both WireGuard interfaces specify 1420.
- Correct firewall policy for physical, logical WAN and tunnel interfaces.
- Correct source list, DHCP and DNS configuration. The static `router.lan` entry points to an address from a different subnet than the configured LAN; review before reuse.

No failover guarantee, kill switch, throughput benchmark or remote-client isolation is established by the export.
