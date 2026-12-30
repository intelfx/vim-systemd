" Filename:     systemdjournaldconf.vim
" Purpose:      Vim syntax file
" Language:     systemd journald.conf files, see journald.conf(5)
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

" === 1. [Journal] ===
" The directives are listed in the same order as in the manual page.
" Source: src/journal/journald-gperf.gperf

syn region sdJournalBlock matchgroup=sdHeader start=/^\s*\[Journal\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdJournalKey,@sdLine
syn match sdJournalKey contained /^\s*Storage\s*=\s*/ nextgroup=sdJournalStorage
syn match sdJournalKey contained /^\s*Compress\s*=\s*/ nextgroup=sdBoolWord,sdDatasize
syn match sdJournalKey contained /^\s*\%(Seal\|ReadKMsg\|ForwardToSyslog\|ForwardToKMsg\|ForwardToConsole\|ForwardToWall\)\s*=\s*/ nextgroup=sdBool
syn match sdJournalKey contained /^\s*SplitMode\s*=\s*/ nextgroup=sdJournalSplitMode
syn match sdJournalKey contained /^\s*\%(RateLimitIntervalSec\|MaxFileSec\|MaxRetentionSec\|SyncIntervalSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdJournalKey contained /^\s*\%(RateLimitBurst\|SystemMaxFiles\|RuntimeMaxFiles\)\s*=\s*/ nextgroup=sdUInt
syn match sdJournalKey contained /^\s*\%(SystemMaxUse\|SystemKeepFree\|SystemMaxFileSize\|RuntimeMaxUse\|RuntimeKeepFree\|RuntimeMaxFileSize\|LineMax\)\s*=\s*/ nextgroup=sdDatasize
syn match sdJournalKey contained /^\s*ForwardToSocket\s*=\s*/ nextgroup=sdPort,sdSocketAddress,sdSocketAbstract,sdSocketVsock,sdFilepath
syn match sdJournalKey contained /^\s*\%(MaxLevelStore\|MaxLevelSyslog\|MaxLevelKMsg\|MaxLevelConsole\|MaxLevelWall\|MaxLevelSocket\)\s*=\s*/ nextgroup=sdSyslogLevel
syn match sdJournalKey contained /^\s*Audit\s*=\s*/ nextgroup=sdBool,sdJournalAudit
syn match sdJournalKey contained /^\s*TTYPath\s*=\s*/ nextgroup=sdFilepath
" Legacy (deprecated, accepted for compat)
syn match sdJournalKey contained /^\s*RateLimitInterval\s*=\s*/ nextgroup=sdDuration

" Source: src/journal/journald-config.c — storage_table[], split_mode_table[], audit_set_mode_table[]
syn keyword sdJournalStorage   contained auto volatile persistent none
syn keyword sdJournalSplitMode contained login uid none
syn keyword sdJournalAudit     contained keep

" === 2. Highlight definitions ===

hi def link sdJournalKey sdKey

hi def link sdJournalStorage   sdValue
hi def link sdJournalSplitMode sdValue
hi def link sdJournalAudit     sdValue

let b:current_syntax = "systemdjournaldconf"

let &cpo = s:cpo_save
unlet s:cpo_save
