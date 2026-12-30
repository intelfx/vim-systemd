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

" === 6. Highlight definitions ===

" --- Key links ---
hi def link sdNetdevKey              sdKey

" --- Value links ---
hi def link sdNetdevKind        sdValue
hi def link sdNone              sdValue

let b:current_syntax = "systemdnetdev"

let &cpo = s:cpo_save
unlet s:cpo_save
