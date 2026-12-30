" Filename:     iocostconf.vim
" Purpose:      Vim syntax file
" Language:     systemd iocost.conf files, see iocost.conf(5)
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

" === 1. [IOCost] ===
" Source: src/udev/iocost/iocost.c — parse_config()

syn region sdIOCostBlock matchgroup=sdHeader start=/^\s*\[IOCost\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdIOCostKey,@sdLine
syn match sdIOCostKey contained /^\s*TargetSolution\s*=\s*/ nextgroup=sdIOCostSolution

" the names of the solutions are defined in the hardware database
syn match sdIOCostSolution contained /[A-Za-z0-9_-]\+\S\@!/

" === 2. Highlight definitions ===

hi def link sdIOCostKey sdKey

hi def link sdIOCostSolution sdValue

let b:current_syntax = "iocostconf"

let &cpo = s:cpo_save
unlet s:cpo_save
