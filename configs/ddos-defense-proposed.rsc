# PROPOSED RouterOS v7 defense extension -- NOT historical production configuration.
# Documentation / authorized isolated lab only. All new rules disabled.
# Do not import blindly, including on the original device. Review order and scope.
# Read docs/ddos-defense.md before manually staging the rules.
# Existing tcp-syncookies=yes is retained in routeros-sanitized.rsc.
# WAN membership correction is a separate proposed change (see documentation).

/ip firewall raw
add chain=prerouting in-interface=pppoe-out1 protocol=tcp tcp-flags=fin,syn action=drop disabled=yes comment="DDOS-LAB: invalid SYN FIN"
add chain=prerouting in-interface=pppoe-out1 protocol=tcp tcp-flags=syn,rst action=drop disabled=yes comment="DDOS-LAB: invalid SYN RST"

/ip firewall filter
# Custom chains: illustrative packet rates, not measured capacity limits.
# RETURN resumes the existing policy; it does not grant service access.
add chain=ddos-lab-echo action=return dst-limit=10/1s,20,src-address/10s disabled=yes comment="DDOS-LAB: echo per-source baseline"
add chain=ddos-lab-echo action=drop disabled=yes comment="DDOS-LAB: excess echo requests"
add chain=ddos-lab-wg action=return dst-limit=30/1s,60,src-address/10s disabled=yes comment="DDOS-LAB: new WG UDP per-source baseline"
add chain=ddos-lab-wg action=drop disabled=yes comment="DDOS-LAB: excess new WG UDP"
add chain=ddos-lab-tcp action=return dst-limit=32/1s,64,src-and-dst-addresses/10s disabled=yes comment="DDOS-LAB: new TCP SYN per-pair baseline"
add chain=ddos-lab-tcp action=drop disabled=yes comment="DDOS-LAB: excess new TCP SYN"
add chain=ddos-lab-udp action=return dst-limit=100/1s,200,src-and-dst-addresses/10s disabled=yes comment="DDOS-LAB: new UDP per-pair baseline"
add chain=ddos-lab-udp action=drop disabled=yes comment="DDOS-LAB: excess new UDP"
# Jump rules MUST be positioned before the existing relevant accept rules.
# Place echo before existing ICMP accept. Place WG before existing UDP 51821 accept.
add chain=input in-interface=pppoe-out1 protocol=icmp icmp-options=8:0 action=jump jump-target=ddos-lab-echo disabled=yes comment="DDOS-LAB: inspect WAN IPv4 echo"
add chain=input in-interface=pppoe-out1 protocol=udp dst-port=51821 connection-state=new action=jump jump-target=ddos-lab-wg disabled=yes comment="DDOS-LAB: inspect new WG UDP"
# Optional future published services ONLY; no destination NAT rule in original export.
# Place before existing forward accept rules after confirming intended policy.
add chain=forward in-interface=pppoe-out1 connection-state=new connection-nat-state=dstnat protocol=tcp tcp-flags=syn,!ack action=jump jump-target=ddos-lab-tcp disabled=yes comment="DDOS-LAB: inspect new inbound DNAT TCP"
add chain=forward in-interface=pppoe-out1 connection-state=new connection-nat-state=dstnat protocol=udp action=jump jump-target=ddos-lab-udp disabled=yes comment="DDOS-LAB: inspect new inbound DNAT UDP"
# IPv6 echo-only example. Preserve essential ICMPv6 and neighbor discovery.
/ipv6 firewall filter
add chain=ddos-lab-v6echo action=return dst-limit=10/1s,20,src-address/10s disabled=yes comment="DDOS-LAB: IPv6 echo per-source baseline"
add chain=ddos-lab-v6echo action=drop disabled=yes comment="DDOS-LAB: excess IPv6 echo"
# Place before existing ICMPv6 accept if IPv6 WAN is actually in use.
add chain=input in-interface=pppoe-out1 protocol=icmpv6 icmp-options=128:0 action=jump jump-target=ddos-lab-v6echo disabled=yes comment="DDOS-LAB: inspect WAN IPv6 echo"
