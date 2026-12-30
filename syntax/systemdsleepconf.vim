" Filename:     systemdsleepconf.vim
" Purpose:      Vim syntax file
" Language:     systemd sleep.conf files, see systemd-sleep.conf(5)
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

" === 1. [Sleep] ===
" Source: src/shared/sleep-config.c

syn region sdSleepBlock matchgroup=sdHeader start=/^\s*\[Sleep\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSleepKey,@sdLine
syn match sdSleepKey contained /^\s*\%(AllowSuspend\|AllowHibernation\|AllowHybridSleep\|AllowSuspendThenHibernate\|HibernateOnACPower\)\s*=\s*/ nextgroup=sdBool
syn match sdSleepKey contained /^\s*SuspendState\s*=\s*/ nextgroup=sdSleepStateList
syn match sdSleepKey contained /^\s*HibernateMode\s*=\s*/ nextgroup=sdHibernateModeList
syn match sdSleepKey contained /^\s*MemorySleepMode\s*=\s*/ nextgroup=sdMemSleepModeList
syn match sdSleepKey contained /^\s*\%(HibernateDelaySec\|SuspendEstimationSec\)\s*=\s*/ nextgroup=sdDuration
" Legacy (deprecated, accepted for compat)
syn match sdSleepKey contained /^\s*\%(SuspendMode\|HibernateState\|HybridSleepState\|HybridSleepMode\)\s*=\s*/ nextgroup=sdString

" These are written to /sys/power/state, /sys/power/disk, and /sys/power/mem_sleep.
" see https://docs.kernel.org/admin-guide/pm/sleep-states.html
syn keyword sdSleepState         contained mem standby freeze disk
syn region  sdSleepStateList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSleepState,@sdList
syn keyword sdHibernateMode      contained platform shutdown reboot suspend test_resume
syn region  sdHibernateModeList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdHibernateMode,@sdList
syn keyword sdMemSleepMode       contained s2idle shallow deep
syn region  sdMemSleepModeList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdMemSleepMode,@sdList

" === 2. Highlight definitions ===

hi def link sdSleepKey sdKey

hi def link sdSleepState    sdValue
hi def link sdHibernateMode sdValue
hi def link sdMemSleepMode  sdValue

let b:current_syntax = "systemdsleepconf"

let &cpo = s:cpo_save
unlet s:cpo_save
