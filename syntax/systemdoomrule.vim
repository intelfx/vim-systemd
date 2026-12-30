" Filename:     systemdoomrule.vim
" Purpose:      Vim syntax file
" Language:     systemd-oomd .oomrule files, see oomd.conf(5)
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

" === 1. [Rule] ===
" Source: src/oom/oomd-conf.c

syn region sdOOMRuleBlock matchgroup=sdHeader start=/^\s*\[Rule\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdOOMRuleKey,@sdLine
syn match sdOOMRuleKey contained /^\s*\%(MemoryPressureAbove\|SwapUsageMax\)\s*=\s*/ nextgroup=sdPermyriad
syn match sdOOMRuleKey contained /^\s*LastingSec\s*=\s*/ nextgroup=sdDuration
syn match sdOOMRuleKey contained /^\s*Action\s*=\s*/ nextgroup=sdOOMAction

" Source: src/oom/oomd-conf.c — oomd_action_table[]
syn keyword sdOOMAction contained kill-all kill-by-pgscan kill-by-swap

" === 2. Highlight definitions ===

hi def link sdOOMRuleKey sdKey

hi def link sdOOMAction sdValue

let b:current_syntax = "systemdoomrule"

let &cpo = s:cpo_save
unlet s:cpo_save
