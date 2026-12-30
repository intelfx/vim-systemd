" Filename:     systemdjournalremoteconf.vim
" Purpose:      Vim syntax file
" Language:     systemd journal-remote.conf files, see journal-remote.conf(5)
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

" === 1. [Remote] ===
" The directives are listed in the same order as in the manual page.
" Source: src/journal-remote/journal-remote-main.c

syn region sdJournalRemoteBlock matchgroup=sdHeader start=/^\s*\[Remote\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdJournalRemoteKey,@sdLine
syn match sdJournalRemoteKey contained /^\s*\%(Seal\|AddClientCertificateSubject\)\s*=\s*/ nextgroup=sdBool
syn match sdJournalRemoteKey contained /^\s*SplitMode\s*=\s*/ nextgroup=sdRemoteSplitMode
syn match sdJournalRemoteKey contained /^\s*\%(ServerKeyFile\|ServerCertificateFile\)\s*=\s*/ nextgroup=sdFilepath
syn match sdJournalRemoteKey contained /^\s*TrustedCertificateFile\s*=\s*/ nextgroup=sdFilepath,sdDashFlag
syn match sdJournalRemoteKey contained /^\s*\%(MaxUse\|KeepFree\|MaxFileSize\)\s*=\s*/ nextgroup=sdDatasize
syn match sdJournalRemoteKey contained /^\s*MaxFiles\s*=\s*/ nextgroup=sdUInt
syn match sdJournalRemoteKey contained /^\s*Compression\s*=\s*/ nextgroup=sdBoolNo,sdCompressionList

" Source: src/journal-remote/journal-remote-main.c — journal_write_split_mode_table[]
syn keyword sdRemoteSplitMode contained none host
" Source: src/journal-remote/journal-compression-util.c — config_parse_compression()
syn case ignore
syn keyword sdBoolNo          contained no n false f off 0
syn case match
syn match   sdCompression     contained /\%(xz\|XZ\|lz4\|LZ4\|zstd\|ZSTD\|gzip\|GZIP\|bzip2\|BZIP2\)\S\@!/
syn region  sdCompressionList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdCompression,@sdList

" === 2. Highlight definitions ===

hi def link sdJournalRemoteKey sdKey

hi def link sdRemoteSplitMode sdValue
hi def link sdBoolNo          sdValue
hi def link sdCompression     sdValue

let b:current_syntax = "systemdjournalremoteconf"

let &cpo = s:cpo_save
unlet s:cpo_save
