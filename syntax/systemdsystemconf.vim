" Filename:     systemdsystemconf.vim
" Purpose:      Vim syntax file
" Language:     systemd system.conf and user.conf files, see systemd-system.conf(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" these are only used by DefaultEnvironment= and ManagerEnvironment=
" Source: src/core/load-fragment.c — config_parse_environ()
syn clear sdFormatStr
syn match sdFormatStr contained /%[%aAbBgGhHlmMoqsTuUvVwW]/

" === 1. [Manager] ===
" The directives are listed in the same order as in the manual page.
" Source: src/core/main.c — parse_config_file()

syn region sdManagerBlock matchgroup=sdHeader start=/^\s*\[Manager\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdManagerKey,@sdLine
" --- Logging and crash handling ---
syn match sdManagerKey contained /^\s*\%(LogColor\|LogLocation\|LogTime\)\s*=\s*/ nextgroup=sdBool
syn match sdManagerKey contained /^\s*LogLevel\s*=\s*/ nextgroup=sdLogLevelList
syn match sdManagerKey contained /^\s*LogTarget\s*=\s*/ nextgroup=sdLogTarget
syn match sdManagerKey contained /^\s*\%(DumpCore\|CrashShell\)\s*=\s*/ nextgroup=sdBool
syn match sdManagerKey contained /^\s*CrashChangeVT\s*=\s*/ nextgroup=sdInt,sdBoolWord
syn match sdManagerKey contained /^\s*CrashAction\s*=\s*/ nextgroup=sdCrashAction
syn match sdManagerKey contained /^\s*ShowStatus\s*=\s*/ nextgroup=sdBool,sdShowStatus
syn match sdManagerKey contained /^\s*StatusUnitFormat\s*=\s*/ nextgroup=sdStatusUnitFormat
syn match sdManagerKey contained /^\s*\%(DefaultStandardOutput\|DefaultStandardError\)\s*=\s*/ nextgroup=sdManagerOutput
syn match sdManagerKey contained /^\s*CtrlAltDelBurstAction\s*=\s*/ nextgroup=sdEmergencyAction
" --- Resources ---
syn match sdManagerKey contained /^\s*DefaultTimerAccuracySec\s*=\s*/ nextgroup=sdDuration
syn match sdManagerKey contained /^\s*TimerSlackNSec\s*=\s*/ nextgroup=sdDurationNSec
syn match sdManagerKey contained /^\s*CPUAffinity\s*=\s*/ nextgroup=sdCPUSet
syn match sdManagerKey contained /^\s*NUMAPolicy\s*=\s*/ nextgroup=sdNUMAPolicy
syn match sdManagerKey contained /^\s*NUMAMask\s*=\s*/ nextgroup=sdCPUSet,sdNUMAMaskAll
syn match sdManagerKey contained /^\s*\%(DefaultMemoryAccounting\|DefaultTasksAccounting\|DefaultIOAccounting\|DefaultIPAccounting\|DefaultMemoryZSwapWriteback\)\s*=\s*/ nextgroup=sdBool
syn match sdManagerKey contained /^\s*DefaultTasksMax\s*=\s*/ nextgroup=sdUInt,sdPermyriad,sdInfinity,sdZeroErr
syn match sdManagerKey contained /^\s*\%(DefaultLimitNOFILE\|DefaultLimitNPROC\|DefaultLimitLOCKS\|DefaultLimitSIGPENDING\|DefaultLimitRTPRIO\)\s*=\s*/ nextgroup=sdRlimit
syn match sdManagerKey contained /^\s*\%(DefaultLimitFSIZE\|DefaultLimitDATA\|DefaultLimitSTACK\|DefaultLimitCORE\|DefaultLimitRSS\|DefaultLimitAS\|DefaultLimitMEMLOCK\|DefaultLimitMSGQUEUE\)\s*=\s*/ nextgroup=sdRlimitSize
syn match sdManagerKey contained /^\s*\%(DefaultLimitCPU\|DefaultLimitRTTIME\)\s*=\s*/ nextgroup=sdRlimitTime
syn match sdManagerKey contained /^\s*DefaultLimitNICE\s*=\s*/ nextgroup=sdRlimitNice
syn match sdManagerKey contained /^\s*DefaultOOMPolicy\s*=\s*/ nextgroup=sdOOMPolicy
syn match sdManagerKey contained /^\s*DefaultOOMScoreAdjust\s*=\s*/ nextgroup=sdOOMScoreAdj
syn match sdManagerKey contained /^\s*\%(DefaultMemoryPressureWatch\|DefaultCPUPressureWatch\|DefaultIOPressureWatch\)\s*=\s*/ nextgroup=sdPressureWatch,sdBool
syn match sdManagerKey contained /^\s*\%(DefaultMemoryPressureThresholdSec\|DefaultCPUPressureThresholdSec\|DefaultIOPressureThresholdSec\)\s*=\s*/ nextgroup=sdDuration
" --- Hardware watchdog ---
syn match sdManagerKey contained /^\s*\%(RuntimeWatchdogSec\|RuntimeWatchdogPreSec\|RebootWatchdogSec\|KExecWatchdogSec\)\s*=\s*/ nextgroup=sdDuration,sdWatchdogSec
syn match sdManagerKey contained /^\s*RuntimeWatchdogPreGovernor\s*=\s*/ nextgroup=sdSafeString
syn match sdManagerKey contained /^\s*WatchdogDevice\s*=\s*/ nextgroup=sdFilepath
" --- Security ---
syn match sdManagerKey contained /^\s*CapabilityBoundingSet\s*=\s*\~\=/ contains=sdInvertFlag nextgroup=sdCapNameList
syn match sdManagerKey contained /^\s*\%(NoNewPrivileges\|DefaultRestrictSUIDSGID\)\s*=\s*/ nextgroup=sdBool
syn match sdManagerKey contained /^\s*ProtectSystem\s*=\s*/ nextgroup=sdBool,sdProtectSystemPID1
syn match sdManagerKey contained /^\s*RestrictFileSystemAccess\s*=\s*/ nextgroup=sdBool,sdRestrictFSAccess
syn match sdManagerKey contained /^\s*SecureBits\s*=\s*/ nextgroup=sdSecureBitList
syn match sdManagerKey contained /^\s*SystemCallArchitectures\s*=\s*/ nextgroup=sdSyscallArchList
syn match sdManagerKey contained /^\s*DefaultSmackProcessLabel\s*=\s*/ nextgroup=sdString
" --- Timeouts and rate limits ---
syn match sdManagerKey contained /^\s*\%(DefaultTimeoutStartSec\|DefaultTimeoutStopSec\|DefaultTimeoutAbortSec\|DefaultRestartSec\|DefaultDeviceTimeoutSec\|DefaultStartLimitIntervalSec\|ReloadLimitIntervalSec\|EventLoopRateLimitIntervalSec\|MinimumUptimeSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdManagerKey contained /^\s*\%(DefaultStartLimitBurst\|ReloadLimitBurst\|EventLoopRateLimitBurst\)\s*=\s*/ nextgroup=sdUInt
" --- Environment ---
syn match sdManagerKey contained /^\s*\%(DefaultEnvironment\|ManagerEnvironment\)\s*=\s*/ nextgroup=sdEnvDefs
" --- Legacy (deprecated, accepted for compat) ---
syn match sdManagerKey contained /^\s*CrashReboot\s*=\s*/ nextgroup=sdBool
syn match sdManagerKey contained /^\s*DefaultStartLimitInterval\s*=\s*/ nextgroup=sdDuration
syn match sdManagerKey contained /^\s*ShutdownWatchdogSec\s*=\s*/ nextgroup=sdDuration,sdWatchdogSec
syn match sdManagerKey contained /^\s*\%(JoinControllers\|DefaultCPUAccounting\|DefaultBlockIOAccounting\)\s*=\s*/ nextgroup=sdString

" === 2. Value types ===

" LEVEL or TARGET:LEVEL, separated by commas
" Source: src/basic/log.c — log_set_max_level_from_string(), log_target_table[]
syn match   sdLogLevel       contained /\%(emerg\|alert\|crit\|err\|warning\|notice\|info\|debug\|+\=0*[0-7]\)[^,[:space:]]\@!/
syn match   sdLogLevelTarget contained /\%(console\|kmsg\|journal\|syslog\):/ contains=sdColon nextgroup=sdLogLevel
syn region  sdLogLevelList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdLogLevel,sdLogLevelTarget,sdComma,@sdList
syn keyword sdLogTarget      contained console console-prefixed kmsg journal journal-or-kmsg syslog syslog-or-kmsg auto null
" Source: src/core/crash-handler.c — crash_action_table[]
syn keyword sdCrashAction    contained freeze reboot poweroff
" Source: src/core/show-status.c — show_status_table[], status_unit_format_table[]
syn keyword sdShowStatus     contained error auto
syn keyword sdStatusUnitFormat contained name description combined
" Source: src/core/main.c — config_parse_output_restricted()
syn keyword sdManagerOutput  contained inherit null tty
syn match   sdManagerOutput  contained /\%(syslog\|kmsg\|journal\)\%(+console\)\=\S\@!/
" Source: src/core/load-fragment.c — config_parse_watchdog_sec()
syn keyword sdWatchdogSec    contained default off
" Source: src/core/main.c — config_parse_protect_system_pid1()
syn keyword sdProtectSystemPID1 contained auto
" Source: src/core/bpf-restrict-fsaccess.c — restrict_filesystem_access_table[]
syn keyword sdRestrictFSAccess contained exec

" === 3. Highlight definitions ===

" --- Key links ---
hi def link sdManagerKey sdKey

" --- Value links ---
hi def link sdLogLevel          sdValue
hi def link sdLogTarget         sdValue
hi def link sdCrashAction       sdValue
hi def link sdShowStatus        sdValue
hi def link sdStatusUnitFormat  sdValue
hi def link sdManagerOutput     sdValue
hi def link sdWatchdogSec       sdValue
hi def link sdProtectSystemPID1 sdValue
hi def link sdRestrictFSAccess  sdValue
hi def link sdLogLevelTarget Identifier

let b:current_syntax = "systemdsystemconf"

let &cpo = s:cpo_save
unlet s:cpo_save
