" Filename:     systemdnetworkdconf.vim
" Purpose:      Vim syntax file
" Language:     systemd networkd.conf files, see networkd.conf(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdnetworkcommon.vim

" The sections and directives are listed in the same order as in the manual page.
" Source: src/network/networkd-gperf.gperf

" === 1. [Network] ===

syn region sdNetworkdNetworkBlock matchgroup=sdHeader start=/^\s*\[Network\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdNetworkKey,@sdLine
syn match sdNetworkdNetworkKey contained /^\s*\%(SpeedMeter\|ManageForeignRoutingPolicyRules\|ManageForeignRoutes\|ManageForeignNextHops\|IPv4Forwarding\|IPv6Forwarding\)\s*=\s*/ nextgroup=sdBool
syn match sdNetworkdNetworkKey contained /^\s*SpeedMeterIntervalSec\s*=\s*/ nextgroup=sdDuration
syn match sdNetworkdNetworkKey contained /^\s*RouteTable\s*=\s*/ nextgroup=sdRouteTableNameList
syn match sdNetworkdNetworkKey contained /^\s*IPv6PrivacyExtensions\s*=\s*/ nextgroup=sdBool,sdIPv6Privacy
syn match sdNetworkdNetworkKey contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains

" NAME:NUMBER, the names must not be numbers, or the names of the predefined tables
" Source: src/network/networkd-route-util.c — config_parse_route_table_names()
syn match   sdRouteTableName     contained /\%(\d\+:\|\%(default\|main\|local\):\)\@![^:[:space:]\\]\+:+\=\%(0[xX]\x\+\|0[bB][01]\+\|0[oO]\o\+\|\d\+\)\S\@!/ contains=sdColon
syn region  sdRouteTableNameList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdRouteTableName,@sdList

" === 2. [IPv6AcceptRA] ===

syn region sdNetworkdIPv6AcceptRABlock matchgroup=sdHeader start=/^\s*\[IPv6AcceptRA\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdIPv6AcceptRAKey,@sdLine
syn match sdNetworkdIPv6AcceptRAKey contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains

" === 3. [IPv6AddressLabel] ===

syn region sdNetworkdIPv6AddressLabelBlock matchgroup=sdHeader start=/^\s*\[IPv6AddressLabel\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdIPv6AddressLabelKey,@sdLine
syn match sdNetworkdIPv6AddressLabelKey contained /^\s*Label\s*=\s*/ nextgroup=sdUInt,sdLabelErr
syn match sdNetworkdIPv6AddressLabelKey contained /^\s*Prefix\s*=\s*/ nextgroup=sdIPv6Address,sdIPv6Prefix

syn match   sdLabelErr contained /+\=\%(4294967295\|0[xX][fF]\{8}\)\S\@!/

" === 4. [DHCPv4] ===

syn region sdNetworkdDHCPv4Block matchgroup=sdHeader start=/^\s*\[DHCPv4\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdDHCPv4Key,@sdLine
syn match sdNetworkdDHCPv4Key contained /^\s*ClientIdentifier\s*=\s*/ nextgroup=sdDHCPClientId
syn match sdNetworkdDHCPv4Key contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkdDHCPv4Key contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkdDHCPv4Key contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains

" === 5. [DHCPv6] ===

syn region sdNetworkdDHCPv6Block matchgroup=sdHeader start=/^\s*\[DHCPv6\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdDHCPv6Key,@sdLine
syn match sdNetworkdDHCPv6Key contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkdDHCPv6Key contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData
syn match sdNetworkdDHCPv6Key contained /^\s*UseDomains\s*=\s*/ nextgroup=sdBool,sdUseDomains

" === 6. [DHCPRelay] ===

syn region sdNetworkdDHCPRelayBlock matchgroup=sdHeader start=/^\s*\[DHCPRelay\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdDHCPRelayKey,@sdLine
syn match sdNetworkdDHCPRelayKey contained /^\s*ServerAddress\s*=\s*/ nextgroup=sdIPv4Address,sdNullAddressErr
syn match sdNetworkdDHCPRelayKey contained /^\s*OverrideServerIdentifier\s*=\s*/ nextgroup=sdBool
syn match sdNetworkdDHCPRelayKey contained /^\s*RemoteId\s*=\s*/ nextgroup=sdDHCPOptionType
syn match sdNetworkdDHCPRelayKey contained /^\s*ExtraOption\s*=\s*/ nextgroup=sdDHCPOption

" === 7. [DHCPServer] ===

syn region sdNetworkdDHCPServerBlock matchgroup=sdHeader start=/^\s*\[DHCPServer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdDHCPServerKey,@sdLine
syn match sdNetworkdDHCPServerKey contained /^\s*PersistLeases\s*=\s*/ nextgroup=sdBool,sdDHCPPersist

" === 8. [DHCP] ===
" Legacy (deprecated, accepted for compat)

syn region sdNetworkdDHCPBlock matchgroup=sdHeader start=/^\s*\[DHCP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNetworkdDHCPKey,@sdLine
syn match sdNetworkdDHCPKey contained /^\s*DUIDType\s*=\s*/ nextgroup=sdDUIDType
syn match sdNetworkdDHCPKey contained /^\s*DUIDRawData\s*=\s*/ nextgroup=sdDUIDRawData

" === 9. Highlight definitions ===

hi def link sdNetworkdNetworkKey          sdKey
hi def link sdNetworkdIPv6AcceptRAKey     sdKey
hi def link sdNetworkdIPv6AddressLabelKey sdKey
hi def link sdNetworkdDHCPv4Key           sdKey
hi def link sdNetworkdDHCPv6Key           sdKey
hi def link sdNetworkdDHCPRelayKey        sdKey
hi def link sdNetworkdDHCPServerKey       sdKey
hi def link sdNetworkdDHCPKey             sdKey

hi def link sdRouteTableName sdValue
hi def link sdLabelErr       Error

let b:current_syntax = "systemdnetworkdconf"

let &cpo = s:cpo_save
unlet s:cpo_save
