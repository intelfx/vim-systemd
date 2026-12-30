" Filename:     systemdsysextconf.vim
" Purpose:      Vim syntax file
" Language:     systemd sysext.conf and confext.conf files, see sysext.conf(5)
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

" === 1. [SysExt] and [ConfExt] ===
" Source: src/sysext/sysext.c — parse_config_file()

syn region sdSysExtBlock matchgroup=sdHeader start=/^\s*\[\%(SysExt\|ConfExt\)\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysExtKey,@sdLine
syn match sdSysExtKey contained /^\s*Mutable\s*=\s*/ nextgroup=sdBool,sdMutableMode
syn match sdSysExtKey contained /^\s*ImagePolicy\s*=\s*/ nextgroup=@sdImagePolicy

" Source: src/sysext/sysext.c — mutable_mode_table[]
syn keyword sdMutableMode contained auto import ephemeral ephemeral-import

" === 2. Highlight definitions ===

hi def link sdSysExtKey sdKey

hi def link sdMutableMode sdValue

let b:current_syntax = "systemdsysextconf"

let &cpo = s:cpo_save
unlet s:cpo_save
