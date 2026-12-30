" Filename:     udevconf.vim
" Purpose:      Vim syntax file
" Language:     udev.conf files, see udev.conf(5)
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

" === 1. Settings ===
" There are no sections in this file.
" Source: src/udev/udev-config.c — manager_parse_udev_config()

syn region sdUdevBlock start=/\%^/ end=/\%$/ contains=sdUdevKey,@sdLine
syn match sdUdevKey contained /^\s*udev_log\s*=\s*/ nextgroup=sdSyslogLevel
syn match sdUdevKey contained /^\s*children_max\s*=\s*/ nextgroup=sdUInt
syn match sdUdevKey contained /^\s*\%(exec_delay\|event_timeout\)\s*=\s*/ nextgroup=sdDuration
syn match sdUdevKey contained /^\s*timeout_signal\s*=\s*/ nextgroup=sdSignalName
syn match sdUdevKey contained /^\s*resolve_names\s*=\s*/ nextgroup=sdResolveNames

" Source: src/udev/udev-rules.c — resolve_name_timing_table[]
syn keyword sdResolveNames contained never late early

" === 2. Highlight definitions ===

hi def link sdUdevKey sdKey

hi def link sdResolveNames sdValue

let b:current_syntax = "udevconf"

let &cpo = s:cpo_save
unlet s:cpo_save
