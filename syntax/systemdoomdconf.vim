" Filename:     systemdoomdconf.vim
" Purpose:      Vim syntax file
" Language:     systemd oomd.conf files, see oomd.conf(5)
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

" === 1. [OOM] ===
" Source: src/oom/oomd-conf.c

syn region sdOOMBlock matchgroup=sdHeader start=/^\s*\[OOM\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdOOMKey,@sdLine
syn match sdOOMKey contained /^\s*\%(SwapUsedLimit\|DefaultMemoryPressureLimit\)\s*=\s*/ nextgroup=sdPermyriad
syn match sdOOMKey contained /^\s*\%(DefaultMemoryPressureDurationSec\|PrekillHookTimeoutSec\)\s*=\s*/ nextgroup=sdDuration

" === 2. Highlight definitions ===

hi def link sdOOMKey sdKey

let b:current_syntax = "systemdoomdconf"

let &cpo = s:cpo_save
unlet s:cpo_save
