" Filename:     systemdpstoreconf.vim
" Purpose:      Vim syntax file
" Language:     systemd pstore.conf files, see pstore.conf(5)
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

" === 1. [PStore] ===
" Source: src/pstore/pstore.c

syn region sdPStoreBlock matchgroup=sdHeader start=/^\s*\[PStore\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdPStoreKey,@sdLine
syn match sdPStoreKey contained /^\s*Storage\s*=\s*/ nextgroup=sdPStoreStorage
syn match sdPStoreKey contained /^\s*Unlink\s*=\s*/ nextgroup=sdBool

" Source: src/pstore/pstore.c — pstore_storage_table[]
syn keyword sdPStoreStorage contained none external journal

" === 2. Highlight definitions ===

hi def link sdPStoreKey sdKey

hi def link sdPStoreStorage sdValue

let b:current_syntax = "systemdpstoreconf"

let &cpo = s:cpo_save
unlet s:cpo_save
