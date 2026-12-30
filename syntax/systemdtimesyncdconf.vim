" Filename:     systemdtimesyncdconf.vim
" Purpose:      Vim syntax file
" Language:     systemd timesyncd.conf files, see timesyncd.conf(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" specifiers are not expanded in this file
syn cluster sdFormat remove=sdFormatErr,sdFormatStr

" === 1. [Time] ===
" Source: src/timesync/timesyncd-gperf.gperf

syn region sdTimeBlock matchgroup=sdHeader start=/^\s*\[Time\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdTimeKey,@sdLine
syn match sdTimeKey contained /^\s*\%(NTP\|FallbackNTP\)\s*=\s*/ nextgroup=sdServerList
syn match sdTimeKey contained /^\s*\%(RootDistanceMaxSec\|PollIntervalMinSec\|PollIntervalMaxSec\|ConnectionRetrySec\|SaveIntervalSec\)\s*=\s*/ nextgroup=sdDuration
" Legacy (deprecated, accepted for compat)
syn match sdTimeKey contained /^\s*Servers\s*=\s*/ nextgroup=sdServerList

" === 2. Highlight definitions ===

hi def link sdTimeKey sdKey

let b:current_syntax = "systemdtimesyncdconf"

let &cpo = s:cpo_save
unlet s:cpo_save
