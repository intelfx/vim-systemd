" Filename:     systemdnetwork.vim
" Purpose:      Vim syntax file
" Language:     systemd .network files, see systemd.network(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar, common value types, [Match], and [SR-IOV] are defined here
runtime syntax/shared/systemdnetworkcommon.vim

" The sections and directives are listed in the same order as in the manual page.
" Source: src/network/networkd-network-gperf.gperf

" === 1. [Match] and [Link] ===

syn region sdNetworkMatchBlock matchgroup=sdHeader start=/^\s*\[Match\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkMatchKey,sdNetMatchKey,sdNetConditionKey,@sdLine
syn match sdNetworkMatchKey contained /^\s*BSSID\s*=\s*/ nextgroup=sdEtherAddrList
syn match sdNetworkMatchKey contained /^\s*Name\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdIfnameAltList
syn match sdNetworkMatchKey contained /^\s*\%(SSID\|WLANInterfaceType\)\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdWordList

syn region sdNetworkLinkBlock matchgroup=sdHeader start=/^\s*\[Link\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkLinkKey,@sdLine
syn match sdNetworkLinkKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdHwAddr,@sdIPAddress
syn match sdNetworkLinkKey contained /^\s*MTUBytes\s*=\s*/ nextgroup=@sdMTU
syn match sdNetworkLinkKey contained /^\s*\%(ARP\|Multicast\|AllMulticast\|Promiscuous\|Unmanaged\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkLinkKey contained /^\s*Group\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkLinkKey contained /^\s*RequiredForOnline\s*=\s*/ nextgroup=sdBool,sdOperState
syn match sdNetworkLinkKey contained /^\s*RequiredFamilyForOnline\s*=\s*/ nextgroup=sdRequiredFamily
syn match sdNetworkLinkKey contained /^\s*ActivationPolicy\s*=\s*/ nextgroup=sdActivationPolicy

" Source: src/libsystemd/sd-network/network-util.c — parse_operational_state_range()
let s:operstate = '\%(missing\|off\|no-carrier\|dormant\|degraded-carrier\|carrier\|degraded\|enslaved\|routable\)'
exe 'syn match sdOperState      contained /\%(' .. s:operstate .. '\%(:' .. s:operstate .. '\=\)\=\|:' .. s:operstate .. '\)\S\@!/'
" Source: src/libsystemd/sd-network/network-util.c — link_required_address_family_table[]
syn keyword sdRequiredFamily   contained any ipv4 ipv6 both
" Source: src/network/networkd-network.c — activation_policy_table[]
syn keyword sdActivationPolicy contained up always-up manual always-down down bound

" === 2. [Network] ===

syn region sdNetworkBlock matchgroup=sdHeader start=/^\s*\[Network\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkKey,@sdLine
syn match sdNetworkKey contained /^\s*Description\s*=\s*/ nextgroup=sdString
" --- DHCP and link-local addressing ---
syn match sdNetworkKey contained /^\s*DHCP\s*=\s*/ nextgroup=sdBool,sdIPFamily,sdLegacyFamily
syn match sdNetworkKey contained /^\s*DHCPRelay\s*=\s*/ nextgroup=sdDHCPRelayMode
syn match sdNetworkKey contained /^\s*DHCPServer\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*LinkLocalAddressing\s*=\s*/ nextgroup=sdBool,sdIPFamily,sdLinkLocalCompat
syn match sdNetworkKey contained /^\s*IPv6LinkLocalAddressGenerationMode\s*=\s*/ nextgroup=sdIPv6LLMode
syn match sdNetworkKey contained /^\s*IPv6StableSecretAddress\s*=\s*/ nextgroup=sdIPv6Address,sdNullAddressErr
syn match sdNetworkKey contained /^\s*IPv4LLStartAddress\s*=\s*/ nextgroup=sdIPv4LLAddress
syn match sdNetworkKey contained /^\s*\%(IPv4LLRoute\|DefaultRouteOnDevice\)\s*=\s*/ nextgroup=sdBool
" --- Name resolution ---
syn match sdNetworkKey contained /^\s*\%(LLMNR\|MulticastDNS\)\s*=\s*/ nextgroup=sdBool,sdResolveSupport
syn match sdNetworkKey contained /^\s*DNSOverTLS\s*=\s*/ nextgroup=sdBool,sdDNSOverTLSMode
syn match sdNetworkKey contained /^\s*DNSSEC\s*=\s*/ nextgroup=sdBool,sdDNSSECMode
syn match sdNetworkKey contained /^\s*DNSSECNegativeTrustAnchors\s*=\s*/ nextgroup=sdDomainList
syn match sdNetworkKey contained /^\s*DNS\s*=\s*/ nextgroup=sdDNSServerList
syn match sdNetworkKey contained /^\s*DNSDefaultRoute\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*Domains\s*=\s*/ nextgroup=sdRouteDomainList
syn match sdNetworkKey contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains
syn match sdNetworkKey contained /^\s*NTP\s*=\s*/ nextgroup=sdServerList
" --- LLDP ---
syn match sdNetworkKey contained /^\s*LLDP\s*=\s*/ nextgroup=sdBool,sdLLDPMode
syn match sdNetworkKey contained /^\s*EmitLLDP\s*=\s*/ nextgroup=sdBool,sdEmitLLDPMode
" --- Carrier ---
syn match sdNetworkKey contained /^\s*BindCarrier\s*=\s*/ nextgroup=sdWordList
syn match sdNetworkKey contained /^\s*IgnoreCarrierLoss\s*=\s*/ nextgroup=sdBoolWord,sdDuration
syn match sdNetworkKey contained /^\s*\%(ActiveSlave\|PrimarySlave\|ConfigureWithoutCarrier\|KeepMaster\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*KeepConfiguration\s*=\s*/ nextgroup=sdBool,sdKeepConfiguration
" --- Addresses, routes, and forwarding ---
syn match sdNetworkKey contained /^\s*Address\s*=\s*/ nextgroup=@sdIPAddress,@sdIPPrefix
syn match sdNetworkKey contained /^\s*Gateway\s*=\s*/ nextgroup=@sdIPAddress
syn match sdNetworkKey contained /^\s*\%(IPv4Forwarding\|IPv6Forwarding\|IPv4AcceptLocal\|IPv4RouteLocalnet\|IPv4SrcValidMark\|IPv4ProxyARP\|IPv4ProxyARPPrivateVLAN\|IPv6ProxyNDP\|MPLSRouting\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*IPMasquerade\s*=\s*/ nextgroup=sdBool,sdIPFamily,sdFamilyBoth
syn match sdNetworkKey contained /^\s*IPv4ReversePathFilter\s*=\s*/ nextgroup=sdReversePathFilter
syn match sdNetworkKey contained /^\s*MulticastIGMPVersion\s*=\s*/ nextgroup=sdIGMPVersion
syn match sdNetworkKey contained /^\s*IPv6PrivacyExtensions\s*=\s*/ nextgroup=sdBool,sdIPv6Privacy
syn match sdNetworkKey contained /^\s*\%(IPv6AcceptRA\|IPv6SendRA\|DHCPPrefixDelegation\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*IPv6DuplicateAddressDetection\s*=\s*/ nextgroup=sdInt
syn match sdNetworkKey contained /^\s*IPv6HopLimit\s*=\s*/ nextgroup=sdByteVal
syn match sdNetworkKey contained /^\s*IPv6MTUBytes\s*=\s*/ nextgroup=@sdIPv6MTU
syn match sdNetworkKey contained /^\s*\%(IPv4DuplicateAddressDetectionTimeoutSec\|IPv6RetransmissionTimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkKey contained /^\s*\%(IPv6ProxyNDPAddress\|ProxyNeighbor\)\s*=\s*/ nextgroup=@sdIPAddress,sdNullAddressErr
" --- Other interfaces ---
syn match sdNetworkKey contained /^\s*\%(BatmanAdvanced\|Bond\|Bridge\|VRF\)\s*=\s*/ nextgroup=sdIfname
syn match sdNetworkKey contained /^\s*\%(IPoIB\|IPVLAN\|IPVTAP\|MACsec\|MACVLAN\|MACVTAP\|Tunnel\|VLAN\|VXLAN\|Xfrm\)\s*=\s*/ nextgroup=sdIfnameList
" --- Legacy (deprecated, accepted for compat) ---
syn match sdNetworkKey contained /^\s*\%(DHCPv6PrefixDelegation\|IPv4LL\|IPv6AcceptRouterAdvertisements\|ProxyARP\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkKey contained /^\s*IPForward\s*=\s*/ nextgroup=sdBool,sdIPFamily,sdLegacyForward
syn match sdNetworkKey contained /^\s*IPv6PrefixDelegation\s*=\s*/ nextgroup=sdBool,sdIPv6PD
syn match sdNetworkKey contained /^\s*IPv6Token\s*=\s*/ nextgroup=sdIPv6Token
syn match sdNetworkKey contained /^\s*L2TP\s*=\s*/ nextgroup=sdString

" Source: src/network/networkd-util.c — address_family_table[]
syn keyword sdIPFamily     contained ipv4 ipv6
" Source: src/network/networkd-util.c — dhcp_deprecated_address_family_table[]
syn keyword sdLegacyFamily      contained none both v4 v6
syn keyword sdLegacyForward     contained kernel
syn keyword sdFamilyBoth        contained both
" Source: src/network/networkd-dhcp-relay.c — dhcp_relay_interface_mode_table[]
syn keyword sdDHCPRelayMode     contained upstream downstream
" Source: src/network/networkd-ipv6ll.c — ipv6_link_local_address_gen_mode_table[]
" Legacy names, accepted for compat
syn keyword sdLinkLocalCompat    contained fallback fallback-ipv4
syn keyword sdIPv6LLMode        contained eui64 none stable-privacy random
" Source: src/network/networkd-ipv4ll.c — config_parse_ipv4ll_address()
syn match   sdIPv4LLAddress     contained /169\.254\.\%(25[0-4]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\)\.\%(25[0-5]\|2[0-4]\d\|1\d\d\|[1-9]\=\d\)\S\@!/
" Source: src/network/networkd-dns.c — config_parse_domains()
"   the domains with the '~' prefix are only used for routing
" Source: src/network/networkd-dns.c — config_parse_domains()
syn match   sdRouteDomainErr   contained containedin=sdRouteDomainList /\~\=\%(\S*\.\)\=localhost\%(\.localdomain\)\=\.\=\S\@!/
" Source: src/network/networkd-lldp-rx.c — lldp_mode_table[]
syn keyword sdLLDPMode          contained routers-only
" Source: src/network/networkd-lldp-tx.c — lldp_multicast_mode_table[]
syn keyword sdEmitLLDPMode      contained nearest-bridge non-tpmr-bridge customer-bridge
" Source: src/network/networkd-network.c — keep_configuration_table[]
"   'dhcp' and 'dhcp-on-stop' are the obsolete names of 'dynamic' and 'dynamic-on-stop'
syn keyword sdKeepConfiguration contained dynamic dynamic-on-stop static dhcp dhcp-on-stop
" Source: src/network/networkd-sysctl.c — ip_reverse_path_filter_table[], ipv4_force_igmp_version_table[]
syn keyword sdReversePathFilter contained no strict loose
syn keyword sdIGMPVersion       contained no v1 v2 v3
" Source: src/network/networkd-radv.c — radv_prefix_delegation_table[]
syn keyword sdIPv6PD            contained static dhcpv6

" === 3. Addresses, neighbors, and routes ===

syn region sdNetworkAddressBlock matchgroup=sdHeader start=/^\s*\[Address\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkAddressKey,@sdLine
syn match sdNetworkAddressKey contained /^\s*\%(Address\|Peer\)\s*=\s*/ nextgroup=@sdIPAddress,@sdIPPrefix
syn match sdNetworkAddressKey contained /^\s*Broadcast\s*=\s*/ nextgroup=sdBoolWord,sdIPv4Address,sdNullAddressErr
syn match sdNetworkAddressKey contained /^\s*Label\s*=\s*/ nextgroup=sdAddressLabel
syn match sdNetworkAddressKey contained /^\s*PreferredLifetime\s*=\s*/ nextgroup=sdLifetime
syn match sdNetworkAddressKey contained /^\s*Scope\s*=\s*/ nextgroup=sdRouteScope
syn match sdNetworkAddressKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkAddressKey contained /^\s*\%(HomeAddress\|ManageTemporaryAddress\|AddPrefixRoute\|AutoJoin\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkAddressKey contained /^\s*DuplicateAddressDetection\s*=\s*/ nextgroup=sdBool,sdIPFamily,sdDADFamily
syn match sdNetworkAddressKey contained /^\s*NetLabel\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkAddressKey contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNetNFTSetList
" Legacy (deprecated, accepted for compat)
syn match sdNetworkAddressKey contained /^\s*PrefixRoute\s*=\s*/ nextgroup=sdBool

" Source: src/network/networkd-address-label.c — address_label_valid()
syn match   sdAddressLabel  contained /[ -~]\{1,15}$/
" Source: src/network/networkd-address.c — config_parse_address_lifetime()
syn keyword sdLifetime      contained forever infinity 0
" Source: src/network/networkd-util.c — duplicate_address_detection_address_family_table[]
syn keyword sdDADFamily     contained none both
" SOURCE:FAMILY:TABLE:SET
" Source: src/shared/firewall-util.c — config_parse_nft_set()
syn match   sdNetNFTSet     contained /\%(address\|prefix\|ifindex\):\%(arp\|bridge\|inet\|ip\|ip6\|netdev\):\a[A-Za-z0-9/\\_.]*:\a[A-Za-z0-9/\\_.]*\S\@!/
syn region  sdNetNFTSetList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNetNFTSet,@sdList

syn region sdNetworkNeighborBlock matchgroup=sdHeader start=/^\s*\[Neighbor\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkNeighborKey,@sdLine
syn match sdNetworkNeighborKey contained /^\s*Address\s*=\s*/ nextgroup=@sdIPAddress
syn match sdNetworkNeighborKey contained /^\s*\%(LinkLayerAddress\|MACAddress\)\s*=\s*/ nextgroup=sdHwAddr,@sdIPAddress

syn region sdNetworkAddressLabelBlock matchgroup=sdHeader start=/^\s*\[IPv6AddressLabel\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkAddressLabelKey,@sdLine
syn match sdNetworkAddressLabelKey contained /^\s*Label\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkAddressLabelKey contained /^\s*Prefix\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix

syn region sdNetworkRuleBlock matchgroup=sdHeader start=/^\s*\[RoutingPolicyRule\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkRuleKey,@sdLine
syn match sdNetworkRuleKey contained /^\s*TypeOfService\s*=\s*/ nextgroup=sdByteVal
syn match sdNetworkRuleKey contained /^\s*\%(From\|To\)\s*=\s*/ nextgroup=@sdIPAddress,@sdIPPrefix
syn match sdNetworkRuleKey contained /^\s*FirewallMark\s*=\s*/ nextgroup=sdFirewallMark
syn match sdNetworkRuleKey contained /^\s*Table\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkRuleKey contained /^\s*Priority\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkRuleKey contained /^\s*GoTo\s*=\s*/ nextgroup=sdUInt,sdZeroErr
syn match sdNetworkRuleKey contained /^\s*\%(IncomingInterface\|OutgoingInterface\)\s*=\s*/ nextgroup=sdIfname
syn match sdNetworkRuleKey contained /^\s*\%(L3MasterDevice\|InvertRule\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkRuleKey contained /^\s*\%(SourcePort\|DestinationPort\)\s*=\s*/ nextgroup=sdPortRange
syn match sdNetworkRuleKey contained /^\s*IPProtocol\s*=\s*/ nextgroup=sdIPProtocol,sdIPProtocolNum
syn match sdNetworkRuleKey contained /^\s*Family\s*=\s*/ nextgroup=sdIPFamily,sdFamilyBoth
syn match sdNetworkRuleKey contained /^\s*User\s*=\s*/ nextgroup=sdUser
syn match sdNetworkRuleKey contained /^\s*SuppressPrefixLength\s*=\s*/ nextgroup=sdPrefixLength
syn match sdNetworkRuleKey contained /^\s*SuppressInterfaceGroup\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkRuleKey contained /^\s*Type\s*=\s*/ nextgroup=sdRuleType

" MARK[/MASK]
let s:uint = '+\=\%(0[xX]\x\+\|0[bB][01]\+\|0[oO]\o\+\|\d\+\)'
exe 'syn match sdFirewallMark contained /' .. s:uint .. '\%(\/' .. s:uint .. '\)\=\S\@!/'
syn match   sdPrefixLength  contained /+\=0*\%(12[0-8]\|1[01]\d\|\d\{1,2}\)\S\@!/
" Source: src/network/networkd-routing-policy-rule.c — fr_act_type_table[]
syn keyword sdRuleType      contained table goto nop blackhole unreachable prohibit

syn region sdNetworkNextHopBlock matchgroup=sdHeader start=/^\s*\[NextHop\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkNextHopKey,@sdLine
syn match sdNetworkNextHopKey contained /^\s*Id\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkNextHopKey contained /^\s*Gateway\s*=\s*/ nextgroup=@sdIPAddress
syn match sdNetworkNextHopKey contained /^\s*Family\s*=\s*/ nextgroup=sdIPFamily
syn match sdNetworkNextHopKey contained /^\s*\%(OnLink\|Blackhole\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkNextHopKey contained /^\s*Group\s*=\s*/ nextgroup=sdNextHopGroupList
" ID[:WEIGHT]
syn match   sdNextHopGroup     contained /+\=0*[1-9]\d*\%(:+\=0*\%(25[0-6]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\)\)\=\S\@!/
syn region  sdNextHopGroupList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNextHopGroup,@sdList

syn region sdNetworkRouteBlock matchgroup=sdHeader start=/^\s*\[Route\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkRouteKey,@sdLine
syn match sdNetworkRouteKey contained /^\s*Gateway\s*=\s*/ nextgroup=@sdIPAddress,sdGatewayFrom
syn match sdNetworkRouteKey contained /^\s*GatewayOnLink\s*=\s*/ nextgroup=sdBool
syn match sdNetworkRouteKey contained /^\s*\%(Destination\|Source\)\s*=\s*/ nextgroup=@sdIPAddress,@sdIPPrefix
syn match sdNetworkRouteKey contained /^\s*Metric\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkRouteKey contained /^\s*IPv6Preference\s*=\s*/ nextgroup=sdRouterPreference
syn match sdNetworkRouteKey contained /^\s*Scope\s*=\s*/ nextgroup=sdRouteScope
syn match sdNetworkRouteKey contained /^\s*PreferredSource\s*=\s*/ nextgroup=@sdIPAddress,sdBoolNo
syn match sdNetworkRouteKey contained /^\s*Table\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkRouteKey contained /^\s*HopLimit\s*=\s*/ nextgroup=sdByteVal,sdZeroErr
syn match sdNetworkRouteKey contained /^\s*Protocol\s*=\s*/ nextgroup=sdRouteProtocol
syn match sdNetworkRouteKey contained /^\s*Type\s*=\s*/ nextgroup=sdRouteType
syn match sdNetworkRouteKey contained /^\s*\%(InitialCongestionWindow\|InitialAdvertisedReceiveWindow\)\s*=\s*/ nextgroup=sdTCPWindow
syn match sdNetworkRouteKey contained /^\s*\%(QuickAck\|FastOpenNoCookie\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkRouteKey contained /^\s*MTUBytes\s*=\s*/ nextgroup=@sdMTU
syn match sdNetworkRouteKey contained /^\s*TCPAdvertisedMaximumSegmentSize\s*=\s*/ nextgroup=sdDatasize,sdZeroErr
syn match sdNetworkRouteKey contained /^\s*TCPCongestionControlAlgorithm\s*=\s*/ nextgroup=sdString
syn match sdNetworkRouteKey contained /^\s*TCPRetransmissionTimeoutSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkRouteKey contained /^\s*MultiPathRoute\s*=\s*/ nextgroup=sdMultiPathRoute,sdMultiPathDevice
syn match sdNetworkRouteKey contained /^\s*NextHop\s*=\s*/ nextgroup=sdUInt,sdZeroErr
" Legacy (deprecated, accepted for compat)
syn match sdNetworkRouteKey contained /^\s*GatewayOnlink\s*=\s*/ nextgroup=sdBool
syn match sdNetworkRouteKey contained /^\s*TTLPropagate\s*=\s*/ nextgroup=sdString

syn case ignore
syn keyword sdBoolNo           contained no n false f off
syn case match
syn match   sdBoolNo           contained /0\S\@!/
" Source: src/network/networkd-route-nexthop.c — config_parse_gateway()
syn keyword sdGatewayFrom      contained _dhcp4 _dhcp _ipv6ra
" Source: src/network/networkd-route-util.c — route_scope_table[], route_protocol_table[], route_type_table[]
syn keyword sdRouteScope       contained global site link host nowhere
syn match   sdRouteScope       contained /+\=0*\%(25[0-5]\|2[0-4]\d\|1\=\d\{1,2}\)\S\@!/
syn keyword sdRouteProtocol    contained kernel boot static
syn match   sdRouteProtocol    contained /+\=0*\%(25[0-5]\|2[0-4]\d\|1\=\d\{1,2}\)\S\@!/
syn keyword sdRouteType        contained unicast local broadcast anycast multicast blackhole unreachable prohibit throw nat xresolve
" Source: src/libsystemd-network/sd-ndisc-router.c — ndisc_router_preference_table[]
syn keyword sdRouterPreference contained low medium high
" Source: src/network/networkd-util.c — config_parse_tcp_window()
syn match   sdTCPWindow        contained /+\=0*\%(102[0-3]\|10[01]\d\|[1-9]\d\{,2}\)\S\@!/
" [ADDRESS][@DEVICE] [WEIGHT]
" Source: src/network/networkd-route-nexthop.c — config_parse_multipath_route()
syn match   sdMultiPathRoute   contained /\%(\d\{1,3}\%(\.\d\{1,3}\)\{3}\|\x*:\x*:[0-9A-Fa-f:.]*\)\%(@\|\_s\)\@=/ nextgroup=sdMultiPathDevice,sdMultiPathWeight
syn match   sdMultiPathDevice  contained /@[!-$&-.0-9;-~]\+/ nextgroup=sdMultiPathWeight
syn match   sdMultiPathWeight  contained /\s\+0*\%(25[0-6]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\)\S\@!/

" === 4. DHCP clients and router advertisements ===

syn region sdNetworkDHCPv4Block matchgroup=sdHeader start=/^\s*\[DHCPv4\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPv4Key,@sdLine
" --- Requests ---
syn match sdNetworkDHCPv4Key contained /^\s*RequestAddress\s*=\s*/ nextgroup=sdIPv4Address,sdNullAddressErr
syn match sdNetworkDHCPv4Key contained /^\s*\%(SendHostname\|SendHostnameUpdates\|SendRelease\|SendDecline\|Anonymize\|RapidCommit\|IPv6OnlyMode\|BOOTP\|RequestBroadcast\|QuickAck\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPv4Key contained /^\s*Hostname\s*=\s*/ nextgroup=sdHostname
syn match sdNetworkDHCPv4Key contained /^\s*MUDURL\s*=\s*/ nextgroup=sdURL
syn match sdNetworkDHCPv4Key contained /^\s*ClientIdentifier\s*=\s*/ nextgroup=sdDHCPClientId
syn match sdNetworkDHCPv4Key contained /^\s*VendorClassIdentifier\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkDHCPv4Key contained /^\s*UserClass\s*=\s*/ nextgroup=sdQuotedWordList
syn match sdNetworkDHCPv4Key contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkDHCPv4Key contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkDHCPv4Key contained /^\s*IAID\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkDHCPv4Key contained /^\s*RequestOptions\s*=\s*/ nextgroup=sdDHCPOptionCodeList
syn match sdNetworkDHCPv4Key contained /^\s*\%(SendOption\|SendVendorOption\)\s*=\s*/ nextgroup=sdDHCPOption
syn match sdNetworkDHCPv4Key contained /^\s*IPServiceType\s*=\s*/ nextgroup=sdIPServiceType
syn match sdNetworkDHCPv4Key contained /^\s*SocketPriority\s*=\s*/ nextgroup=sdSocketPriority
syn match sdNetworkDHCPv4Key contained /^\s*MaxAttempts\s*=\s*/ nextgroup=sdUInt,sdInfinity,sdZeroErr
syn match sdNetworkDHCPv4Key contained /^\s*\%(ListenPort\|ServerPort\)\s*=\s*/ nextgroup=sdUInt16
syn match sdNetworkDHCPv4Key contained /^\s*\%(DenyList\|AllowList\)\s*=\s*/ nextgroup=sdDHCPv4PrefixList
" --- Leases ---
syn match sdNetworkDHCPv4Key contained /^\s*Label\s*=\s*/ nextgroup=sdAddressLabel
syn match sdNetworkDHCPv4Key contained /^\s*\%(UseDNS\|UseDNR\|RoutesToDNS\|UseNTP\|RoutesToNTP\|UseSIP\|UseCaptivePortal\|UseMTU\|UseHostname\|UseRoutes\|UseGateway\|UseTimezone\|Use6RD\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPv4Key contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains
syn match sdNetworkDHCPv4Key contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkDHCPv4Key contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkDHCPv4Key contained /^\s*RouteMTUBytes\s*=\s*/ nextgroup=@sdIPv4MTU
syn match sdNetworkDHCPv4Key contained /^\s*\%(InitialCongestionWindow\|InitialAdvertisedReceiveWindow\)\s*=\s*/ nextgroup=sdTCPWindow
syn match sdNetworkDHCPv4Key contained /^\s*FallbackLeaseLifetimeSec\s*=\s*/ nextgroup=sdForever
syn match sdNetworkDHCPv4Key contained /^\s*UnassignedSubnetPolicy\s*=\s*/ nextgroup=sdSubnetPolicy
syn match sdNetworkDHCPv4Key contained /^\s*NetLabel\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkDHCPv4Key contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNetNFTSetList
" --- Legacy (deprecated, accepted for compat) ---
syn match sdNetworkDHCPv4Key contained /^\s*BlackList\s*=\s*/ nextgroup=sdDHCPv4PrefixList
syn match sdNetworkDHCPv4Key contained /^\s*CriticalConnection\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPv4Key contained /^\s*UseDomainName\s*=\s*/ nextgroup=sdBool,sdUseDomains

" Source: src/basic/web-util.c — http_url_is_valid()
syn match   sdURL                contained /https\=:\/\/[!-~]\+\S\@!/
" the words can be quoted, and escape sequences are allowed
syn match   sdQuotedWord         contained /\%([^[:space:]"'\\]\|\\\S\|"\%([^"\\]\|\\.\)*"\|'\%([^'\\]\|\\.\)*'\)\+/ contains=sdEscape,sdEscapeErr
syn region  sdQuotedWordList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdQuotedWord,@sdList
" Source: src/network/networkd-dhcp-common.c — config_parse_dhcp_request_options()
syn match   sdDHCPOptionCode     contained /+\=0*\%(25[0-4]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\)\S\@!/
syn region  sdDHCPOptionCodeList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDHCPOptionCode,@sdList
" Source: src/network/networkd-dhcp4.c — config_parse_dhcp_ip_service_type()
syn keyword sdIPServiceType      contained none CS4 CS6
syn match   sdSocketPriority     contained /+\=0*\%(1[0-5]\|\d\)\S\@!/
syn keyword sdForever            contained forever infinity
" Source: src/network/networkd-dhcp-prefix-delegation.c — config_parse_dhcp_pd_prefix_route_type()
syn keyword sdSubnetPolicy       contained none blackhole unreachable prohibit throw
" Source: src/shared/in-addr-prefix-util.c — config_parse_in_addr_prefixes()
syn keyword sdPrefixName         contained any localhost link-local multicast
syn region  sdDHCPv4PrefixList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdPrefixName,sdIPv4Address,sdIPv4Prefix,@sdList
syn region  sdIPv6PrefixList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdPrefixName,sdIPv6Address,sdIPv6Prefix,@sdList

syn region sdNetworkDHCPv6Block matchgroup=sdHeader start=/^\s*\[DHCPv6\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPv6Key,@sdLine
" --- Requests ---
syn match sdNetworkDHCPv6Key contained /^\s*\%(SendHostname\|SendHostnameUpdates\|SendRelease\|RapidCommit\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPv6Key contained /^\s*Hostname\s*=\s*/ nextgroup=sdHostname
syn match sdNetworkDHCPv6Key contained /^\s*MUDURL\s*=\s*/ nextgroup=sdURL
syn match sdNetworkDHCPv6Key contained /^\s*IAID\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkDHCPv6Key contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkDHCPv6Key contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkDHCPv6Key contained /^\s*RequestOptions\s*=\s*/ nextgroup=sdDHCPOptionCodeList
syn match sdNetworkDHCPv6Key contained /^\s*\%(UserClass\|VendorClass\)\s*=\s*/ nextgroup=sdQuotedWordList
syn match sdNetworkDHCPv6Key contained /^\s*SendOption\s*=\s*/ nextgroup=sdDHCPv6Option
syn match sdNetworkDHCPv6Key contained /^\s*SendVendorOption\s*=\s*/ nextgroup=sdDHCPv6VendorOption
syn match sdNetworkDHCPv6Key contained /^\s*PrefixDelegationHint\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix
syn match sdNetworkDHCPv6Key contained /^\s*WithoutRA\s*=\s*/ nextgroup=sdWithoutRA
" --- Leases ---
syn match sdNetworkDHCPv6Key contained /^\s*\%(UseAddress\|UseCaptivePortal\|UseDelegatedPrefix\|UseDNS\|UseDNR\|UseNTP\|UseHostname\|UseSIP\|UseTimezone\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPv6Key contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains
syn match sdNetworkDHCPv6Key contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkDHCPv6Key contained /^\s*UnassignedSubnetPolicy\s*=\s*/ nextgroup=sdSubnetPolicy
syn match sdNetworkDHCPv6Key contained /^\s*NetLabel\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkDHCPv6Key contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNetNFTSetList
" --- Legacy (deprecated, accepted for compat) ---
syn match sdNetworkDHCPv6Key contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdRAMetric
syn match sdNetworkDHCPv6Key contained /^\s*ForceDHCPv6PDOtherInformation\s*=\s*/ nextgroup=sdString

" Source: src/network/networkd-dhcp6.c — dhcp6_client_start_mode_table[]
syn keyword sdWithoutRA          contained no solicit information-request
" Source: src/network/networkd-dhcp-common.c — config_parse_dhcp6_send_option()
let s:uint16 = '+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)'
exe 'syn match sdDHCPv6Option   contained /' .. s:uint16 .. ':/ nextgroup=sdDHCPOptionType'
exe 'syn match sdDHCPv6VendorOption contained /' .. s:uint .. ':/ nextgroup=sdDHCPv6Option'

" [DHCPv6PrefixDelegation] is the previous name of this section
syn region sdNetworkDHCPPDUplinkBlock matchgroup=sdHeader start=/^\s*\[DHCPPrefixDelegation\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPPDUplinkKey,sdNetworkDHCPPDKey,@sdLine
syn match sdNetworkDHCPPDUplinkKey contained /^\s*UplinkInterface\s*=\s*/ nextgroup=sdIfnameAlt,sdIfindex,sdUplinkSelf
syn match sdNetworkDHCPPDUplinkKey contained /^\s*NetLabel\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkDHCPPDUplinkKey contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNetNFTSetList
syn region sdNetworkDHCPPDBlock matchgroup=sdHeader start=/^\s*\[DHCPv6PrefixDelegation\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPPDKey,@sdLine
syn match sdNetworkDHCPPDKey contained /^\s*SubnetId\s*=\s*/ nextgroup=sdSubnetId
syn match sdNetworkDHCPPDKey contained /^\s*\%(Announce\|Assign\|ManageTemporaryAddress\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPPDKey contained /^\s*Token\s*=\s*/ nextgroup=sdIPv6Token
syn match sdNetworkDHCPPDKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt
syn match   sdIfindex            contained /+\=0*[1-9]\d*\S\@!/
syn match   sdUplinkSelf         contained /:\%(auto\|self\)\S\@!/
syn match   sdUplinkNone         contained /:\%(auto\|none\)\S\@!/
syn match   sdSubnetId           contained /\%(auto\|+\=\%(0[xX]\)\=\x\{1,16}\)\S\@!/
" static:ADDRESS | eui64 | prefixstable[:ADDRESS][,SECRET]
" Source: src/network/networkd-address-generation.c — config_parse_address_generation_type()
syn match   sdIPv6Token          contained /eui64\S\@!/
syn match   sdIPv6Token          contained /\%(static:\)\=\x*:[0-9A-Fa-f:.]*:[0-9A-Fa-f:.]*\S\@!/ contains=sdIPv6TokenType
syn match   sdIPv6Token          contained /prefixstable\%(:[0-9A-Fa-f:.]\+\)\=\%(,\%(\x\{32}\|\x\{8}-\x\{4}-\x\{4}-\x\{4}-\x\{12}\)\)\=\S\@!/ contains=sdIPv6TokenType
syn match   sdIPv6TokenType      contained /prefixstable\|static:/

syn region sdNetworkRABlock matchgroup=sdHeader start=/^\s*\[IPv6AcceptRA\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkRAKey,@sdLine
syn match sdNetworkRAKey contained /^\s*Token\s*=\s*/ nextgroup=sdIPv6Token
syn match sdNetworkRAKey contained /^\s*\%(UseDNS\|UseDNR\|UseRedirect\|UseGateway\|UseRoutePrefix\|UseCaptivePortal\|UsePREF64\|UseAutonomousPrefix\|UseOnLinkPrefix\|UseMTU\|UseHopLimit\|UseReachableTime\|UseRetransmissionTime\|QuickAck\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkRAKey contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains
syn match sdNetworkRAKey contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkRAKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdRAMetric
syn match sdNetworkRAKey contained /^\s*DHCPv6Client\s*=\s*/ nextgroup=sdBool,sdRADHCPv6
syn match sdNetworkRAKey contained /^\s*\%(RouterAllowList\|RouterDenyList\|PrefixAllowList\|PrefixDenyList\|RouteAllowList\|RouteDenyList\)\s*=\s*/ nextgroup=sdIPv6PrefixList
syn match sdNetworkRAKey contained /^\s*NetLabel\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkRAKey contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNetNFTSetList
" Legacy (deprecated, accepted for compat)
syn match sdNetworkRAKey contained /^\s*\%(BlackList\|DenyList\)\s*=\s*/ nextgroup=sdIPv6PrefixList
syn match sdNetworkRAKey contained /^\s*UseICMP6RateLimit\s*=\s*/ nextgroup=sdString
" METRIC | HIGH:MEDIUM:LOW
" Source: src/network/networkd-ndisc.c — config_parse_ndisc_route_metric()
exe 'syn match sdRAMetric       contained /' .. s:uint .. '\%(:' .. s:uint .. ':' .. s:uint .. '\)\=\S\@!/'
" Source: src/network/networkd-ndisc.c — ndisc_start_dhcp6_client_table[]
syn keyword sdRADHCPv6           contained always

" === 5. DHCP server and router advertisements ===

syn region sdNetworkDHCPServerBlock matchgroup=sdHeader start=/^\s*\[DHCPServer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPServerKey,@sdLine
syn match sdNetworkDHCPServerKey contained /^\s*ServerAddress\s*=\s*/ nextgroup=sdIPv4Address,sdIPv4Prefix
syn match sdNetworkDHCPServerKey contained /^\s*\%(PoolOffset\|PoolSize\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkDHCPServerKey contained /^\s*\%(DefaultLeaseTimeSec\|MaxLeaseTimeSec\|IPv6OnlyPreferredSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkDHCPServerKey contained /^\s*UplinkInterface\s*=\s*/ nextgroup=sdIfnameAlt,sdIfindex,sdUplinkNone
syn match sdNetworkDHCPServerKey contained /^\s*\%(EmitDNS\|EmitNTP\|EmitSIP\|EmitPOP3\|EmitSMTP\|EmitLPR\|EmitRouter\|EmitTimezone\|EmitDomain\|RapidCommit\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkDHCPServerKey contained /^\s*\%(DNS\|NTP\|SIP\|POP3\|SMTP\|LPR\)\s*=\s*/ nextgroup=sdDHCPServerList
syn match sdNetworkDHCPServerKey contained /^\s*\%(Router\|BootServerAddress\|RelayTarget\)\s*=\s*/ nextgroup=sdIPv4Address,sdNullAddressErr
syn match sdNetworkDHCPServerKey contained /^\s*\%(Domain\|BootServerName\|LocalLeaseDomain\)\s*=\s*/ nextgroup=sdDomain
syn match sdNetworkDHCPServerKey contained /^\s*Timezone\s*=\s*/ nextgroup=sdTimezone
syn match sdNetworkDHCPServerKey contained /^\s*BootFilename\s*=\s*/ nextgroup=sdSafeAscii
syn match sdNetworkDHCPServerKey contained /^\s*\%(SendOption\|SendVendorOption\)\s*=\s*/ nextgroup=sdDHCPOption
syn match sdNetworkDHCPServerKey contained /^\s*\%(RelayAgentCircuitId\|RelayAgentRemoteId\)\s*=\s*/ nextgroup=sdDHCPOptionType
syn match sdNetworkDHCPServerKey contained /^\s*PersistLeases\s*=\s*/ nextgroup=sdBool,sdDHCPPersist
" Legacy (deprecated, accepted for compat)
syn match sdNetworkDHCPServerKey contained /^\s*BindToInterface\s*=\s*/ nextgroup=sdString
syn keyword sdServerAddress      contained _server_address
syn region  sdDHCPServerList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdServerAddress,sdIPv4Address,sdNullAddressErr,@sdList
syn match   sdTimezone           contained /\a[A-Za-z0-9_+-]*\%(\/[A-Za-z0-9_+-]\+\)*\S\@!/

syn region sdNetworkStaticLeaseBlock matchgroup=sdHeader start=/^\s*\[DHCPServerStaticLease\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkStaticLeaseKey,@sdLine
syn match sdNetworkStaticLeaseKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr
syn match sdNetworkStaticLeaseKey contained /^\s*ClientIdentifier\s*=\s*/ nextgroup=sdDHCPClientId
syn match sdNetworkStaticLeaseKey contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkStaticLeaseKey contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkStaticLeaseKey contained /^\s*IAID\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkStaticLeaseKey contained /^\s*Address\s*=\s*/ nextgroup=sdIPv4Address,sdNullAddressErr
syn match sdNetworkStaticLeaseKey contained /^\s*Hostname\s*=\s*/ nextgroup=sdHostname

syn region sdNetworkDHCPRelayBlock matchgroup=sdHeader start=/^\s*\[DHCPRelay\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkDHCPRelayKey,@sdLine
syn match sdNetworkDHCPRelayKey contained /^\s*\%(AgentAddress\|GatewayAddress\)\s*=\s*/ nextgroup=sdIPv4Address
syn match sdNetworkDHCPRelayKey contained /^\s*InterfacePriority\s*=\s*/ nextgroup=sdInt
syn match sdNetworkDHCPRelayKey contained /^\s*\%(CircuitId\|VirtualSubnetSelection\)\s*=\s*/ nextgroup=sdDHCPOptionType
syn match sdNetworkDHCPRelayKey contained /^\s*ExtraOption\s*=\s*/ nextgroup=sdDHCPOption

syn region sdNetworkSendRABlock matchgroup=sdHeader start=/^\s*\[IPv6SendRA\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkSendRAKey,@sdLine
syn match sdNetworkSendRAKey contained /^\s*\%(Managed\|OtherInformation\|EmitDNS\|EmitDomains\|HomeAgent\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkSendRAKey contained /^\s*\%(RouterLifetimeSec\|ReachableTimeSec\|RetransmitSec\|DNSLifetimeSec\|HomeAgentLifetimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkSendRAKey contained /^\s*RouterPreference\s*=\s*/ nextgroup=sdRouterPreference,sdPreferenceName
syn match sdNetworkSendRAKey contained /^\s*HopLimit\s*=\s*/ nextgroup=sdByteVal
syn match sdNetworkSendRAKey contained /^\s*UplinkInterface\s*=\s*/ nextgroup=sdIfnameAlt,sdIfindex,sdUplinkNone
syn match sdNetworkSendRAKey contained /^\s*DNS\s*=\s*/ nextgroup=sdRouterDNSList
syn match sdNetworkSendRAKey contained /^\s*Domains\s*=\s*/ nextgroup=sdDomainList
syn match sdNetworkSendRAKey contained /^\s*HomeAgentPreference\s*=\s*/ nextgroup=sdUInt16
" Source: src/network/networkd-radv.c — config_parse_router_preference()
syn keyword sdPreferenceName     contained normal default
syn keyword sdRouterDNS          contained _link_local
syn region  sdRouterDNSList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdRouterDNS,sdIPv6Address,sdNullAddressErr,@sdList

syn region sdNetworkPrefixBlock matchgroup=sdHeader start=/^\s*\[IPv6Prefix\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkPrefixKey,@sdLine
syn match sdNetworkPrefixKey contained /^\s*\%(AddressAutoconfiguration\|OnLink\|Assign\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkPrefixKey contained /^\s*Prefix\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix
syn match sdNetworkPrefixKey contained /^\s*\%(PreferredLifetimeSec\|ValidLifetimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkPrefixKey contained /^\s*Token\s*=\s*/ nextgroup=sdIPv6Token
syn match sdNetworkPrefixKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt

syn region sdNetworkRoutePrefixBlock matchgroup=sdHeader start=/^\s*\[IPv6RoutePrefix\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkRoutePrefixKey,@sdLine
syn match sdNetworkRoutePrefixKey contained /^\s*Route\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix
syn match sdNetworkRoutePrefixKey contained /^\s*LifetimeSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkRoutePrefixKey contained /^\s*Preference\s*=\s*/ nextgroup=sdRouterPreference,sdPreferenceName

syn region sdNetworkPREF64Block matchgroup=sdHeader start=/^\s*\[IPv6PREF64Prefix\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkPREF64Key,@sdLine
syn match sdNetworkPREF64Key contained /^\s*Prefix\s*=\s*/ nextgroup=sdPREF64Prefix
syn match sdNetworkPREF64Key contained /^\s*LifetimeSec\s*=\s*/ nextgroup=sdDuration
" Source: src/network/networkd-radv.c — config_parse_pref64_prefix()
syn match   sdPREF64Prefix       contained /[0-9A-Fa-f:.]*:[0-9A-Fa-f:.]*\/\%(96\|64\|56\|48\|40\|32\)\S\@!/

syn region sdNetworkLLDPBlock matchgroup=sdHeader start=/^\s*\[LLDP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkLLDPKey,@sdLine
syn match sdNetworkLLDPKey contained /^\s*MUDURL\s*=\s*/ nextgroup=sdURL

" === 6. Bridges ===

syn region sdNetworkBridgeBlock matchgroup=sdHeader start=/^\s*\[Bridge\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkBridgeKey,@sdLine
syn match sdNetworkBridgeKey contained /^\s*\%(UnicastFlood\|MulticastFlood\|MulticastToUnicast\|NeighborSuppression\|Learning\|HairPin\|Isolated\|UseBPDU\|FastLeave\|AllowPortToBeRoot\|ProxyARP\|ProxyARPWiFi\|Locked\|MACAuthenticationBypass\|VLANTunnel\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkBridgeKey contained /^\s*MulticastRouter\s*=\s*/ nextgroup=sdBoolNo,sdMulticastRouter
syn match sdNetworkBridgeKey contained /^\s*Cost\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkBridgeKey contained /^\s*Priority\s*=\s*/ nextgroup=sdPortPriority
" Source: src/network/netdev/bridge.c — multicast_router_table[]
syn keyword sdMulticastRouter    contained query permanent temporary
syn match   sdPortPriority       contained /+\=0*\%(6[0-3]\|[1-5]\=\d\)\S\@!/

syn region sdNetworkFDBBlock matchgroup=sdHeader start=/^\s*\[BridgeFDB\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkFDBKey,@sdLine
syn match sdNetworkFDBKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr
syn match sdNetworkFDBKey contained /^\s*Destination\s*=\s*/ nextgroup=@sdIPAddress
syn match sdNetworkFDBKey contained /^\s*VLANId\s*=\s*/ nextgroup=sdVLANId
syn match sdNetworkFDBKey contained /^\s*VNI\s*=\s*/ nextgroup=sdVNI
syn match sdNetworkFDBKey contained /^\s*AssociatedWith\s*=\s*/ nextgroup=sdFDBFlags
syn match sdNetworkFDBKey contained /^\s*OutgoingInterface\s*=\s*/ nextgroup=sdIfnameAlt,sdIfindex
" 24 bits
syn match   sdVNI                contained /+\=0*\d\{1,8}\S\@!/
" Source: src/network/networkd-bridge-fdb.c — ntf_flags_table[]
syn keyword sdFDBFlags           contained use self master router

syn region sdNetworkMDBBlock matchgroup=sdHeader start=/^\s*\[BridgeMDB\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkMDBKey,@sdLine
syn match sdNetworkMDBKey contained /^\s*MulticastGroupAddress\s*=\s*/ nextgroup=@sdIPAddress,sdEtherAddr
syn match sdNetworkMDBKey contained /^\s*VLANId\s*=\s*/ nextgroup=sdVLANId

syn region sdNetworkBridgeVLANBlock matchgroup=sdHeader start=/^\s*\[BridgeVLAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkBridgeVLANKey,@sdLine
syn match sdNetworkBridgeVLANKey contained /^\s*PVID\s*=\s*/ nextgroup=sdVLANId,sdBoolNo
syn match sdNetworkBridgeVLANKey contained /^\s*\%(VLAN\|EgressUntagged\)\s*=\s*/ nextgroup=sdVLANRange

" === 7. Specific kinds of interfaces ===

syn region sdNetworkCANBlock matchgroup=sdHeader start=/^\s*\[CAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkCANKey,@sdLine
syn match sdNetworkCANKey contained /^\s*\%(BitRate\|DataBitRate\)\s*=\s*/ nextgroup=sdDatasize,sdZeroErr
syn match sdNetworkCANKey contained /^\s*\%(SamplePoint\|DataSamplePoint\)\s*=\s*/ nextgroup=sdPermille
syn match sdNetworkCANKey contained /^\s*\%(TimeQuantaNSec\|DataTimeQuantaNSec\)\s*=\s*/ nextgroup=sdDurationNSec
syn match sdNetworkCANKey contained /^\s*\%(PropagationSegment\|PhaseBufferSegment1\|PhaseBufferSegment2\|SyncJumpWidth\|DataPropagationSegment\|DataPhaseBufferSegment1\|DataPhaseBufferSegment2\|DataSyncJumpWidth\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkCANKey contained /^\s*RestartSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkCANKey contained /^\s*Termination\s*=\s*/ nextgroup=sdBoolWord,sdUInt16
syn match sdNetworkCANKey contained /^\s*\%(Loopback\|ListenOnly\|TripleSampling\|OneShot\|BusErrorReporting\|FDMode\|PresumeACK\|FDNonISO\|ClassicDataLengthCode\)\s*=\s*/ nextgroup=sdBool

" Source: src/basic/percent-util.c — parse_permille()
syn match   sdPermille           contained /\%(100\%(\.0\)\=\|\d\{1,2}\%(\.\d\)\=\)%\S\@!/
syn match   sdPermille           contained /\%(1000\|\d\{1,3}\)‰\S\@!/

syn region sdNetworkIPoIBBlock matchgroup=sdHeader start=/^\s*\[IPoIB\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkIPoIBKey,@sdLine
syn match sdNetworkIPoIBKey contained /^\s*Mode\s*=\s*/ nextgroup=sdIPoIBMode
syn match sdNetworkIPoIBKey contained /^\s*IgnoreUserspaceMulticastGroups\s*=\s*/ nextgroup=sdBool

syn region sdNetworkMobileBlock matchgroup=sdHeader start=/^\s*\[MobileNetwork\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkMobileKey,@sdLine
syn match sdNetworkMobileKey contained /^\s*\%(APN\|OperatorId\|User\|Password\|PIN\)\s*=\s*/ nextgroup=sdAsciiString
syn match sdNetworkMobileKey contained /^\s*AllowedAuthenticationMechanisms\s*=\s*/ nextgroup=sdMobileAuthList
syn match sdNetworkMobileKey contained /^\s*\%(AllowRoaming\|UseGateway\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkMobileKey contained /^\s*IPFamily\s*=\s*/ nextgroup=sdMobileFamily
syn match sdNetworkMobileKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt
" Source: src/network/networkd-wwan.c — config_parse_mm_allowed_auth(), config_parse_mm_ip_family()
syn keyword sdMobileAuth         contained none pap chap mschap mschapv2 eap
syn region  sdMobileAuthList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdMobileAuth,@sdList
syn keyword sdMobileFamily       contained ipv4 ipv6 both any

" === 8. Traffic control ===
" see tc(8)

" --- Common ---
" Source: src/network/tc/qdisc.c — config_parse_qdisc_parent(), config_parse_qdisc_handle()
syn match sdQDiscKey contained /^\s*Handle\s*=\s*/ nextgroup=sdTCHandle
syn match sdQDiscKey contained /^\s*Parent\s*=\s*/ nextgroup=sdTCParent,sdTCRoot,sdTCSpecial
" Source: src/network/tc/tclass.c — config_parse_tclass_parent(), config_parse_tclass_classid()
syn match sdTClassKey contained /^\s*ClassId\s*=\s*/ nextgroup=sdTCParent
syn match sdTClassKey contained /^\s*Parent\s*=\s*/ nextgroup=sdTCParent,sdTCRoot
let s:hex16 = '+\=\%(0[xX]\)\=0*\x\{1,4}'
exe 'syn match sdTCHandle       contained /' .. s:hex16 .. '\S\@!/'
exe 'syn match sdTCParent       contained /' .. s:hex16 .. ':' .. s:hex16 .. '\S\@!/'
syn keyword sdTCRoot             contained root
syn keyword sdTCSpecial          contained clsact ingress

" --- Qdiscs without other directives ---
syn region sdQDiscSimpleBlock matchgroup=sdHeader start=/^\s*\[\%(QDisc\|ClassfulMultiQueueing\|BandMultiQueueing\|DeficitRoundRobinScheduler\|PFIFOFast\|QuickFairQueueing\)\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscKey,@sdLine

syn region sdQDiscNetemBlock matchgroup=sdHeader start=/^\s*\[NetworkEmulator\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscNetemKey,sdQDiscKey,@sdLine
syn match sdQDiscNetemKey contained /^\s*\%(DelaySec\|DelayJitterSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdQDiscNetemKey contained /^\s*PacketLimit\s*=\s*/ nextgroup=sdUInt
syn match sdQDiscNetemKey contained /^\s*\%(LossRate\|DuplicateRate\)\s*=\s*/ nextgroup=sdPermyriad

syn region sdQDiscTBFBlock matchgroup=sdHeader start=/^\s*\[TokenBucketFilter\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscTBFKey,sdQDiscKey,@sdLine
syn match sdQDiscTBFKey contained /^\s*LatencySec\s*=\s*/ nextgroup=sdDuration
syn match sdQDiscTBFKey contained /^\s*\%(LimitBytes\|BurstBytes\|MPUBytes\|MTUBytes\|Rate\|PeakRate\)\s*=\s*/ nextgroup=sdDatasize
" Legacy (deprecated, accepted for compat)
syn match sdQDiscTBFKey contained /^\s*\%(Burst\|LimitSize\)\s*=\s*/ nextgroup=sdDatasize

syn region sdQDiscFQPIEBlock matchgroup=sdHeader start=/^\s*\[FlowQueuePIE\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscFQPIEKey,sdQDiscKey,@sdLine
syn match sdQDiscFQPIEKey contained /^\s*PacketLimit\s*=\s*/ nextgroup=sdUInt,sdZeroErr

syn region sdQDiscPacketBlock matchgroup=sdHeader start=/^\s*\[\%(PIE\|StochasticFairBlue\|PFIFO\|PFIFOHeadDrop\|HeavyHitterFilter\)\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscPacketKey,sdQDiscKey,@sdLine
syn match sdQDiscPacketKey contained /^\s*PacketLimit\s*=\s*/ nextgroup=sdUInt

syn region sdQDiscSFQBlock matchgroup=sdHeader start=/^\s*\[StochasticFairnessQueueing\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscSFQKey,sdQDiscKey,@sdLine
syn match sdQDiscSFQKey contained /^\s*PerturbPeriodSec\s*=\s*/ nextgroup=sdDuration

syn region sdQDiscBFIFOBlock matchgroup=sdHeader start=/^\s*\[BFIFO\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscBFIFOKey,sdQDiscKey,@sdLine
syn match sdQDiscBFIFOKey contained /^\s*LimitBytes\s*=\s*/ nextgroup=sdDatasize

syn region sdQDiscCAKEBlock matchgroup=sdHeader start=/^\s*\[CAKE\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscCAKEKey,sdQDiscKey,@sdLine
syn match sdQDiscCAKEKey contained /^\s*Bandwidth\s*=\s*/ nextgroup=sdDatasize
syn match sdQDiscCAKEKey contained /^\s*\%(AutoRateIngress\|UseRawPacketSize\|NAT\|Wash\|SplitGSO\)\s*=\s*/ nextgroup=sdBool
syn match sdQDiscCAKEKey contained /^\s*OverheadBytes\s*=\s*/ nextgroup=sdCAKEOverhead
syn match sdQDiscCAKEKey contained /^\s*MPUBytes\s*=\s*/ nextgroup=sdCAKEMPU
syn match sdQDiscCAKEKey contained /^\s*CompensationMode\s*=\s*/ nextgroup=sdCAKECompensation
syn match sdQDiscCAKEKey contained /^\s*FlowIsolationMode\s*=\s*/ nextgroup=sdCAKEIsolation
syn match sdQDiscCAKEKey contained /^\s*PriorityQueueingPreset\s*=\s*/ nextgroup=sdCAKEPreset
syn match sdQDiscCAKEKey contained /^\s*FirewallMark\s*=\s*/ nextgroup=sdUInt,sdZeroErr
syn match sdQDiscCAKEKey contained /^\s*RTTSec\s*=\s*/ nextgroup=sdDuration
syn match sdQDiscCAKEKey contained /^\s*AckFilter\s*=\s*/ nextgroup=sdBool,sdCAKEAckFilter
syn match   sdCAKEOverhead       contained /\%(-0*\%(6[0-4]\|[1-5]\=\d\)\|+\=0*\%(25[0-6]\|2[0-4]\d\|1\=\d\{1,2}\)\)\S\@!/
syn match   sdCAKEMPU            contained /+\=0*\%(25[0-6]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\)\S\@!/
" Source: src/network/tc/cake.c — cake_compensation_mode_table[], cake_flow_isolation_mode_table[],
"         cake_priority_queueing_preset_table[], cake_ack_filter_table[]
syn keyword sdCAKECompensation   contained none atm ptm
syn keyword sdCAKEIsolation      contained none src-host dst-host hosts flows dual-src-host dual-dst-host triple
syn keyword sdCAKEPreset         contained besteffort precedence diffserv8 diffserv4 diffserv3
syn keyword sdCAKEAckFilter      contained aggressive

syn region sdQDiscCoDelBlock matchgroup=sdHeader start=/^\s*\[ControlledDelay\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscCoDelKey,sdQDiscKey,@sdLine
syn match sdQDiscCoDelKey contained /^\s*PacketLimit\s*=\s*/ nextgroup=sdUInt
syn match sdQDiscCoDelKey contained /^\s*\%(TargetSec\|IntervalSec\|CEThresholdSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdQDiscCoDelKey contained /^\s*ECN\s*=\s*/ nextgroup=sdBool

syn region sdTClassDRRBlock matchgroup=sdHeader start=/^\s*\[DeficitRoundRobinSchedulerClass\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdTClassDRRKey,sdTClassKey,@sdLine
syn match sdTClassDRRKey contained /^\s*QuantumBytes\s*=\s*/ nextgroup=sdDatasize

syn region sdQDiscETSBlock matchgroup=sdHeader start=/^\s*\[EnhancedTransmissionSelection\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscETSKey,sdQDiscKey,@sdLine
syn match sdQDiscETSKey contained /^\s*\%(Bands\|StrictBands\)\s*=\s*/ nextgroup=sdETSBands
syn match sdQDiscETSKey contained /^\s*QuantumBytes\s*=\s*/ nextgroup=sdDatasizeList
syn match sdQDiscETSKey contained /^\s*PriorityMap\s*=\s*/ nextgroup=sdETSPriorityList
syn match   sdETSBands           contained /+\=0*\%(1[0-6]\|\d\)\S\@!/
syn match   sdETSPriority        contained /+\=0*\%(25[0-5]\|2[0-4]\d\|1\=\d\{1,2}\)\S\@!/
syn region  sdETSPriorityList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdETSPriority,@sdList
syn match   sdDatasizeItem       contained /+\=\d\+\%(\.\d\+\)\=[EPTGMKB]\=\S\@!/
syn region  sdDatasizeList       contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDatasizeItem,@sdList

syn region sdQDiscFQBlock matchgroup=sdHeader start=/^\s*\[FairQueueing\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscFQKey,sdQDiscKey,@sdLine
syn match sdQDiscFQKey contained /^\s*\%(PacketLimit\|FlowLimit\|Buckets\|OrphanMask\)\s*=\s*/ nextgroup=sdUInt
syn match sdQDiscFQKey contained /^\s*\%(QuantumBytes\|InitialQuantumBytes\|MaximumRate\)\s*=\s*/ nextgroup=sdDatasize
syn match sdQDiscFQKey contained /^\s*Pacing\s*=\s*/ nextgroup=sdBool
syn match sdQDiscFQKey contained /^\s*CEThresholdSec\s*=\s*/ nextgroup=sdDuration
" Legacy (deprecated, accepted for compat)
syn match sdQDiscFQKey contained /^\s*\%(Quantum\|InitialQuantum\)\s*=\s*/ nextgroup=sdDatasize

syn region sdQDiscFQCoDelBlock matchgroup=sdHeader start=/^\s*\[FairQueueingControlledDelay\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscFQCoDelKey,sdQDiscKey,@sdLine
syn match sdQDiscFQCoDelKey contained /^\s*\%(PacketLimit\|Flows\)\s*=\s*/ nextgroup=sdUInt
syn match sdQDiscFQCoDelKey contained /^\s*\%(MemoryLimitBytes\|QuantumBytes\)\s*=\s*/ nextgroup=sdDatasize
syn match sdQDiscFQCoDelKey contained /^\s*\%(TargetSec\|IntervalSec\|CEThresholdSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdQDiscFQCoDelKey contained /^\s*ECN\s*=\s*/ nextgroup=sdBool
" Legacy (deprecated, accepted for compat)
syn match sdQDiscFQCoDelKey contained /^\s*\%(MemoryLimit\|Quantum\)\s*=\s*/ nextgroup=sdDatasize

syn region sdQDiscGREDBlock matchgroup=sdHeader start=/^\s*\[GenericRandomEarlyDetection\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscGREDKey,sdQDiscKey,@sdLine
syn match sdQDiscGREDKey contained /^\s*\%(VirtualQueues\|DefaultVirtualQueue\)\s*=\s*/ nextgroup=sdGREDQueues
syn match sdQDiscGREDKey contained /^\s*GenericRIO\s*=\s*/ nextgroup=sdBool
syn match   sdGREDQueues         contained /+\=0*\%(1[0-6]\|\d\)\S\@!/

syn region sdQDiscHTBBlock matchgroup=sdHeader start=/^\s*\[HierarchyTokenBucket\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscHTBKey,sdQDiscKey,@sdLine
syn match sdQDiscHTBKey contained /^\s*DefaultClass\s*=\s*/ nextgroup=sdHTBClass
syn match sdQDiscHTBKey contained /^\s*RateToQuantum\s*=\s*/ nextgroup=sdUInt
syn match   sdHTBClass           contained /+\=\%(0[xX]\)\=0*\x\{1,8}\S\@!/

syn region sdTClassHTBBlock matchgroup=sdHeader start=/^\s*\[HierarchyTokenBucketClass\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdTClassHTBKey,sdTClassKey,@sdLine
syn match sdTClassHTBKey contained /^\s*Priority\s*=\s*/ nextgroup=sdUInt
syn match sdTClassHTBKey contained /^\s*\%(QuantumBytes\|MTUBytes\|OverheadBytes\|BufferBytes\|CeilBufferBytes\|Rate\|CeilRate\)\s*=\s*/ nextgroup=sdDatasize

syn region sdTClassQFQBlock matchgroup=sdHeader start=/^\s*\[QuickFairQueueingClass\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdTClassQFQKey,sdTClassKey,@sdLine
syn match sdTClassQFQKey contained /^\s*Weight\s*=\s*/ nextgroup=sdQFQWeight
syn match sdTClassQFQKey contained /^\s*MaxPacketBytes\s*=\s*/ nextgroup=sdDatasize,sdQFQSizeErr
" at least 512 bytes
syn match   sdQFQSizeErr         contained /+\=0*\%(51[01]\|50\d\|[1-4]\d\d\|\d\{1,2}\)B\=\S\@!/
syn match   sdQFQWeight          contained /+\=0*\%(102[0-3]\|10[01]\d\|[1-9]\d\{,2}\)\S\@!/

syn region sdQDiscTEQLBlock matchgroup=sdHeader start=/^\s*\[TrivialLinkEqualizer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQDiscTEQLKey,sdQDiscKey,@sdLine
syn match sdQDiscTEQLKey contained /^\s*Id\s*=\s*/ nextgroup=sdUInt

" === 9. Legacy sections (deprecated, accepted for compat) ===

syn region sdNetworkLegacyDHCPBlock matchgroup=sdHeader start=/^\s*\[DHCP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkLegacyDHCPKey,@sdLine
syn match sdNetworkLegacyDHCPKey contained /^\s*ClientIdentifier\s*=\s*/ nextgroup=sdDHCPClientId
syn match sdNetworkLegacyDHCPKey contained /^\s*\%(UseDNS\|UseNTP\|UseMTU\|UseHostname\|UseRoutes\|Anonymize\|SendHostname\|RequestBroadcast\|CriticalConnection\|UseTimezone\|RapidCommit\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkLegacyDHCPKey contained /^\s*\%(UseDomains\|UseDomainName\)\s*=\s*/ nextgroup=sdBool,sdUseDomains
syn match sdNetworkLegacyDHCPKey contained /^\s*Hostname\s*=\s*/ nextgroup=sdHostname
syn match sdNetworkLegacyDHCPKey contained /^\s*VendorClassIdentifier\s*=\s*/ nextgroup=sdSafeString
syn match sdNetworkLegacyDHCPKey contained /^\s*UserClass\s*=\s*/ nextgroup=sdQuotedWordList
syn match sdNetworkLegacyDHCPKey contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkLegacyDHCPKey contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkLegacyDHCPKey contained /^\s*\%(RouteMetric\|IAID\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetworkLegacyDHCPKey contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
syn match sdNetworkLegacyDHCPKey contained /^\s*ListenPort\s*=\s*/ nextgroup=sdUInt16
syn match sdNetworkLegacyDHCPKey contained /^\s*ForceDHCPv6PDOtherInformation\s*=\s*/ nextgroup=sdString

syn region sdNetworkLegacyPDBlock matchgroup=sdHeader start=/^\s*\[IPv6PrefixDelegation\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkLegacyPDKey,@sdLine
syn match sdNetworkLegacyPDKey contained /^\s*\%(Managed\|OtherInformation\|EmitDNS\|EmitDomains\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkLegacyPDKey contained /^\s*\%(RouterLifetimeSec\|DNSLifetimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkLegacyPDKey contained /^\s*RouterPreference\s*=\s*/ nextgroup=sdRouterPreference,sdPreferenceName
syn match sdNetworkLegacyPDKey contained /^\s*DNS\s*=\s*/ nextgroup=sdRouterDNSList
syn match sdNetworkLegacyPDKey contained /^\s*Domains\s*=\s*/ nextgroup=sdDomainList

syn region sdNetworkLegacyTCBlock matchgroup=sdHeader start=/^\s*\[TrafficControlQueueingDiscipline\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkLegacyTCKey,@sdLine
syn match sdNetworkLegacyTCKey contained /^\s*Parent\s*=\s*/ nextgroup=sdTCParent,sdTCRoot,sdTCSpecial
syn match sdNetworkLegacyTCKey contained /^\s*\%(NetworkEmulatorDelaySec\|NetworkEmulatorDelayJitterSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkLegacyTCKey contained /^\s*\%(NetworkEmulatorLossRate\|NetworkEmulatorDuplicateRate\)\s*=\s*/ nextgroup=sdPermyriad
syn match sdNetworkLegacyTCKey contained /^\s*NetworkEmulatorPacketLimit\s*=\s*/ nextgroup=sdUInt

" === 10. Highlight definitions ===

" --- Key links ---
hi def link sdNetworkMatchKey        sdKey
hi def link sdNetworkLinkKey         sdKey
hi def link sdNetworkKey             sdKey
hi def link sdNetworkAddressKey      sdKey
hi def link sdNetworkNeighborKey     sdKey
hi def link sdNetworkAddressLabelKey sdKey
hi def link sdNetworkRuleKey         sdKey
hi def link sdNetworkNextHopKey      sdKey
hi def link sdNetworkRouteKey        sdKey
hi def link sdNetworkDHCPv4Key       sdKey
hi def link sdNetworkDHCPv6Key       sdKey
hi def link sdNetworkDHCPPDUplinkKey sdKey
hi def link sdNetworkDHCPPDKey       sdKey
hi def link sdNetworkRAKey           sdKey
hi def link sdNetworkDHCPServerKey   sdKey
hi def link sdNetworkStaticLeaseKey  sdKey
hi def link sdNetworkDHCPRelayKey    sdKey
hi def link sdNetworkSendRAKey       sdKey
hi def link sdNetworkPrefixKey       sdKey
hi def link sdNetworkRoutePrefixKey  sdKey
hi def link sdNetworkPREF64Key       sdKey
hi def link sdNetworkLLDPKey         sdKey
hi def link sdNetworkBridgeKey       sdKey
hi def link sdNetworkFDBKey          sdKey
hi def link sdNetworkMDBKey          sdKey
hi def link sdNetworkBridgeVLANKey   sdKey
hi def link sdNetworkCANKey          sdKey
hi def link sdNetworkIPoIBKey        sdKey
hi def link sdNetworkMobileKey       sdKey
hi def link sdQDiscKey               sdKey
hi def link sdTClassKey              sdKey
hi def link sdQDiscNetemKey          sdKey
hi def link sdQDiscTBFKey            sdKey
hi def link sdQDiscFQPIEKey          sdKey
hi def link sdQDiscPacketKey         sdKey
hi def link sdQDiscSFQKey            sdKey
hi def link sdQDiscBFIFOKey          sdKey
hi def link sdQDiscCAKEKey           sdKey
hi def link sdQDiscCoDelKey          sdKey
hi def link sdTClassDRRKey           sdKey
hi def link sdQDiscETSKey            sdKey
hi def link sdQDiscFQKey             sdKey
hi def link sdQDiscFQCoDelKey        sdKey
hi def link sdQDiscGREDKey           sdKey
hi def link sdQDiscHTBKey            sdKey
hi def link sdTClassHTBKey           sdKey
hi def link sdTClassQFQKey           sdKey
hi def link sdQDiscTEQLKey           sdKey
hi def link sdNetworkLegacyDHCPKey   sdKey
hi def link sdNetworkLegacyPDKey     sdKey
hi def link sdNetworkLegacyTCKey     sdKey

" --- Value links ---
hi def link sdQFQSizeErr     Error
hi def link sdRouteDomainErr Error
hi def link sdOperState          sdValue
hi def link sdRequiredFamily     sdValue
hi def link sdActivationPolicy   sdValue
hi def link sdIPFamily           sdValue
hi def link sdLegacyFamily       sdValue
hi def link sdLegacyForward      sdValue
hi def link sdFamilyBoth         sdValue
hi def link sdDHCPRelayMode      sdValue
hi def link sdIPv6LLMode         sdValue
hi def link sdLinkLocalCompat    sdValue
hi def link sdIPv4LLAddress      sdValue
hi def link sdLLDPMode           sdValue
hi def link sdEmitLLDPMode       sdValue
hi def link sdKeepConfiguration  sdValue
hi def link sdReversePathFilter  sdValue
hi def link sdIGMPVersion        sdValue
hi def link sdIPv6PD             sdValue
hi def link sdLifetime           sdValue
hi def link sdDADFamily          sdValue
hi def link sdNetNFTSet          sdValue
hi def link sdFirewallMark       sdValue
hi def link sdPrefixLength       sdValue
hi def link sdRuleType           sdValue
hi def link sdNextHopGroup       sdValue
hi def link sdBoolNo             sdValue
hi def link sdGatewayFrom        sdValue
hi def link sdRouteScope         sdValue
hi def link sdRouteProtocol      sdValue
hi def link sdRouteType          sdValue
hi def link sdRouterPreference   sdValue
hi def link sdTCPWindow          sdValue
hi def link sdMultiPathRoute     sdValue
hi def link sdMultiPathDevice    sdValue
hi def link sdMultiPathWeight    sdValue
hi def link sdURL                sdValue
hi def link sdDHCPOptionCode     sdValue
hi def link sdIPServiceType      sdValue
hi def link sdSocketPriority     sdValue
hi def link sdForever            sdValue
hi def link sdSubnetPolicy       sdValue
hi def link sdPrefixName         sdValue
hi def link sdWithoutRA          sdValue
hi def link sdDHCPv6Option       sdValue
hi def link sdDHCPv6VendorOption sdValue
hi def link sdIfindex            sdValue
hi def link sdUplinkSelf         sdValue
hi def link sdUplinkNone         sdValue
hi def link sdSubnetId           sdValue
hi def link sdIPv6Token          sdValue
hi def link sdRAMetric           sdValue
hi def link sdRADHCPv6           sdValue
hi def link sdServerAddress      sdValue
hi def link sdTimezone           sdValue
hi def link sdRouterDNS          sdValue
hi def link sdPreferenceName     sdValue
hi def link sdPREF64Prefix       sdValue
hi def link sdMulticastRouter    sdValue
hi def link sdPortPriority       sdValue
hi def link sdVNI                sdValue
hi def link sdFDBFlags           sdValue
hi def link sdPermille           sdValue
hi def link sdMobileAuth         sdValue
hi def link sdMobileFamily       sdValue
hi def link sdTCHandle           sdValue
hi def link sdTCParent           sdValue
hi def link sdTCRoot             sdValue
hi def link sdTCSpecial          sdValue
hi def link sdCAKEOverhead       sdValue
hi def link sdCAKEMPU            sdValue
hi def link sdCAKECompensation   sdValue
hi def link sdCAKEIsolation      sdValue
hi def link sdCAKEPreset         sdValue
hi def link sdCAKEAckFilter      sdValue
hi def link sdETSBands           sdValue
hi def link sdETSPriority        sdValue
hi def link sdDatasizeItem       sdValue
hi def link sdGREDQueues         sdValue
hi def link sdHTBClass           sdValue
hi def link sdQFQWeight          sdValue

" --- Symbol links ---
hi def link sdIPv6TokenType sdSymbol

let b:current_syntax = "systemdnetwork"

let &cpo = s:cpo_save
unlet s:cpo_save
