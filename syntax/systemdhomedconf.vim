" Filename:     systemdhomedconf.vim
" Purpose:      Vim syntax file
" Language:     systemd homed.conf files, see homed.conf(5)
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

" === 1. [Home] ===
" Source: src/home/homed-gperf.gperf

syn region sdHomeBlock matchgroup=sdHeader start=/^\s*\[Home\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdHomeKey,@sdLine
syn match sdHomeKey contained /^\s*DefaultStorage\s*=\s*/ nextgroup=sdHomeStorage
syn match sdHomeKey contained /^\s*DefaultFileSystemType\s*=\s*/ nextgroup=sdHomeFSType

" Source: src/shared/user-record.c — user_storage_table[]
syn keyword sdHomeStorage contained classic luks directory subvolume fscrypt cifs
" Source: src/home/home-util.c — supported_fstype()
syn keyword sdHomeFSType  contained ext4 btrfs xfs

" === 2. Highlight definitions ===

hi def link sdHomeKey sdKey

hi def link sdHomeStorage sdValue
hi def link sdHomeFSType  sdValue

let b:current_syntax = "systemdhomedconf"

let &cpo = s:cpo_save
unlet s:cpo_save
