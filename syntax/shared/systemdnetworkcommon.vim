" Filename:     shared/systemdnetworkcommon.vim
" Purpose:      Vim syntax definitions shared by the systemd network configuration files
" Language:     systemd .network, .netdev, and .link files, see systemd.syntax(7)

" This file is loaded with `runtime` from the syntax files of the individual
" formats. It includes shared/systemdcommon.vim.

let s:cpo_save = &cpo
set cpo&vim

runtime syntax/shared/systemdcommon.vim

" specifiers are not expanded in these files, except for a few directives in .link files
syn cluster sdFormat remove=sdFormatErr,sdFormatStr

" === 1. [Match] ===
" see systemd.network(5), systemd.netdev(5), systemd.link(5)

" --- Conditions ---
" These are the same as the ones in systemd.unit(5), but without the prefix.
" Source: src/shared/net-condition.c — config_parse_net_condition()
syn match sdNetConditionKey contained /^\s*Architecture\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdArch,sdArchNative
syn match sdNetConditionKey contained /^\s*Credential\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCredentialName
syn match sdNetConditionKey contained /^\s*Firmware\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFirmware,sdFirmwareArg
syn match sdNetConditionKey contained /^\s*\%(Host\|KernelCommandLine\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdString
syn match sdNetConditionKey contained /^\s*\%(KernelVersion\|Version\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=@sdVersion
syn match sdNetConditionKey contained /^\s*MachineTag\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdTag
syn match sdNetConditionKey contained /^\s*Virtualization\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdVirtType,sdVirtClass,sdBool

" --- Devices ---
" (for .network and .link files)
syn match sdNetMatchKey contained /^\s*\%(MACAddress\|PermanentMACAddress\)\s*=\s*/ nextgroup=sdHwAddrList
syn match sdNetMatchKey contained /^\s*\%(Driver\|Kind\|Path\|Type\)\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdWordList
syn match sdNetMatchKey contained /^\s*Property\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdEnvDefs

" === 2. [SR-IOV] ===
" (for .network and .link files)
" Source: src/shared/netif-sriov.c

syn region sdNetSRIOVBlock matchgroup=sdHeader start=/^\s*\[SR-IOV\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetSRIOVKey,@sdLine
syn match sdNetSRIOVKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdEtherAddr
syn match sdNetSRIOVKey contained /^\s*\%(VirtualFunction\|QualityOfService\)\s*=\s*/ nextgroup=sdUInt
syn match sdNetSRIOVKey contained /^\s*VLANId\s*=\s*/ nextgroup=sdVLANId
syn match sdNetSRIOVKey contained /^\s*VLANProtocol\s*=\s*/ nextgroup=sdSRIOVProtocol
syn match sdNetSRIOVKey contained /^\s*\%(MACSpoofCheck\|QueryReceiveSideScaling\|Trust\)\s*=\s*/ nextgroup=sdBool
syn match sdNetSRIOVKey contained /^\s*LinkState\s*=\s*/ nextgroup=sdBool,sdSRIOVLinkState
syn match   sdSRIOVProtocol  contained /802\.1\%(Q\|ad\)\S\@!/
syn keyword sdSRIOVLinkState contained auto

" === 3. Value types ===

" Source: src/basic/ether-addr-util.c — parse_hw_addr_full()
"   an address of 4, 6, 16, or 20 bytes, or an IP address
syn match   sdHwAddr         contained /\x\{1,2}\%(\%(:\x\{1,2}\)\{19}\|\%(:\x\{1,2}\)\{15}\|\%(:\x\{1,2}\)\{5}\|\%(:\x\{1,2}\)\{3}\)\S\@!/
syn match   sdHwAddr         contained /\x\{1,2}\%(\%(-\x\{1,2}\)\{19}\|\%(-\x\{1,2}\)\{15}\|\%(-\x\{1,2}\)\{5}\|\%(-\x\{1,2}\)\{3}\)\S\@!/
syn match   sdHwAddr         contained /\x\{1,4}\%(\%(\.\x\{1,4}\)\{9}\|\%(\.\x\{1,4}\)\{7}\|\%(\.\x\{1,4}\)\{1,2}\)\S\@!/
syn region  sdHwAddrList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdHwAddr,@sdIPAddress,@sdList

" Source: src/basic/parse-util.c — parse_mtu()
"   IEC size
syn cluster sdMTU            contains=sdDatasize
syn cluster sdIPv4MTU        contains=sdDatasize,sdIPv4MTUErr
syn cluster sdIPv6MTU        contains=sdDatasize,sdIPv6MTUErr
syn match   sdIPv4MTUErr     contained /+\=0*\%(6[0-7]\|[1-5]\=\d\)B\=\S\@!/
syn match   sdIPv6MTUErr     contained /+\=0*\%(127\d\|12[0-6]\d\|1[01]\d\d\|\d\{1,3}\)B\=\S\@!/

" Source: src/shared/vlan-util.c — parse_vlanid(), parse_vid_range()
let s:vlan = '+\=\%(0[xX]0*\x\{1,3}\|0*\%(409[0-4]\|40[0-8]\d\|[1-3]\d\{3}\|\d\{1,3}\)\)'
exe 'syn match sdVLANId      contained /' .. s:vlan .. '\S\@!/'
exe 'syn match sdVLANRange   contained /' .. s:vlan .. '\%(-' .. s:vlan .. '\)\=\S\@!/'

" lists of interface names
syn region  sdIfnameList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIfname,@sdList
syn region  sdIfnameAltList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIfnameAlt,@sdList

" the null address is not valid for some directives, the group needs to be added to nextgroup=
syn match   sdNullAddressErr contained /\%(0\.0\.0\.0\|::\)\S\@!/

" names of routing tables are defined by RouteTable= in networkd.conf(5)
" Source: src/network/networkd-route-util.c — manager_get_route_table_from_string()
syn match   sdRouteTable     contained /\S\+/
syn match   sdRouteTableErr  contained /0\+\S\@!/

" Source: src/shared/ip-protocol-list.c — parse_ip_protocol_full()
"   - generated from ip-protocol-list.txt in the build directory
syn case ignore
syn keyword sdIPProtocol     contained AGGFRAG AH BEETPH COMP DCCP DSTOPTS EGP ENCAP ESP ETHERNET FRAGMENT GRE HOPOPTS ICMP ICMPV6 IDP IGMP IP IPIP IPV6 L2TP MH MPLS MPTCP MTP NONE PIM PUP RAW ROUTING RSVP SCTP SMC TCP TP UDP UDPLITE
syn case match
" only the numbers of the protocols above are accepted
syn match   sdIPProtocolNum  contained /+\=0*\%(0\|1\|2\|4\|6\|8\|12\|17\|22\|29\|33\|41\|43\|44\|46\|47\|50\|51\|58\|59\|60\|92\|94\|98\|103\|108\|115\|132\|135\|136\|137\|143\|144\|255\|256\|262\)\S\@!/

" --- DUIDs ---
" Source: src/network/networkd-dhcp-common.c — config_parse_duid_type(), config_parse_duid_rawdata()
syn match   sdDUIDType       contained /\%(vendor\|link-layer\|link-layer-time\|uuid\)\S\@!/
syn match   sdDUIDType       contained /link-layer-time:/ nextgroup=sdDUIDTime
syn match   sdDUIDType       contained /+\=0[xX]0*\x\{1,4}\S\@!/
syn match   sdDUIDType       contained /+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|\d\{1,4}\)\S\@!/
" see systemd.time(7), "PARSING TIMESTAMPS"
syn region  sdDUIDTime       contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdCont
syn match   sdDUIDRawData    contained /\x\{1,2}\%(:\x\{1,2}\)*\S\@!/

" --- DHCP options ---
" Source: src/network/networkd-dhcp-common.c — config_parse_dhcp_option()
syn match   sdDHCPOptionType contained /uint8:/ nextgroup=sdByteVal
syn match   sdDHCPOptionType contained /uint16:/ nextgroup=sdUInt16
syn match   sdDHCPOptionType contained /uint32:/ nextgroup=sdUInt
syn match   sdDHCPOptionType contained /ipv4address:/ nextgroup=sdIPv4Address
syn match   sdDHCPOptionType contained /ipv6address:/ nextgroup=sdIPv6Address
syn match   sdDHCPOptionType contained /string:/ nextgroup=sdDHCPOptionText
syn region  sdDHCPOptionText contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEscape,sdEscapeErr,@sdCont
" OPTION:TYPE:VALUE
syn match   sdDHCPOption     contained /+\=0*\%(25[0-4]\|2[0-4]\d\|1\d\d\|[1-9]\d\=\):/ nextgroup=sdDHCPOptionType

" --- Enums used by more than one format ---
syn keyword sdUseDomains     contained route
syn match   sdDHCPClientId   contained /\%(mac\|duid\)\S\@!/
syn keyword sdIPv6Privacy    contained prefer-public kernel
syn keyword sdIPoIBMode      contained datagram connected
syn keyword sdDHCPPersist    contained runtime

" === 4. Highlight definitions ===

hi def link sdNetConditionKey sdKey
hi def link sdNetMatchKey     sdKey
hi def link sdNetSRIOVKey     sdKey

hi def link sdNullAddressErr  Error
hi def link sdIPv4MTUErr      Error
hi def link sdIPv6MTUErr      Error
hi def link sdRouteTableErr   Error

hi def link sdHwAddr         sdValue
hi def link sdVLANId         sdValue
hi def link sdVLANRange      sdValue
hi def link sdIPProtocol     sdValue
hi def link sdIPProtocolNum  sdValue
hi def link sdDUIDType       sdValue
hi def link sdDUIDRawData    sdValue
hi def link sdDHCPOption     sdValue
hi def link sdDHCPOptionType sdValue
hi def link sdUseDomains     sdValue
hi def link sdDHCPClientId   sdValue
hi def link sdIPv6Privacy    sdValue
hi def link sdIPoIBMode      sdValue
hi def link sdDHCPPersist    sdValue
hi def link sdSRIOVProtocol  sdValue
hi def link sdSRIOVLinkState sdValue
hi def link sdRouteTable     sdValue

let &cpo = s:cpo_save
unlet s:cpo_save
