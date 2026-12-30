" Filename:     systemdcoredumpconf.vim
" Purpose:      Vim syntax file
" Language:     systemd coredump.conf files, see coredump.conf(5)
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

" === 1. [Coredump] ===
" Source: src/coredump/coredump-gperf.gperf

syn region sdCoredumpBlock matchgroup=sdHeader start=/^\s*\[Coredump\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdCoredumpKey,@sdLine
syn match sdCoredumpKey contained /^\s*Storage\s*=\s*/ nextgroup=sdCoredumpStorage
syn match sdCoredumpKey contained /^\s*\%(Compress\|EnterNamespace\)\s*=\s*/ nextgroup=sdBool
syn match sdCoredumpKey contained /^\s*\%(ProcessSizeMax\|JournalSizeMax\|MaxUse\|KeepFree\)\s*=\s*/ nextgroup=sdDatasize
syn match sdCoredumpKey contained /^\s*ExternalSizeMax\s*=\s*/ nextgroup=sdDatasize,sdInfinity

" Source: src/coredump/coredump-config.c — coredump_storage_table[]
syn keyword sdCoredumpStorage contained none external journal

" === 2. Highlight definitions ===

hi def link sdCoredumpKey sdKey

hi def link sdCoredumpStorage sdValue

let b:current_syntax = "systemdcoredumpconf"

let &cpo = s:cpo_save
unlet s:cpo_save
