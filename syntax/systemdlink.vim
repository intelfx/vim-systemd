" Filename:     systemdlink.vim
" Purpose:      Vim syntax file
" Language:     systemd .link files, see systemd.link(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar, common value types, [Match], and [SR-IOV] are defined here
runtime syntax/shared/systemdnetworkcommon.vim

" The sections and directives are listed in the same order as in the manual page.
" Source: src/udev/net/link-config-gperf.gperf

" === 1. [Match] ===

syn region sdLinkMatchBlock matchgroup=sdHeader start=/^\s*\[Match\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdLinkMatchKey,sdNetMatchKey,sdNetConditionKey,@sdLine
syn match sdLinkMatchKey contained /^\s*OriginalName\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdIfnameList

" === 4. Highlight definitions ===

" --- Key links ---
hi def link sdLinkMatchKey sdKey

let b:current_syntax = "systemdlink"

let &cpo = s:cpo_save
unlet s:cpo_save
