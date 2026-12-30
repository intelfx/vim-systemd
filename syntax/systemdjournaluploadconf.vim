" Filename:     systemdjournaluploadconf.vim
" Purpose:      Vim syntax file
" Language:     systemd journal-upload.conf files, see journal-upload.conf(5)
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

" === 1. [Upload] ===
" The directives are listed in the same order as in the manual page.
" Source: src/journal-remote/journal-upload.c

syn region sdJournalUploadBlock matchgroup=sdHeader start=/^\s*\[Upload\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdJournalUploadKey,@sdLine
syn match sdJournalUploadKey contained /^\s*URL\s*=\s*/ nextgroup=sdSafeString
syn match sdJournalUploadKey contained /^\s*\%(ServerKeyFile\|ServerCertificateFile\|TrustedCertificateFile\)\s*=\s*/ nextgroup=sdFilepath,sdDashFlag
syn match sdJournalUploadKey contained /^\s*NetworkTimeoutSec\s*=\s*/ nextgroup=sdDuration
syn match sdJournalUploadKey contained /^\s*Compression\s*=\s*/ nextgroup=sdBoolNo,sdCompressionList
syn match sdJournalUploadKey contained /^\s*ForceCompression\s*=\s*/ nextgroup=sdBool
syn match sdJournalUploadKey contained /^\s*Header\s*=\s*/ nextgroup=sdHttpHeader

" ALGORITHM[:LEVEL]
" Source: src/journal-remote/journal-compression-util.c — config_parse_compression()
syn case ignore
syn keyword sdBoolNo          contained no n false f off 0
syn case match
syn match   sdCompression     contained /\%(xz\|XZ\|lz4\|LZ4\|zstd\|ZSTD\|gzip\|GZIP\|bzip2\|BZIP2\)\%(:[-+]\=\d\+\)\=\S\@!/ contains=sdColon
syn region  sdCompressionList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdCompression,@sdList
" NAME: VALUE
" Source: src/journal-remote/journal-upload.c — config_parse_header()
syn match   sdHttpHeader      contained /[!#$%&'*+.^_`|~0-9A-Za-z-]\+\s*:/ contains=sdColon nextgroup=sdHttpHeaderValue skipwhite
syn region  sdHttpHeaderValue contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEscapeErr,sdEscape,@sdCont

" === 2. Highlight definitions ===

hi def link sdJournalUploadKey sdKey

hi def link sdBoolNo      sdValue
hi def link sdCompression sdValue
hi def link sdHttpHeader Identifier

let b:current_syntax = "systemdjournaluploadconf"

let &cpo = s:cpo_save
unlet s:cpo_save
