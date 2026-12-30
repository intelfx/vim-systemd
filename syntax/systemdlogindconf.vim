" Filename:     systemdlogindconf.vim
" Purpose:      Vim syntax file
" Language:     systemd logind.conf files, see logind.conf(5)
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

" === 1. [Login] ===
" The directives are listed in the same order as in the manual page.
" Source: src/login/logind-gperf.gperf

syn region sdLoginBlock matchgroup=sdHeader start=/^\s*\[Login\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdLoginKey,@sdLine
syn match sdLoginKey contained /^\s*NAutoVTs\s*=\s*/ nextgroup=sdNAutoVTs
syn match sdLoginKey contained /^\s*\%(ReserveVT\|InhibitorsMax\|SessionsMax\)\s*=\s*/ nextgroup=sdUInt
syn match sdLoginKey contained /^\s*\%(KillUserProcesses\|RemoveIPC\|WallMessages\)\s*=\s*/ nextgroup=sdBool
syn match sdLoginKey contained /^\s*\%(KillOnlyUsers\|KillExcludeUsers\)\s*=\s*/ nextgroup=sdUserList
syn match sdLoginKey contained /^\s*IdleAction\s*=\s*/ nextgroup=sdHandleAction
syn match sdLoginKey contained /^\s*\%(IdleActionSec\|InhibitDelayMaxSec\|UserStopDelaySec\|HoldoffTimeoutSec\|StopIdleSessionSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdLoginKey contained /^\s*SleepOperation\s*=\s*/ nextgroup=sdSleepOperationList
syn match sdLoginKey contained /^\s*\%(HandlePowerKey\|HandlePowerKeyLongPress\|HandleRebootKey\|HandleRebootKeyLongPress\|HandleSuspendKey\|HandleSuspendKeyLongPress\|HandleHibernateKey\|HandleHibernateKeyLongPress\)\s*=\s*/ nextgroup=sdHandleAction
syn match sdLoginKey contained /^\s*\%(HandleLidSwitch\|HandleLidSwitchExternalPower\|HandleLidSwitchDocked\|HandleSecureAttentionKey\)\s*=\s*/ nextgroup=sdHandleAction
syn match sdLoginKey contained /^\s*\%(PowerKeyIgnoreInhibited\|SuspendKeyIgnoreInhibited\|HibernateKeyIgnoreInhibited\|LidSwitchIgnoreInhibited\|RebootKeyIgnoreInhibited\)\s*=\s*/ nextgroup=sdBool
syn match sdLoginKey contained /^\s*RuntimeDirectorySize\s*=\s*/ nextgroup=sdDatasize,sdPermyriad,sdZeroErr
syn match sdLoginKey contained /^\s*RuntimeDirectoryInodesMax\s*=\s*/ nextgroup=sdDatasize
syn match sdLoginKey contained /^\s*DesignatedMaintenanceTime\s*=\s*/ nextgroup=@sdCalendar
" Legacy (deprecated, accepted for compat)
syn match sdLoginKey contained /^\s*UserTasksMax\s*=\s*/ nextgroup=sdString

" 0..15
" Source: src/login/logind-dbus.c — config_parse_n_autovts()
syn match   sdNAutoVTs           contained /+\=0*\%(1[0-5]\|\d\)\S\@!/
" Source: src/login/logind-action.c — handle_action_table[]
syn keyword sdHandleAction       contained ignore poweroff reboot halt kexec soft-reboot suspend hibernate hybrid-sleep suspend-then-hibernate sleep factory-reset lock secure-attention-key
" Source: src/login/logind-action.c — config_parse_handle_action_sleep()
syn keyword sdSleepOperation     contained suspend hibernate hybrid-sleep suspend-then-hibernate
syn region  sdSleepOperationList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSleepOperation,@sdList

" === 2. Highlight definitions ===

hi def link sdLoginKey sdKey

hi def link sdNAutoVTs       sdValue
hi def link sdHandleAction   sdValue
hi def link sdSleepOperation sdValue

let b:current_syntax = "systemdlogindconf"

let &cpo = s:cpo_save
unlet s:cpo_save
