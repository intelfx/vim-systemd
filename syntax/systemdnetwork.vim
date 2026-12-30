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

" === 10. Highlight definitions ===

" --- Key links ---
hi def link sdNetworkMatchKey        sdKey
hi def link sdNetworkLinkKey         sdKey

" --- Value links ---
hi def link sdOperState          sdValue
hi def link sdRequiredFamily     sdValue
hi def link sdActivationPolicy   sdValue

let b:current_syntax = "systemdnetwork"

let &cpo = s:cpo_save
unlet s:cpo_save
