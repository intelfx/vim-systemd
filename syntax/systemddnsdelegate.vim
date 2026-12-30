" Filename:     systemddnsdelegate.vim
" Purpose:      Vim syntax file
" Language:     systemd .dns-delegate files, see systemd.dns-delegate(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" specifiers are not expanded in these files
syn cluster sdFormat remove=sdFormatErr,sdFormatStr

" === 1. [Delegate] ===
" Source: src/resolve/resolved-dns-delegate-gperf.gperf

syn region sdDNSDelegateBlock matchgroup=sdHeader start=/^\s*\[Delegate\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdDNSDelegateKey,@sdLine
syn match sdDNSDelegateKey contained /^\s*DNS\s*=\s*/ nextgroup=sdDNSServerList
syn match sdDNSDelegateKey contained /^\s*Domains\s*=\s*/ nextgroup=sdRouteDomainList
syn match sdDNSDelegateKey contained /^\s*DefaultRoute\s*=\s*/ nextgroup=sdBool
syn match sdDNSDelegateKey contained /^\s*FirewallMark\s*=\s*/ nextgroup=sdUInt

" === 2. Highlight definitions ===

hi def link sdDNSDelegateKey sdKey

let b:current_syntax = "systemddnsdelegate"

let &cpo = s:cpo_save
unlet s:cpo_save
