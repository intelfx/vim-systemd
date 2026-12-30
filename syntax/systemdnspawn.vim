" Filename:     systemdnspawn.vim
" Purpose:      Vim syntax file
" Language:     systemd .nspawn files, see systemd.nspawn(5)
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

" The sections and directives are listed in the same order as in the manual page.
" Source: src/nspawn/nspawn-gperf.gperf

" === 1. [Exec] ===

syn region sdNspawnExecBlock matchgroup=sdHeader start=/^\s*\[Exec\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNspawnExecKey,@sdLine
syn match sdNspawnExecKey contained /^\s*\%(Boot\|Ephemeral\|ProcessTwo\|NoNewPrivileges\|NotifyReady\|SuppressSync\)\s*=\s*/ nextgroup=sdBool
syn match sdNspawnExecKey contained /^\s*Parameters\s*=\s*/ nextgroup=sdNspawnArgs
syn match sdNspawnExecKey contained /^\s*Environment\s*=\s*/ nextgroup=sdEnvDefs
syn match sdNspawnExecKey contained /^\s*User\s*=\s*/ nextgroup=sdSafeString
syn match sdNspawnExecKey contained /^\s*WorkingDirectory\s*=\s*/ nextgroup=sdFilepath
syn match sdNspawnExecKey contained /^\s*PivotRoot\s*=\s*/ nextgroup=sdPivotRoot
syn match sdNspawnExecKey contained /^\s*\%(Capability\|DropCapability\|AmbientCapability\)\s*=\s*/ nextgroup=sdNspawnCapList
syn match sdNspawnExecKey contained /^\s*KillSignal\s*=\s*/ nextgroup=sdSignalName
syn match sdNspawnExecKey contained /^\s*Personality\s*=\s*/ nextgroup=sdArch
syn match sdNspawnExecKey contained /^\s*MachineID\s*=\s*/ nextgroup=sdUUID
syn match sdNspawnExecKey contained /^\s*PrivateUsers\s*=\s*/ nextgroup=sdBoolWord,sdPrivateUsers,sdUIDRange
syn match sdNspawnExecKey contained /^\s*PrivateUsersDelegate\s*=\s*/ nextgroup=sdUInt
syn match sdNspawnExecKey contained /^\s*SystemCallFilter\s*=\s*\~\=/ contains=sdInvertFlag nextgroup=sdSyscallList
syn match sdNspawnExecKey contained /^\s*\%(LimitNOFILE\|LimitNPROC\|LimitLOCKS\|LimitSIGPENDING\|LimitRTPRIO\)\s*=\s*/ nextgroup=sdRlimit
syn match sdNspawnExecKey contained /^\s*\%(LimitFSIZE\|LimitDATA\|LimitSTACK\|LimitCORE\|LimitRSS\|LimitAS\|LimitMEMLOCK\|LimitMSGQUEUE\)\s*=\s*/ nextgroup=sdRlimitSize
syn match sdNspawnExecKey contained /^\s*\%(LimitCPU\|LimitRTTIME\)\s*=\s*/ nextgroup=sdRlimitTime
syn match sdNspawnExecKey contained /^\s*LimitNICE\s*=\s*/ nextgroup=sdRlimitNice
syn match sdNspawnExecKey contained /^\s*OOMScoreAdjust\s*=\s*/ nextgroup=sdOOMScoreAdj
syn match sdNspawnExecKey contained /^\s*CPUAffinity\s*=\s*/ nextgroup=sdCPUSet
syn match sdNspawnExecKey contained /^\s*Hostname\s*=\s*/ nextgroup=sdHostname
syn match sdNspawnExecKey contained /^\s*ResolvConf\s*=\s*/ nextgroup=sdBool,sdResolvConf
syn match sdNspawnExecKey contained /^\s*Timezone\s*=\s*/ nextgroup=sdBool,sdTimezoneMode
syn match sdNspawnExecKey contained /^\s*LinkJournal\s*=\s*/ nextgroup=sdBool,sdLinkJournal
syn match sdNspawnExecKey contained /^\s*RestrictAddressFamilies\s*=\s*\~\=/ contains=sdInvertFlag nextgroup=sdAddressFamilyNone,sdAddressFamilyList
syn match sdNspawnExecKey contained /^\s*SetCredential\s*=\s*/ nextgroup=sdSetCredentialID
syn match sdNspawnExecKey contained /^\s*LoadCredential\s*=\s*/ nextgroup=sdLoadCredentialID

syn region  sdNspawnArgs       contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNspawnArg,@sdList
syn match   sdNspawnArg        contained /\%([^[:space:]"'\\]\|\\\S\|"\%([^"\\]\|\\.\)*"\|'\%([^'\\]\|\\.\)*'\)\+/ contains=sdEscapeErr,sdEscape
" NEW-ROOT[:PUT-OLD]
" Source: src/nspawn/nspawn-mount.c — pivot_root_parse()
syn match   sdPivotRoot        contained /\/\%([^:\\]\|\\.\)*\%(:\/.*\)\=$/ contains=sdColon,sdDotDotErr
" Source: src/nspawn/nspawn-settings.c — config_parse_capability()
syn keyword sdNspawnCapAll     contained all
syn region  sdNspawnCapList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNspawnCapAll,sdCapName,@sdList
" Source: src/nspawn/nspawn-settings.c — config_parse_private_users()
syn keyword sdPrivateUsers     contained identity pick managed
syn match   sdUIDRange         contained /\%(65535\>\)\@!\%(0\|[1-9]\d*\)\%(:+\=\d\+\)\=\S\@!/ contains=sdColon
" Source: src/nspawn/nspawn-settings.c — resolv_conf_mode_table[], timezone_mode_table[]
syn keyword sdResolvConf       contained copy-host copy-static copy-uplink copy-stub replace-host replace-static replace-uplink replace-stub bind-host bind-static bind-uplink bind-stub delete auto
syn keyword sdTimezoneMode     contained copy bind symlink delete auto
" Source: src/nspawn/nspawn-util.c — parse_link_journal()
syn keyword sdLinkJournal      contained host try-host guest try-guest auto
" ID:VALUE, ID:PATH, or ID:ID
" Source: src/shared/machine-credential.c — machine_credential_split()
syn match   sdSetCredentialID  contained /[^:/]\+:/ contains=sdColon nextgroup=sdCredentialText
syn region  sdCredentialText   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEscapeErr,sdEscape,@sdCont
syn match   sdLoadCredentialID contained /[^:/]\+:/ contains=sdColon nextgroup=sdFilepath,sdCredentialName

" === 4. Highlight definitions ===

" --- Key links ---
hi def link sdNspawnExecKey    sdKey

" --- Value links ---
hi def link sdNspawnCapAll   sdValue
hi def link sdPrivateUsers   sdValue
hi def link sdUIDRange       sdValue
hi def link sdResolvConf     sdValue
hi def link sdTimezoneMode   sdValue
hi def link sdLinkJournal    sdValue

let b:current_syntax = "systemdnspawn"

let &cpo = s:cpo_save
unlet s:cpo_save
