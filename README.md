# MikroTik Network Security, DDoS Mitigation, WireGuard VPN & Policy-Based Routing

![Platform](https://img.shields.io/badge/Platform-MikroTik%20RouterOS-blue) ![Focus](https://img.shields.io/badge/Focus-Network%20Security-16794b) ![Status](https://img.shields.io/badge/Evidence-Configuration%20review-orange)

## Project overview

A RouterOS configuration case study combining perimeter firewall policies, encrypted WireGuard connectivity, destination-based split tunneling and automated address-list maintenance. The project documents an existing configuration and evaluates its security controls and limitations rather than presenting it as a fully hardened deployment.

**Platform:** MikroTik RB941-2nD; RouterOS 7.25.2 (as recorded in the supplied export).

**Evidence:** sanitized RouterOS text export. No packet captures, live rule counters, peer handshakes or VPS-side configuration were supplied. The design is documented from configuration; operational effectiveness has not been independently verified.

## Architecture

![Logical topology](diagrams/topology.svg)

The diagram represents logical traffic paths, not separate physical Internet links. Both WireGuard transport and direct traffic depend on the ISP connection. Addresses are anonymized.

## Engineering scope

| Area | Configuration evidence |
|---|---|
| Network security | IPv4/IPv6 filtering, connection tracking, TCP port-scan classification, SYN cookies, restricted MAC management |
| Secure connectivity | Two WireGuard interfaces, a remote VPS peer and a separate peer interface |
| Traffic engineering | Destination-based routing marks, custom FIB table, PPPoE default route, per-egress source NAT |
| Network services | LAN DHCP, DNS forwarding, NTP, interface lists |
| Automation | RouterOS script for fetching and refreshing a destination address list |
| Security assessment | Rule-order analysis, WAN coverage, peer scope, management exposure and update integrity |

## Traffic routing design

The `direct-ip` address list exempts selected destination prefixes from the custom routing mark. For non-local destinations outside that list, the two IPv4 prerouting rules mark traffic sourced from the LAN or the `wg1` subnet for lookup in `to_vps-tunnel`. That table contains a default route via `wireguard-vps`. The main table receives the PPPoE default route. Masquerade is configured for both egress interfaces.

IPv4 FastTrack is disabled in the export, consistent with policy routing outside the main table. This is a destination-based IPv4 design, not an application-aware classifier or a verified failover policy.

## Security controls and review

The historical configuration contains state-based input/forward rules, PSD-based TCP scan classification with a one-hour address-list timeout, SYN cookies, and several management restrictions. A configuration review identified a WAN interface-list mismatch affecting the scan and inbound forwarding rules. Full DDoS mitigation, tunnel failure behavior and IPv6 path parity are not demonstrated. A separate proposed, disabled defense extension covers selected flood patterns and documents upstream and application-layer controls; it has not been applied or tested. Findings and recommended changes are documented separately; the historical rule order is preserved.

## Repository contents

| File | Purpose |
|---|---|
| [Sanitized RouterOS export](configs/routeros-sanitized.rsc) | Historical configuration, for documentation only |
| [Architecture and routing](docs/architecture.md) | Address plan, traffic paths and dependencies |
| [Firewall analysis](docs/firewall-analysis.md) | Rule sequence, scope and security limitations |
| [Automation notes](docs/address-list-automation.md) | Existing script workflow and reliability concerns |
| [Proposed DDoS rules](configs/ddos-defense-proposed.rsc) | Disabled, optional lab configuration |
| [Layered DDoS defense](docs/ddos-defense.md) | Threat coverage, staging, limitations and rollback |
| [Security assessment](docs/security-assessment.md) | Prioritized hardening recommendations |
| [Validation and troubleshooting](docs/validation.md) | Safe lab verification plan and read-only commands |
| [References](docs/references.md) | Vendor documentation and terminology |
| [Diagram source](diagrams/topology.dot) | Editable Graphviz topology |

## Privacy and reproducibility

Device identifiers, PPPoE username, WireGuard public keys, site addresses and MAC addresses have been anonymized. All 1,747 original `IR-AUTO` public IPv4 prefixes are retained verbatim and in order, as requested. This historical Iran destination dataset is not a verified current or exhaustive geolocation list; its provenance and redistribution terms should be checked before public release. The original update threshold is retained. No binary backup or private keys are included.

**Do not import this export into a live router.** Placeholders, omitted data and historical configuration issues require deliberate adaptation and verification in an isolated, authorized lab. The VPS configuration was not supplied. Any proposed improvements or tests are not claims of completed remediation or successful testing.
