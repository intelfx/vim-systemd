" Filename:     systemdnetdev.vim
" Purpose:      Vim syntax file
" Language:     systemd .netdev files, see systemd.netdev(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar, common value types, and conditions are defined here
runtime syntax/shared/systemdnetworkcommon.vim

" The sections and directives are listed in the same order as in the manual page.
" Source: src/network/netdev/netdev-gperf.gperf

" === 1. [Match] and [NetDev] ===

syn region sdNetdevMatchBlock matchgroup=sdHeader start=/^\s*\[Match\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetConditionKey,@sdLine

syn region sdNetdevBlock matchgroup=sdHeader start=/^\s*\[NetDev\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevKey,@sdLine
syn match sdNetdevKey contained /^\s*Description\s*=\s*/ nextgroup=sdString
syn match sdNetdevKey contained /^\s*Name\s*=\s*/ nextgroup=sdIfname
syn match sdNetdevKey contained /^\s*Kind\s*=\s*/ nextgroup=sdNetdevKind
syn match sdNetdevKey contained /^\s*MTUBytes\s*=\s*/ nextgroup=@sdMTU
syn match sdNetdevKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr,sdNone
" Source: src/network/netdev/netdev.c — netdev_kind_table[]
syn keyword sdNetdevKind        contained bareudp batadv bond bridge dummy erspan fou geneve gre gretap hsr ifb ip6gre ip6gretap ip6tnl ipip ipoib ipvlan ipvtap l2tp macsec macvlan macvtap nlmon sit tap tun vcan veth vlan vrf vti6 vti vxcan vxlan wireguard wlan xfrm
syn keyword sdNone              contained none

" === 2. Bridges, bonds, and VLANs ===

syn region sdNetdevBridgeBlock matchgroup=sdHeader start=/^\s*\[Bridge\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevBridgeKey,@sdLine
syn match sdNetdevBridgeKey contained /^\s*\%(HelloTimeSec\|MaxAgeSec\|ForwardDelaySec\|AgeingTimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetdevBridgeKey contained /^\s*\%(Priority\|GroupForwardMask\)\s*=\s*/ nextgroup=sdUInt16
syn match sdNetdevBridgeKey contained /^\s*DefaultPVID\s*=\s*/ nextgroup=sdVLANId,sdNone
syn match sdNetdevBridgeKey contained /^\s*\%(MulticastQuerier\|MulticastSnooping\|VLANFiltering\|STP\|LinkLocalLearning\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevBridgeKey contained /^\s*VLANProtocol\s*=\s*/ nextgroup=sdVLANProtocol
syn match sdNetdevBridgeKey contained /^\s*MulticastIGMPVersion\s*=\s*/ nextgroup=sdIGMPVersion
syn match sdNetdevBridgeKey contained /^\s*FDBMaxLearned\s*=\s*/ nextgroup=sdUInt
" Source: src/shared/vlan-util.c — config_parse_vlanprotocol()
syn match   sdVLANProtocol      contained /802\.1\%([Qq]\|ad\|AD\)\S\@!/
syn match   sdIGMPVersion       contained /+\=0*[23]\S\@!/

syn region sdNetdevVLANBlock matchgroup=sdHeader start=/^\s*\[VLAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevVLANKey,@sdLine
syn match sdNetdevVLANKey contained /^\s*Id\s*=\s*/ nextgroup=sdVLANId
syn match sdNetdevVLANKey contained /^\s*Protocol\s*=\s*/ nextgroup=sdVLANProtocol
syn match sdNetdevVLANKey contained /^\s*\%(GVRP\|MVRP\|LooseBinding\|ReorderHeader\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevVLANKey contained /^\s*\%(EgressQOSMaps\|IngressQOSMaps\)\s*=\s*/ nextgroup=sdQOSMapList
" FROM-TO
syn match   sdQOSMap            contained /+\=\d\+\%(-+\=\d\+\)\=\S\@!/
syn region  sdQOSMapList        contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdQOSMap,@sdList

syn region sdNetdevBondBlock matchgroup=sdHeader start=/^\s*\[Bond\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevBondKey,@sdLine
syn match sdNetdevBondKey contained /^\s*Mode\s*=\s*/ nextgroup=sdBondMode
syn match sdNetdevBondKey contained /^\s*TransmitHashPolicy\s*=\s*/ nextgroup=sdBondHashPolicy
syn match sdNetdevBondKey contained /^\s*LACPTransmitRate\s*=\s*/ nextgroup=sdBondLACPRate
syn match sdNetdevBondKey contained /^\s*\%(MIIMonitorSec\|PeerNotifyDelaySec\|UpDelaySec\|DownDelaySec\|LearnPacketIntervalSec\|ARPIntervalSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdNetdevBondKey contained /^\s*AdSelect\s*=\s*/ nextgroup=sdBondAdSelect
syn match sdNetdevBondKey contained /^\s*AdActorSystemPriority\s*=\s*/ nextgroup=sdUInt16,sdZeroErr
syn match sdNetdevBondKey contained /^\s*AdUserPortKey\s*=\s*/ nextgroup=sdBondPortKey
syn match sdNetdevBondKey contained /^\s*AdActorSystem\s*=\s*/ nextgroup=sdEtherAddr,sdBondActorErr
syn match sdNetdevBondKey contained /^\s*FailOverMACPolicy\s*=\s*/ nextgroup=sdBondFailOverMAC
syn match sdNetdevBondKey contained /^\s*ARPValidate\s*=\s*/ nextgroup=sdBondARPValidate
syn match sdNetdevBondKey contained /^\s*ARPIPTargets\s*=\s*/ nextgroup=sdIPv4AddressList
syn match sdNetdevBondKey contained /^\s*ARPAllTargets\s*=\s*/ nextgroup=sdBondARPTargets
syn match sdNetdevBondKey contained /^\s*PrimaryReselectPolicy\s*=\s*/ nextgroup=sdBondReselect
syn match sdNetdevBondKey contained /^\s*\%(ResendIGMP\|PacketsPerSlave\|GratuitousARP\|MinLinks\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevBondKey contained /^\s*ARPMissedMax\s*=\s*/ nextgroup=sdByteVal
syn match sdNetdevBondKey contained /^\s*\%(AllSlavesActive\|DynamicTransmitLoadBalancing\|LACPActive\)\s*=\s*/ nextgroup=sdBool
" Source: src/shared/bond-util.c — bond_mode_table[], bond_xmit_hash_policy_table[], bond_lacp_rate_table[],
"         bond_ad_select_table[], bond_fail_over_mac_table[], bond_arp_validate_table[],
"         bond_arp_all_targets_table[], bond_primary_reselect_table[]
syn match   sdBondMode          contained /\%(balance-rr\|active-backup\|balance-xor\|broadcast\|802\.3ad\|balance-tlb\|balance-alb\)\S\@!/
syn match   sdBondHashPolicy    contained /\%(layer2\|layer3+4\|layer2+3\|encap2+3\|encap3+4\|vlan+srcmac\)\S\@!/
syn keyword sdBondLACPRate      contained slow fast
syn keyword sdBondAdSelect      contained stable bandwidth count
syn keyword sdBondFailOverMAC   contained none active follow
syn keyword sdBondARPValidate   contained none active backup all
syn keyword sdBondARPTargets    contained any all
syn keyword sdBondReselect      contained always better failure
" Source: src/network/netdev/bond.c — config_parse_ad_user_port_key(), config_parse_ad_actor_system()
syn match   sdBondPortKey       contained /+\=0*\%(102[0-3]\|10[01]\d\|\d\{1,3}\)\S\@!/
"   neither multicast nor null addresses
syn match   sdBondActorErr      contained /\x[13579BbDdFf][:-]\S\+/
syn match   sdBondActorErr      contained /0\{1,2}\%([:-]0\{1,2}\)\{5}\S\@!/
syn region  sdIPv4AddressList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIPv4Address,@sdList

syn region sdNetdevVRFBlock matchgroup=sdHeader start=/^\s*\[VRF\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevVRFKey,@sdLine
syn match sdNetdevVRFKey contained /^\s*Table\s*=\s*/ nextgroup=sdRouteTable,sdRouteTableErr
" Legacy (deprecated, accepted for compat)
syn match sdNetdevVRFKey contained /^\s*TableId\s*=\s*/ nextgroup=sdUInt

syn region sdNetdevHSRBlock matchgroup=sdHeader start=/^\s*\[HSR\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevHSRKey,@sdLine
syn match sdNetdevHSRKey contained /^\s*Ports\s*=\s*/ nextgroup=sdIfnameAltList
syn match sdNetdevHSRKey contained /^\s*Protocol\s*=\s*/ nextgroup=sdHSRProtocol
syn match sdNetdevHSRKey contained /^\s*Supervision\s*=\s*/ nextgroup=sdByteVal
" Source: src/network/netdev/hsr.c — hsr_protocol_table[]
syn keyword sdHSRProtocol       contained hsr prp

syn region sdNetdevBatadvBlock matchgroup=sdHeader start=/^\s*\[BatmanAdvanced\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevBatadvKey,@sdLine
syn match sdNetdevBatadvKey contained /^\s*GatewayMode\s*=\s*/ nextgroup=sdBatadvGateway
syn match sdNetdevBatadvKey contained /^\s*\%(Aggregation\|BridgeLoopAvoidance\|DistributedArpTable\|Fragmentation\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevBatadvKey contained /^\s*HopPenalty\s*=\s*/ nextgroup=sdByteVal
syn match sdNetdevBatadvKey contained /^\s*OriginatorIntervalSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetdevBatadvKey contained /^\s*\%(GatewayBandwidthDown\|GatewayBandwidthUp\)\s*=\s*/ nextgroup=sdDatasize
syn match sdNetdevBatadvKey contained /^\s*RoutingAlgorithm\s*=\s*/ nextgroup=sdBatadvAlgorithm
" Legacy (deprecated, accepted for compat)
syn match sdNetdevBatadvKey contained /^\s*\%(GatewayBandwithDown\|GatewayBandwithUp\)\s*=\s*/ nextgroup=sdDatasize
" Source: src/network/netdev/batadv.c — batadv_gateway_mode_table[], batadv_routing_algorithm_table[]
syn keyword sdBatadvGateway     contained off client server
syn keyword sdBatadvAlgorithm   contained batman-v batman-iv

" === 3. Interfaces on top of other interfaces ===

syn region sdNetdevMACVLANBlock matchgroup=sdHeader start=/^\s*\[MACVLAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACVLANKey,@sdLine
syn match sdNetdevMACVLANKey contained /^\s*Mode\s*=\s*/ nextgroup=sdMACVLANMode
syn match sdNetdevMACVLANKey contained /^\s*SourceMACAddress\s*=\s*/ nextgroup=sdEtherAddrList
syn match sdNetdevMACVLANKey contained /^\s*BroadcastMulticastQueueLength\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevMACVLANKey contained /^\s*BroadcastQueueThreshold\s*=\s*/ nextgroup=sdUInt,sdNo
syn region sdNetdevMACVTAPBlock matchgroup=sdHeader start=/^\s*\[MACVTAP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACVTAPKey,@sdLine
syn match sdNetdevMACVTAPKey contained /^\s*Mode\s*=\s*/ nextgroup=sdMACVLANMode
syn match sdNetdevMACVTAPKey contained /^\s*SourceMACAddress\s*=\s*/ nextgroup=sdEtherAddrList
" Source: src/shared/macvlan-util.c — macvlan_mode_table[]
syn keyword sdMACVLANMode       contained private vepa bridge passthru source
syn keyword sdNo                contained no

syn region sdNetdevIPVLANBlock matchgroup=sdHeader start=/^\s*\[\%(IPVLAN\|IPVTAP\)\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevIPVLANKey,@sdLine
syn match sdNetdevIPVLANKey contained /^\s*Mode\s*=\s*/ nextgroup=sdIPVLANMode
syn match sdNetdevIPVLANKey contained /^\s*Flags\s*=\s*/ nextgroup=sdIPVLANFlags
" Source: src/shared/ipvlan-util.c — ipvlan_mode_table[], ipvlan_flags_table[]
syn keyword sdIPVLANMode        contained L2 L3 L3S
syn keyword sdIPVLANFlags       contained bridge private vepa

syn region sdNetdevMACsecBlock matchgroup=sdHeader start=/^\s*\[MACsec\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACsecKey,@sdLine
syn match sdNetdevMACsecKey contained /^\s*Port\s*=\s*/ nextgroup=sdPort
syn match sdNetdevMACsecKey contained /^\s*Encrypt\s*=\s*/ nextgroup=sdBool

syn region sdNetdevMACsecRXBlock matchgroup=sdHeader start=/^\s*\[MACsecReceiveChannel\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACsecRXKey,@sdLine
syn match sdNetdevMACsecRXKey contained /^\s*Port\s*=\s*/ nextgroup=sdPort
syn match sdNetdevMACsecRXKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr

syn region sdNetdevMACsecTXSABlock matchgroup=sdHeader start=/^\s*\[MACsecTransmitAssociation\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACsecTXSAKey,@sdLine
syn match sdNetdevMACsecTXSAKey contained /^\s*PacketNumber\s*=\s*/ nextgroup=sdUInt,sdZeroErr
syn match sdNetdevMACsecTXSAKey contained /^\s*KeyId\s*=\s*/ nextgroup=sdMACsecKeyId
syn match sdNetdevMACsecTXSAKey contained /^\s*Key\s*=\s*/ nextgroup=sdMACsecKey
syn match sdNetdevMACsecTXSAKey contained /^\s*KeyFile\s*=\s*/ nextgroup=sdFilepath
syn match sdNetdevMACsecTXSAKey contained /^\s*\%(Activate\|UseForEncoding\)\s*=\s*/ nextgroup=sdBool

syn region sdNetdevMACsecRXSABlock matchgroup=sdHeader start=/^\s*\[MACsecReceiveAssociation\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevMACsecRXSAKey,@sdLine
syn match sdNetdevMACsecRXSAKey contained /^\s*Port\s*=\s*/ nextgroup=sdPort
syn match sdNetdevMACsecRXSAKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr
syn match sdNetdevMACsecRXSAKey contained /^\s*PacketNumber\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevMACsecRXSAKey contained /^\s*KeyId\s*=\s*/ nextgroup=sdMACsecKeyId
syn match sdNetdevMACsecRXSAKey contained /^\s*Key\s*=\s*/ nextgroup=sdMACsecKey
syn match sdNetdevMACsecRXSAKey contained /^\s*KeyFile\s*=\s*/ nextgroup=sdFilepath
syn match sdNetdevMACsecRXSAKey contained /^\s*Activate\s*=\s*/ nextgroup=sdBool

" up to 16 bytes, and exactly 16 bytes
" Source: src/network/netdev/macsec.c — config_parse_macsec_key_id(), config_parse_macsec_key()
syn match   sdMACsecKeyId       contained /\%(\x\{2}\)\{1,16}\S\@!/
syn match   sdMACsecKey         contained /\x\{32}\S\@!/

syn region sdNetdevIPoIBBlock matchgroup=sdHeader start=/^\s*\[IPoIB\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevIPoIBKey,@sdLine
syn match sdNetdevIPoIBKey contained /^\s*PartitionKey\s*=\s*/ nextgroup=sdIPoIBKey
syn match sdNetdevIPoIBKey contained /^\s*Mode\s*=\s*/ nextgroup=sdIPoIBMode
syn match sdNetdevIPoIBKey contained /^\s*IgnoreUserspaceMulticastGroups\s*=\s*/ nextgroup=sdBool
" 16 bits, neither 0 nor 0x8000
" Source: src/network/netdev/ipoib.c — config_parse_ipoib_pkey()
syn match   sdIPoIBKey          contained /\%(0[xX]0*\%(\%(8\=0\+\)\S\@!\)\@!\x\{1,4}\|+\=0*\%(\%(0\|32768\)\S\@!\)\@!\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)\)\S\@!/

syn region sdNetdevXfrmBlock matchgroup=sdHeader start=/^\s*\[Xfrm\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevXfrmKey,@sdLine
syn match sdNetdevXfrmKey contained /^\s*InterfaceId\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevXfrmKey contained /^\s*Independent\s*=\s*/ nextgroup=sdBool

syn region sdNetdevWLANBlock matchgroup=sdHeader start=/^\s*\[WLAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevWLANKey,@sdLine
syn match sdNetdevWLANKey contained /^\s*PhysicalDevice\s*=\s*/ nextgroup=sdString
syn match sdNetdevWLANKey contained /^\s*Type\s*=\s*/ nextgroup=sdWLANType
syn match sdNetdevWLANKey contained /^\s*WDS\s*=\s*/ nextgroup=sdBool
" Source: src/shared/wifi-util.c — nl80211_iftype_table[]
syn keyword sdWLANType          contained ad-hoc station ap ap-vlan wds monitor mesh-point p2p-client p2p-go p2p-device ocb nan nan-data pd

" === 4. Virtual interfaces ===

syn region sdNetdevTunBlock matchgroup=sdHeader start=/^\s*\[Tun\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevTunKey,@sdLine
syn match sdNetdevTunKey contained /^\s*\%(MultiQueue\|PacketInfo\|VNetHeader\|KeepCarrier\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevTunKey contained /^\s*\%(User\|Group\)\s*=\s*/ nextgroup=sdSafeString
" Legacy (deprecated, accepted for compat)
syn match sdNetdevTunKey contained /^\s*OneQueue\s*=\s*/ nextgroup=sdString
syn region sdNetdevTapBlock matchgroup=sdHeader start=/^\s*\[Tap\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevTapKey,@sdLine
syn match sdNetdevTapKey contained /^\s*\%(MultiQueue\|PacketInfo\|VNetHeader\|KeepCarrier\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevTapKey contained /^\s*\%(User\|Group\)\s*=\s*/ nextgroup=sdSafeString
" Legacy (deprecated, accepted for compat)
syn match sdNetdevTapKey contained /^\s*OneQueue\s*=\s*/ nextgroup=sdString

syn region sdNetdevPeerBlock matchgroup=sdHeader start=/^\s*\[Peer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevPeerKey,@sdLine
syn match sdNetdevPeerKey contained /^\s*Name\s*=\s*/ nextgroup=sdIfname
syn match sdNetdevPeerKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr,sdNone

syn region sdNetdevVXCANBlock matchgroup=sdHeader start=/^\s*\[VXCAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevVXCANKey,@sdLine
syn match sdNetdevVXCANKey contained /^\s*Peer\s*=\s*/ nextgroup=sdIfname

" === 5. Tunnels ===

syn region sdNetdevVXLANBlock matchgroup=sdHeader start=/^\s*\[VXLAN\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevVXLANKey,@sdLine
syn match sdNetdevVXLANKey contained /^\s*VNI\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevVXLANKey contained /^\s*Remote\s*=\s*/ nextgroup=@sdIPAddress,sdMulticastErr
syn match sdNetdevVXLANKey contained /^\s*Group\s*=\s*/ nextgroup=sdMulticastAddress
syn match sdNetdevVXLANKey contained /^\s*Local\s*=\s*/ nextgroup=@sdIPAddress,sdMulticastErr,sdTunnelLocalType
syn match sdNetdevVXLANKey contained /^\s*\%(TOS\|MaximumFDBEntries\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevVXLANKey contained /^\s*TTL\s*=\s*/ nextgroup=sdByteVal,sdInherit
syn match sdNetdevVXLANKey contained /^\s*FDBAgeingSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetdevVXLANKey contained /^\s*\%(MacLearning\|ReduceARPProxy\|L2MissNotification\|L3MissNotification\|RouteShortCircuit\|UDPChecksum\|UDP6ZeroChecksumTx\|UDP6ZeroChecksumRx\|RemoteChecksumTx\|RemoteChecksumRx\|GroupPolicyExtension\|GenericProtocolExtension\|Independent\|External\|VNIFilter\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevVXLANKey contained /^\s*DestinationPort\s*=\s*/ nextgroup=sdPort
syn match sdNetdevVXLANKey contained /^\s*PortRange\s*=\s*/ nextgroup=sdPortRange
syn match sdNetdevVXLANKey contained /^\s*FlowLabel\s*=\s*/ nextgroup=sdFlowLabel
syn match sdNetdevVXLANKey contained /^\s*IPDoNotFragment\s*=\s*/ nextgroup=sdBool,sdInherit
" Legacy (deprecated, accepted for compat)
syn match sdNetdevVXLANKey contained /^\s*Id\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevVXLANKey contained /^\s*\%(ARPProxy\|UDPCheckSum\|UDP6ZeroCheckSumTx\|UDP6ZeroCheckSumRx\)\s*=\s*/ nextgroup=sdBool

syn region sdNetdevGENEVEBlock matchgroup=sdHeader start=/^\s*\[GENEVE\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevGENEVEKey,@sdLine
syn match sdNetdevGENEVEKey contained /^\s*Id\s*=\s*/ nextgroup=sdTunnelVNI
syn match sdNetdevGENEVEKey contained /^\s*Remote\s*=\s*/ nextgroup=@sdIPAddress,sdMulticastErr
syn match sdNetdevGENEVEKey contained /^\s*TOS\s*=\s*/ nextgroup=sdByteVal
syn match sdNetdevGENEVEKey contained /^\s*TTL\s*=\s*/ nextgroup=sdByteVal,sdInherit
syn match sdNetdevGENEVEKey contained /^\s*\%(UDPChecksum\|UDP6ZeroChecksumTx\|UDP6ZeroChecksumRx\|InheritInnerProtocol\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevGENEVEKey contained /^\s*DestinationPort\s*=\s*/ nextgroup=sdPort
syn match sdNetdevGENEVEKey contained /^\s*FlowLabel\s*=\s*/ nextgroup=sdFlowLabel
syn match sdNetdevGENEVEKey contained /^\s*IPDoNotFragment\s*=\s*/ nextgroup=sdBool,sdInherit
" Legacy (deprecated, accepted for compat)
syn match sdNetdevGENEVEKey contained /^\s*\%(UDP6ZeroCheckSumTx\|UDP6ZeroCheckSumRx\)\s*=\s*/ nextgroup=sdBool

syn keyword sdInherit           contained inherit
" Source: src/network/netdev/netdev-util.c — netdev_local_address_type_table[]
syn keyword sdTunnelLocalType   contained ipv4_link_local ipv6_link_local dhcp4 dhcp6 slaac dhcp_pd
" 24 bits
syn match   sdTunnelVNI         contained /+\=0*\%(1677721[0-5]\|167772[01]\d\|16777[01]\d\d\|1677[0-6]\d\{3}\|167[0-6]\d\{4}\|16[0-6]\d\{5}\|1[0-5]\d\{6}\|\d\{1,7}\)\S\@!/
" 20 bits
syn match   sdFlowLabel         contained /+\=0*\%(104857[0-5]\|10485[0-6]\d\|1048[0-4]\d\d\|104[0-7]\d\{3}\|10[0-3]\d\{4}\|\d\{1,6}\)\S\@!/
syn match   sdFlowLabel         contained /0[xX]0*\x\{1,5}\S\@!/
syn match   sdMulticastErr      contained /\%(22[4-9]\|23\d\)\.[0-9.]\+\S\@!/
syn match   sdMulticastErr      contained /[Ff][Ff]\x\{2}:[0-9A-Fa-f:.]*\S\@!/
syn match   sdMulticastAddress  contained /\%(22[4-9]\|23\d\)\%(\.\d\{1,3}\)\{3}\S\@!/
syn match   sdMulticastAddress  contained /[Ff][Ff]\x\{2}:[0-9A-Fa-f:.]*\S\@!/

syn region sdNetdevBareUDPBlock matchgroup=sdHeader start=/^\s*\[BareUDP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevBareUDPKey,@sdLine
syn match sdNetdevBareUDPKey contained /^\s*\%(DestinationPort\|MinSourcePort\)\s*=\s*/ nextgroup=sdPort
syn match sdNetdevBareUDPKey contained /^\s*EtherType\s*=\s*/ nextgroup=sdBareUDPType
" Source: src/network/netdev/bareudp.c — bare_udp_protocol_table[]
syn keyword sdBareUDPType       contained ipv4 ipv6 mpls-uc mpls-mc

syn region sdNetdevL2TPBlock matchgroup=sdHeader start=/^\s*\[L2TP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevL2TPKey,@sdLine
syn match sdNetdevL2TPKey contained /^\s*\%(TunnelId\|PeerTunnelId\)\s*=\s*/ nextgroup=sdUInt,sdZeroErr
syn match sdNetdevL2TPKey contained /^\s*Remote\s*=\s*/ nextgroup=@sdIPAddress,sdNullAddressErr
syn match sdNetdevL2TPKey contained /^\s*Local\s*=\s*/ nextgroup=sdL2TPLocal
syn match sdNetdevL2TPKey contained /^\s*EncapsulationType\s*=\s*/ nextgroup=sdL2TPEncap
syn match sdNetdevL2TPKey contained /^\s*\%(UDPSourcePort\|UDPDestinationPort\)\s*=\s*/ nextgroup=sdPort
syn match sdNetdevL2TPKey contained /^\s*\%(UDPChecksum\|UDP6ChecksumTx\|UDP6ChecksumRx\)\s*=\s*/ nextgroup=sdBool
" Legacy (deprecated, accepted for compat)
syn match sdNetdevL2TPKey contained /^\s*\%(UDPCheckSum\|UDP6CheckSumTx\|UDP6CheckSumRx\)\s*=\s*/ nextgroup=sdBool
" ADDRESS[@IFNAME] | TYPE[@IFNAME]
" Source: src/network/netdev/l2tp-tunnel.c — config_parse_l2tp_tunnel_local_address()
syn match   sdL2TPLocal         contained /\%(auto\|static\|dynamic\|\d\{1,3}\%(\.\d\{1,3}\)\{3}\|\x*:\x*:[0-9A-Fa-f:.]*\)\%(@[!-$&-.0-9;-~]\+\)\=\S\@!/ contains=sdNullAddressErr
" Source: src/network/netdev/l2tp-tunnel.c — l2tp_encap_type_table[], l2tp_l2spec_type_table[]
syn keyword sdL2TPEncap         contained udp ip
syn keyword sdL2TPHeader        contained none default

syn region sdNetdevL2TPSessionBlock matchgroup=sdHeader start=/^\s*\[L2TPSession\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevL2TPSessionKey,@sdLine
syn match sdNetdevL2TPSessionKey contained /^\s*Name\s*=\s*/ nextgroup=sdIfname
syn match sdNetdevL2TPSessionKey contained /^\s*\%(SessionId\|PeerSessionId\)\s*=\s*/ nextgroup=sdUInt,sdZeroErr
syn match sdNetdevL2TPSessionKey contained /^\s*Layer2SpecificHeader\s*=\s*/ nextgroup=sdL2TPHeader

syn region sdNetdevTunnelBlock matchgroup=sdHeader start=/^\s*\[Tunnel\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevTunnelKey,@sdLine
syn match sdNetdevTunnelKey contained /^\s*\%(External\|ISATAP\|IgnoreDontFragment\|CopyDSCP\|Independent\|AssignToLoopback\|AllowLocalRemote\|DiscoverPathMTU\|SerializeTunneledPackets\|FooOverUDP\)\s*=\s*/ nextgroup=sdBool
syn match sdNetdevTunnelKey contained /^\s*Local\s*=\s*/ nextgroup=@sdIPAddress,sdTunnelLocalType,sdAny
syn match sdNetdevTunnelKey contained /^\s*Remote\s*=\s*/ nextgroup=@sdIPAddress,sdAny
syn match sdNetdevTunnelKey contained /^\s*\%(TOS\|TTL\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevTunnelKey contained /^\s*IPv6FlowLabel\s*=\s*/ nextgroup=sdFlowLabel,sdInherit
syn match sdNetdevTunnelKey contained /^\s*EncapsulationLimit\s*=\s*/ nextgroup=sdByteVal,sdNone
syn match sdNetdevTunnelKey contained /^\s*\%(Key\|InputKey\|OutputKey\)\s*=\s*/ nextgroup=sdUInt,sdIPv4Address
syn match sdNetdevTunnelKey contained /^\s*Mode\s*=\s*/ nextgroup=sdTunnelMode
syn match sdNetdevTunnelKey contained /^\s*\%(FOUDestinationPort\|FOUSourcePort\)\s*=\s*/ nextgroup=sdPort
syn match sdNetdevTunnelKey contained /^\s*Encapsulation\s*=\s*/ nextgroup=sdFOUEncap
syn match sdNetdevTunnelKey contained /^\s*IPv6RapidDeploymentPrefix\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix
syn match sdNetdevTunnelKey contained /^\s*ERSPANVersion\s*=\s*/ nextgroup=sdERSPANVersion
syn match sdNetdevTunnelKey contained /^\s*ERSPANIndex\s*=\s*/ nextgroup=sdFlowLabel
syn match sdNetdevTunnelKey contained /^\s*ERSPANDirection\s*=\s*/ nextgroup=sdERSPANDirection
syn match sdNetdevTunnelKey contained /^\s*ERSPANHardwareId\s*=\s*/ nextgroup=sdERSPANHwId
syn keyword sdAny               contained any
" Source: src/network/netdev/tunnel.c — tunnel_mode_table[], config_parse_erspan_version(),
"         config_parse_erspan_direction(), config_parse_erspan_hwid()
syn keyword sdTunnelMode        contained any ipip ip6ip ipip6 ip6ip6
syn match   sdERSPANVersion     contained /+\=0*[0-2]\S\@!/
syn keyword sdERSPANDirection   contained ingress egress
syn match   sdERSPANHwId        contained /+\=\%(0[xX]0*[1-3]\=\x\|0*\%(6[0-3]\|[1-5]\=\d\)\)\S\@!/

syn region sdNetdevFOUBlock matchgroup=sdHeader start=/^\s*\[FooOverUDP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevFOUKey,@sdLine
syn match sdNetdevFOUKey contained /^\s*Encapsulation\s*=\s*/ nextgroup=sdFOUEncap
syn match sdNetdevFOUKey contained /^\s*\%(Port\|PeerPort\)\s*=\s*/ nextgroup=sdPort
syn match sdNetdevFOUKey contained /^\s*Protocol\s*=\s*/ nextgroup=sdIPProtocol,sdByteVal
syn match sdNetdevFOUKey contained /^\s*\%(Peer\|Local\)\s*=\s*/ nextgroup=@sdIPAddress
" Source: src/network/netdev/fou-tunnel.c — fou_encap_type_table[]
syn keyword sdFOUEncap          contained FooOverUDP GenericUDPEncapsulation

syn region sdNetdevWireGuardBlock matchgroup=sdHeader start=/^\s*\[WireGuard\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevWireGuardKey,@sdLine
syn match sdNetdevWireGuardKey contained /^\s*PrivateKey\s*=\s*/ nextgroup=sdWireGuardKey,sdCredentialRef
syn match sdNetdevWireGuardKey contained /^\s*PrivateKeyFile\s*=\s*/ nextgroup=sdFilepath
syn match sdNetdevWireGuardKey contained /^\s*ListenPort\s*=\s*/ nextgroup=sdPort,sdAuto
syn match sdNetdevWireGuardKey contained /^\s*FirewallMark\s*=\s*/ nextgroup=sdUInt
syn match sdNetdevWireGuardKey contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable
syn match sdNetdevWireGuardKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt
" Legacy (deprecated, accepted for compat)
syn match sdNetdevWireGuardKey contained /^\s*FwMark\s*=\s*/ nextgroup=sdUInt

syn region sdNetdevWireGuardPeerBlock matchgroup=sdHeader start=/^\s*\[WireGuardPeer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetdevWireGuardPeerKey,@sdLine
syn match sdNetdevWireGuardPeerKey contained /^\s*\%(PublicKey\|PresharedKey\)\s*=\s*/ nextgroup=sdWireGuardKey,sdCredentialRef
syn match sdNetdevWireGuardPeerKey contained /^\s*\%(PublicKeyFile\|PresharedKeyFile\)\s*=\s*/ nextgroup=sdFilepath
syn match sdNetdevWireGuardPeerKey contained /^\s*AllowedIPs\s*=\s*/ nextgroup=sdAllowedIPList
syn match sdNetdevWireGuardPeerKey contained /^\s*Endpoint\s*=\s*/ nextgroup=sdWireGuardEndpoint,@sdIPAddress,sdCredentialRef
syn match sdNetdevWireGuardPeerKey contained /^\s*PersistentKeepalive\s*=\s*/ nextgroup=sdUInt16,sdOff
syn match sdNetdevWireGuardPeerKey contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTable
syn match sdNetdevWireGuardPeerKey contained /^\s*RouteMetric\s*=\s*/ nextgroup=sdUInt

syn keyword sdAuto              contained auto
syn keyword sdOff               contained off
" 32 bytes in Base64
" Source: src/network/netdev/wireguard.c — wireguard_decode_key_and_warn()
syn match   sdWireGuardKey      contained /[A-Za-z0-9+/]\{42}[AEIMQUYcgkosw048]=\S\@!/
syn match   sdCredentialRef     contained /@[^/:[:space:]]\+\S\@!/
syn region  sdAllowedIPList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdAllowedIP,sdComma,@sdList
syn match   sdAllowedIP         contained /\%(\d\{1,3}\%(\.\d\{1,3}\)\{3}\%(\/\%(3[0-2]\|[12]\=\d\)\)\=\|\x*:\x*:[0-9A-Fa-f:.]*\%(\/\%(12[0-8]\|1[01]\d\|[1-9]\=\d\)\)\=\)[^[:space:],]\@!/
" HOST:PORT | [IPV6ADDRESS]:PORT
syn match   sdWireGuardEndpoint contained /\%([A-Za-z0-9._-]\+\|\[[0-9A-Fa-f:.]\+\]\):+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)\S\@!/

" === 6. Highlight definitions ===

" --- Key links ---
hi def link sdNetdevKey              sdKey
hi def link sdNetdevBridgeKey        sdKey
hi def link sdNetdevVLANKey          sdKey
hi def link sdNetdevBondKey          sdKey
hi def link sdNetdevVRFKey           sdKey
hi def link sdNetdevHSRKey           sdKey
hi def link sdNetdevBatadvKey        sdKey
hi def link sdNetdevMACVLANKey       sdKey
hi def link sdNetdevMACVTAPKey       sdKey
hi def link sdNetdevIPVLANKey        sdKey
hi def link sdNetdevMACsecKey        sdKey
hi def link sdNetdevMACsecRXKey      sdKey
hi def link sdNetdevMACsecTXSAKey    sdKey
hi def link sdNetdevMACsecRXSAKey    sdKey
hi def link sdNetdevIPoIBKey         sdKey
hi def link sdNetdevXfrmKey          sdKey
hi def link sdNetdevWLANKey          sdKey
hi def link sdNetdevTunKey           sdKey
hi def link sdNetdevTapKey           sdKey
hi def link sdNetdevPeerKey          sdKey
hi def link sdNetdevVXCANKey         sdKey
hi def link sdNetdevVXLANKey         sdKey
hi def link sdNetdevGENEVEKey        sdKey
hi def link sdNetdevBareUDPKey       sdKey
hi def link sdNetdevL2TPKey          sdKey
hi def link sdNetdevL2TPSessionKey   sdKey
hi def link sdNetdevTunnelKey        sdKey
hi def link sdNetdevFOUKey           sdKey
hi def link sdNetdevWireGuardKey     sdKey
hi def link sdNetdevWireGuardPeerKey sdKey

" --- Value links ---
hi def link sdNetdevKind        sdValue
hi def link sdNone              sdValue
hi def link sdVLANProtocol      sdValue
hi def link sdIGMPVersion       sdValue
hi def link sdQOSMap            sdValue
hi def link sdBondMode          sdValue
hi def link sdBondHashPolicy    sdValue
hi def link sdBondLACPRate      sdValue
hi def link sdBondAdSelect      sdValue
hi def link sdBondFailOverMAC   sdValue
hi def link sdBondARPValidate   sdValue
hi def link sdBondARPTargets    sdValue
hi def link sdBondReselect      sdValue
hi def link sdBondPortKey       sdValue
hi def link sdHSRProtocol       sdValue
hi def link sdBatadvGateway     sdValue
hi def link sdBatadvAlgorithm   sdValue
hi def link sdMACVLANMode       sdValue
hi def link sdNo                sdValue
hi def link sdIPVLANMode        sdValue
hi def link sdIPVLANFlags       sdValue
hi def link sdMACsecKeyId       sdValue
hi def link sdMACsecKey         sdValue
hi def link sdIPoIBKey          sdValue
hi def link sdWLANType          sdValue
hi def link sdInherit           sdValue
hi def link sdTunnelLocalType   sdValue
hi def link sdTunnelVNI         sdValue
hi def link sdFlowLabel         sdValue
hi def link sdMulticastAddress  sdValue
hi def link sdBareUDPType       sdValue
hi def link sdL2TPLocal         sdValue
hi def link sdL2TPEncap         sdValue
hi def link sdL2TPHeader        sdValue
hi def link sdAny               sdValue
hi def link sdTunnelMode        sdValue
hi def link sdERSPANVersion     sdValue
hi def link sdERSPANDirection   sdValue
hi def link sdERSPANHwId        sdValue
hi def link sdFOUEncap          sdValue
hi def link sdAuto              sdValue
hi def link sdOff               sdValue
hi def link sdWireGuardKey      sdValue
hi def link sdCredentialRef     sdValue
hi def link sdAllowedIP         sdValue
hi def link sdWireGuardEndpoint sdValue

" --- Other links ---
hi def link sdBondActorErr Error
hi def link sdMulticastErr Error

let b:current_syntax = "systemdnetdev"

let &cpo = s:cpo_save
unlet s:cpo_save
