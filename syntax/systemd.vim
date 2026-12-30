" Filename:     systemd.vim
" Purpose:      Vim syntax file
" Language:     systemd unit files, see systemd.syntax(7)
" Maintainer:   Will Woods <wwoods@redhat.com>
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar, common value types, and base highlights are defined here
runtime syntax/shared/systemdcommon.vim

" === 1. Common flag types ===

syn match sdExecFlag       contained /[-@:|+!]/

" === 2. Exec context keys and value types ===
" (for [Service|Socket|Mount|Swap])
" see systemd.exec(5)

" --- Exec commands ---
syn match sdServiceKey contained /^\s*Exec\%(Condition\|Start\%(Pre\|Post\)\=\|Reload\%(Post\)\=\|Stop\%(Post\)\=\)\s*=\s*[-@:|+!]*/ contains=sdExecFlag nextgroup=sdExecFile
syn match sdSocketKey contained /^\s*Exec\%(Start\|Stop\)\%(Pre\|Post\)\s*=\s*[-@:|+!]*/ contains=sdExecFlag nextgroup=sdExecFile
" '|' passes the command line to the shell, hence there is no command
syn match sdServiceKey contained /^\s*Exec\%(Condition\|Start\%(Pre\|Post\)\=\|Reload\%(Post\)\=\|Stop\%(Post\)\=\)\s*=\s*[-@:+!]*|[-@:|+!]*\s\+/ contains=sdExecFlag nextgroup=sdExecArgs
syn match sdSocketKey contained /^\s*Exec\%(Start\|Stop\)\%(Pre\|Post\)\s*=\s*[-@:+!]*|[-@:|+!]*\s\+/ contains=sdExecFlag nextgroup=sdExecArgs
" --- Paths ---
syn match sdExecKey contained /^\s*WorkingDirectory\s*=\s*-\=/ contains=sdDashFlag nextgroup=sdFilepathFmt,sdHomeDir
syn match sdExecKey contained /^\s*\%(RootDirectory\|RootImage\|RootVerity\|RootMStack\|TTYPath\)\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdExecKey contained /^\s*\%(UserNamespace\|NetworkNamespace\|IPCNamespace\)Path\s*=\s*/ nextgroup=sdFilepathFmt
" --- Directories ---
syn match sdExecKey contained /^\s*\%(Runtime\|State\|Cache\|Logs\)Directory\s*=\s*/ nextgroup=sdExecDirList
syn match sdExecKey contained /^\s*ConfigurationDirectory\s*=\s*/ nextgroup=sdExecConfDirList
syn match sdExecKey contained /^\s*\%(Runtime\|State\|Cache\|Logs\|Configuration\)DirectoryMode\s*=\s*/ nextgroup=sdOctal
syn match sdExecKey contained /^\s*RuntimeDirectoryPreserve\s*=\s*/ nextgroup=sdPreserveMode,sdBool
syn match sdExecKey contained /^\s*\%(State\|Cache\|Logs\)DirectoryAccounting\s*=\s*/ nextgroup=sdBool
syn match sdExecKey contained /^\s*\%(State\|Cache\|Logs\)DirectoryQuota\s*=\s*/ nextgroup=sdDatasize,sdPermyriad,sdQuotaOff
" --- User/group ---
syn match sdExecKey contained /^\s*\%(User\|Group\)\s*=\s*/ nextgroup=sdUser
syn match sdExecKey contained /^\s*SupplementaryGroups\s*=\s*/ nextgroup=sdUserList
syn match sdExecKey contained /^\s*\%(PAMName\|UtmpIdentifier\)\s*=\s*/ nextgroup=sdFormatted
syn match sdExecKey contained /^\s*UtmpMode\s*=\s*/ nextgroup=sdUtmpMode
syn match sdExecKey contained /^\s*SetLoginEnvironment\s*=\s*/ nextgroup=sdBool
" --- Scheduling ---
syn match sdExecKey contained /^\s*Nice\s*=\s*/ nextgroup=sdNice
syn match sdExecKey contained /^\s*OOMScoreAdjust\s*=\s*/ nextgroup=sdOOMScoreAdj
syn match sdExecKey contained /^\s*CoredumpFilter\s*=\s*/ nextgroup=sdCoredumpFilterList
syn match sdExecKey contained /^\s*TimerSlackNSec\s*=\s*/ nextgroup=sdDurationNSec
syn match sdExecKey contained /^\s*CPUSchedulingPriority\s*=\s*/ nextgroup=sdCPUSchedPrio
syn match sdExecKey contained /^\s*CPUSchedulingResetOnFork\s*=\s*/ nextgroup=sdBool
syn match sdExecKey contained /^\s*CPUSchedulingPolicy\s*=\s*/ nextgroup=sdCPUSchedPol
syn match sdExecKey contained /^\s*IOSchedulingClass\s*=\s*/ nextgroup=sdIOSchedClass
syn match sdExecKey contained /^\s*IOSchedulingPriority\s*=\s*/ nextgroup=sdIOSchedPrio
syn match sdExecKey contained /^\s*CPUAffinity\s*=\s*/ nextgroup=sdCPUSet,sdCPUAffinityNUMA,sdSpecifiers
syn match sdExecKey contained /^\s*NUMAPolicy\s*=\s*/ nextgroup=sdNUMAPolicy
syn match sdExecKey contained /^\s*NUMAMask\s*=\s*/ nextgroup=sdCPUSet,sdNUMAMaskAll,sdSpecifiers
" --- Resource limits ---
syn match sdExecKey contained /^\s*Limit\%(NOFILE\|NPROC\|LOCKS\|SIGPENDING\|RTPRIO\)\s*=\s*/ nextgroup=sdRlimit
syn match sdExecKey contained /^\s*Limit\%(FSIZE\|DATA\|STACK\|CORE\|RSS\|AS\|MEMLOCK\|MSGQUEUE\)\s*=\s*/ nextgroup=sdRlimitSize
syn match sdExecKey contained /^\s*Limit\%(CPU\|RTTIME\)\s*=\s*/ nextgroup=sdRlimitTime
syn match sdExecKey contained /^\s*LimitNICE\s*=\s*/ nextgroup=sdRlimitNice
" --- Sandboxing: bool ---
syn match sdExecKey contained /^\s*\%(DynamicUser\|RemoveIPC\|NoNewPrivileges\|RestrictRealtime\|RestrictSUIDSGID\|LockPersonality\|IgnoreSIGPIPE\|MemoryDenyWriteExecute\|RootEphemeral\|PrivateNetwork\|PrivateDevices\|PrivateIPC\|ProtectKernelTunables\|ProtectKernelModules\|ProtectKernelLogs\|ProtectClock\)\s*=\s*/ nextgroup=sdBool
" --- Sandboxing: tristate (accepts bool values) ---
syn match sdExecKey contained /^\s*\%(MountAPIVFS\|BindLogSockets\|PrivateMounts\|MemoryKSM\)\s*=\s*/ nextgroup=sdBool
" --- Sandboxing: enum (with bool fallback for yes/no) ---
syn match sdExecKey contained /^\s*ProtectSystem\s*=\s*/ nextgroup=sdProtectSystem,sdBool
syn match sdExecKey contained /^\s*ProtectHome\s*=\s*/ nextgroup=sdProtectHome,sdBool
syn match sdExecKey contained /^\s*ProtectControlGroups\s*=\s*/ nextgroup=sdProtectCG,sdBool
syn match sdExecKey contained /^\s*ProtectHostname\s*=\s*/ nextgroup=sdProtectHostname
syn match sdExecKey contained /^\s*PrivateTmp\s*=\s*/ nextgroup=sdPrivateTmp,sdBool
syn match sdExecKey contained /^\s*PrivateUsers\s*=\s*/ nextgroup=sdPrivateUsers,sdBool
syn match sdExecKey contained /^\s*\%(PrivatePIDs\|PrivateBPF\)\s*=\s*/ nextgroup=sdBool
" --- Sandboxing: pure enum ---
syn match sdExecKey contained /^\s*ProtectProc\s*=\s*/ nextgroup=sdProtectProc
syn match sdExecKey contained /^\s*ProcSubset\s*=\s*/ nextgroup=sdProcSubset
syn match sdExecKey contained /^\s*KeyringMode\s*=\s*/ nextgroup=sdKeyringMode
syn match sdExecKey contained /^\s*Personality\s*=\s*/ nextgroup=sdArch
syn match sdExecKey contained /^\s*MemoryTHP\s*=\s*/ nextgroup=sdMemoryTHP
" --- Sandboxing: paths ---
" 'ReadOnlyDirectories' et al. are obsolete versions of 'ReadOnlyPaths' et al.
syn match sdExecKey contained /^\s*\%(ReadWrite\|ReadOnly\|Inaccessible\)Directories\s*=\s*/ nextgroup=sdExecPathList
syn match sdExecKey contained /^\s*\%(ReadWrite\|ReadOnly\|Inaccessible\|Exec\|NoExec\)Paths\s*=\s*/ nextgroup=sdExecPathList
syn match sdExecKey contained /^\s*MountFlags\s*=\s*/ nextgroup=sdMountFlags
" --- Sandboxing: syscall/capabilities ---
syn match sdExecKey contained /^\s*\%(CapabilityBoundingSet\|AmbientCapabilities\)\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdCapNameList
syn match sdExecKey contained /^\s*SecureBits\s*=\s*/ nextgroup=sdSecureBitList
syn match sdExecKey contained /^\s*\%(SystemCallFilter\|SystemCallLog\)\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdSyscallList
syn match sdExecKey contained /^\s*SystemCallArchitectures\s*=\s*/ nextgroup=sdSyscallArchList
syn match sdExecKey contained /^\s*SystemCallErrorNumber\s*=\s*/ nextgroup=sdErrno,sdSyscallErrnoNum,sdSyscallKill,sdZeroErr
syn match sdExecKey contained /^\s*IOUringFilter\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdIOUringOpList
syn match sdExecKey contained /^\s*RestrictAddressFamilies\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdAddressFamilyNone,sdAddressFamilyList
syn match sdExecKey contained /^\s*RestrictNamespaces\s*=\s*/ nextgroup=sdNamespaceList,sdBool
syn match sdExecKey contained /^\s*RestrictNamespaces\s*=\s*\~\s*/ contains=sdInvertFlag nextgroup=sdNamespaceList
syn match sdExecKey contained /^\s*DelegateNamespaces\s*=\s*/ nextgroup=sdDelegateNamespaceList,sdBool
syn match sdExecKey contained /^\s*DelegateNamespaces\s*=\s*\~\s*/ contains=sdInvertFlag nextgroup=sdDelegateNamespaceList
syn match sdExecKey contained /^\s*RestrictFileSystems\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdFilesystemList
" --- Sandboxing: dash-flag keys (free-form string value) ---
syn match sdExecKey contained /^\s*SELinuxContext\s*=\s*-\=/ contains=sdDashFlag nextgroup=sdString
syn match sdExecKey contained /^\s*\%(AppArmorProfile\|SmackProcessLabel\)\s*=\s*-\=/ contains=sdDashFlag nextgroup=sdFormatted
" --- Sandboxing: BPF ---
syn match sdExecKey contained /^\s*BPFDelegateCommands\s*=\s*/ nextgroup=sdBPFAny,sdBPFCommandList
syn match sdExecKey contained /^\s*BPFDelegateMaps\s*=\s*/ nextgroup=sdBPFAny,sdBPFMapList
syn match sdExecKey contained /^\s*BPFDelegatePrograms\s*=\s*/ nextgroup=sdBPFAny,sdBPFProgList
syn match sdExecKey contained /^\s*BPFDelegateAttachments\s*=\s*/ nextgroup=sdBPFAny,sdBPFAttachList
" --- Stdio ---
syn match sdExecKey contained /^\s*StandardInput\s*=\s*/ nextgroup=sdStdin,sdStdioFile,sdStdioFD
syn match sdExecKey contained /^\s*Standard\%(Output\|Error\)\s*=\s*/ nextgroup=sdStdout,sdStdioFile,sdStdoutFile,sdStdioFD
syn match sdExecKey contained /^\s*StandardInputText\s*=\s*/ nextgroup=sdStdinText
syn match sdExecKey contained /^\s*StandardInputData\s*=\s*/ nextgroup=sdStdinData
" --- TTY ---
syn match sdExecKey contained /^\s*\%(TTYReset\|TTYVHangup\|TTYVTDisallocate\)\s*=\s*/ nextgroup=sdBool
syn match sdExecKey contained /^\s*\%(TTYRows\|TTYColumns\)\s*=\s*/ nextgroup=sdUInt
" --- Logging ---
syn match sdExecKey contained /^\s*SyslogIdentifier\s*=\s*/ nextgroup=sdFormatted
syn match sdExecKey contained /^\s*LogNamespace\s*=\s*/ nextgroup=sdLogNamespace
syn match sdExecKey contained /^\s*SyslogFacility\s*=\s*/ nextgroup=sdSyslogFacil
syn match sdExecKey contained /^\s*\%(SyslogLevel\|LogLevelMax\)\s*=\s*/ nextgroup=sdSyslogLevel
syn match sdExecKey contained /^\s*SyslogLevelPrefix\s*=\s*/ nextgroup=sdBool
syn match sdExecKey contained /^\s*LogRateLimitIntervalSec\s*=\s*/ nextgroup=sdDuration
syn match sdExecKey contained /^\s*LogRateLimitBurst\s*=\s*/ nextgroup=sdUInt
syn match sdExecKey contained /^\s*LogExtraFields\s*=\s*/ nextgroup=sdLogFields
syn match sdExecKey contained /^\s*LogFilterPatterns\s*=\s*\~\=/ contains=sdInvertFlag nextgroup=sdString
" --- Environment ---
syn match sdExecKey contained /^\s*Environment\s*=\s*/ nextgroup=sdEnvDefs
syn match sdExecKey contained /^\s*EnvironmentFile\s*=\s*-\=/ contains=sdDashFlag nextgroup=sdFilepathFmt
syn match sdExecKey contained /^\s*PassEnvironment\s*=\s*/ nextgroup=sdEnvNameList
syn match sdExecKey contained /^\s*UnsetEnvironment\s*=\s*/ nextgroup=sdEnvUnsetList
" --- Credentials ---
syn match sdExecKey contained /^\s*SetCredential\s*=\s*/ nextgroup=sdSetCredentialID
syn match sdExecKey contained /^\s*SetCredentialEncrypted\s*=\s*/ nextgroup=sdSetCredentialEncID
syn match sdExecKey contained /^\s*\%(LoadCredential\|LoadCredentialEncrypted\)\s*=\s*/ nextgroup=sdLoadCredentialID,sdCredentialName
syn match sdExecKey contained /^\s*ImportCredential\s*=\s*/ nextgroup=sdImportCredential
" --- Root image / mount / extension ---
syn match sdExecKey contained /^\s*RootHash\s*=\s*/ nextgroup=sdRootHash,sdFilepath
syn match sdExecKey contained /^\s*RootHashSignature\s*=\s*/ nextgroup=sdRootHashSig,sdFilepath
syn match sdExecKey contained /^\s*RootImageOptions\s*=\s*/ nextgroup=sdImageOptList
syn match sdExecKey contained /^\s*\%(RootImagePolicy\|MountImagePolicy\|ExtensionImagePolicy\)\s*=\s*/ nextgroup=@sdImagePolicy
syn match sdExecKey contained /^\s*MountImages\s*=\s*/ nextgroup=sdMountImageList
syn match sdExecKey contained /^\s*ExtensionImages\s*=\s*/ nextgroup=sdExtensionImageList
syn match sdExecKey contained /^\s*ExtensionDirectories\s*=\s*/ nextgroup=sdExecPathList
syn match sdExecKey contained /^\s*\%(BindPaths\|BindReadOnlyPaths\)\s*=\s*/ nextgroup=sdBindPathList
syn match sdExecKey contained /^\s*TemporaryFileSystem\s*=\s*/ nextgroup=sdTmpfsList
syn match sdExecKey contained /^\s*ExecSearchPath\s*=\s*/ nextgroup=sdColonPathList
" --- UMask ---
syn match sdExecKey contained /^\s*UMask\s*=\s*/ nextgroup=sdOctal
" --- Durations ---
syn match sdExecKey contained /^\s*TimeoutCleanSec\s*=\s*/ nextgroup=sdDuration
" --- Legacy (deprecated, accepted for compat) ---
syn match sdExecKey contained /^\s*Capabilities\s*=\s*/ nextgroup=sdString

" --- Exec context value types ---
" Source: src/core/load-fragment.c — config_parse_exec()
"   The command is either an absolute path, or a name to be looked up in the
"   search path. Several commands can be separated with a ';' as a separate word.
let s:abs = '\%(\/\|%[cCdDEfhIJLPrRsStTVyY]\)'
let s:end = '\%(\S\@!\|\\\n\)\@='
exe 'syn match sdExecFile   contained /\%("' .. s:abs .. '\=[^"/]\%([^"\\]\|\\.\)*"\|' .. "'" .. s:abs .. "\\=[^'/]\\%([^'\\\\]\\|\\\\.\\)*'\\|" .. s:abs .. '\S*\|[^;"' .. "'" .. '/[:space:]\\][^/[:space:]]*\|\\[^;[:space:]]\S*\)' .. s:end .. '/ contains=@sdFormat,sdEscape,sdEscapeErr nextgroup=sdExecArgs skipwhite'
syn region  sdExecArgs      contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdExecQuoted,sdExecSep,sdExecSepEsc,sdEnvArg,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdExecQuoted    contained start=/\%(\s\|=\)\@1<="/ skip=/\\\\\|\\"/ end=/"/ contains=sdEnvArg,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdExecQuoted    contained start=/\%(\s\|=\)\@1<='/ skip=/\\\\\|\\'/ end=/'/ contains=sdEnvArg,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn match   sdExecSep       contained /\s\@1<=;\%(\S\@!\|\\\n\)\@=/ nextgroup=sdExecSepFlag,sdExecFile skipwhite
syn match   sdExecSepEsc    contained /\s\@1<=\\;\%(\S\@!\|\\\n\)\@=/
syn match   sdExecSepFlag   contained /[-@:|+!]\+/ contains=sdExecFlag nextgroup=sdExecFile
" Source: src/basic/env-util.c — replace_env_argv()
syn match   sdEnvArg        contained /\$\$/
syn match   sdEnvArg        contained /\${\h\w*\%(:[-+][^}]*\)\=}/
syn match   sdEnvArg        contained /\%(\s\)\@1<=\$\h\w*\S\@!/

syn match   sdHomeDir       contained /\~\S\@!/

" SOURCE[:SYMLINK[:FLAGS]]
let s:dir = '\%([^[:space:]:/"' .. "'" .. '\\]\|\\\S\)\%([^[:space:]:"' .. "'" .. '\\]\|\\\S\)*'
exe 'syn match sdExecDir     contained /' .. s:dir .. '\%(:\%(' .. s:dir .. '\)\=\%(:\%(ro\)\=\)\=\)\=' .. s:end .. '/ contains=@sdFormat,sdExecDirFlag,sdColon,sdDotDotErr'
exe 'syn match sdExecConfDir contained /' .. s:dir .. '\%(::\%(ro\)\=\)\=' .. s:end .. '/ contains=@sdFormat,sdExecDirFlag,sdColon,sdDotDotErr'
syn match   sdExecDir       contained /"[^":/][^":]*"\S\@!/ contains=@sdFormat,sdDotDotErr
syn match   sdExecDir       contained /'[^':/][^':]*'\S\@!/ contains=@sdFormat,sdDotDotErr
syn match   sdExecDirFlag   contained /:[^:]*:\zsro\S\@!/
syn region  sdExecDirList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdExecDir,@sdList
syn region  sdExecConfDirList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdExecConfDir,@sdList

" absolute paths with optional '-' and '+' prefixes
let s:abspath = '\%("[-+]*' .. s:abs .. '\%([^"\\]\|\\.\)*"\|' .. "'[-+]*" .. s:abs .. "\\%([^'\\\\]\\|\\\\.\\)*'\\|" .. '-\=+\=' .. s:abs .. '\%([^[:space:]"' .. "'" .. '\\]\|\\\S\)*\)'
exe 'syn match sdExecPath    contained /' .. s:abspath .. s:end .. '/ contains=@sdFormat,sdPathFlag,sdDotDotErr'
syn match   sdPathFlag       contained /\%(^\|[[:space:]="']\)\@1<=[-+]\+/
syn region  sdExecPathList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdExecPath,@sdList

" compound values: colon-separated absolute paths and options
let s:abspart = s:abs .. '\%([^[:space:]:"' .. "'" .. '\\]\|\\\S\)*'
exe 'syn match sdBindPath    contained /-\=' .. s:abspart .. '\%(:' .. s:abspart .. '\%(:\%(\%(no\)\=rbind\)\=\)\=\)\=' .. s:end .. '/ contains=@sdFormat,sdPathFlag,sdBindFlag,sdColon,sdDotDotErr'
exe 'syn match sdBindPath    contained /"-\=' .. s:abs .. '[^":]*\%(:' .. s:abs .. '[^":]*\%(:\%(\%(no\)\=rbind\)\=\)\=\)\="' .. s:end .. '/ contains=@sdFormat,sdPathFlag,sdBindFlag,sdColon,sdDotDotErr'
syn match   sdBindFlag       contained /:[^:]*:\zs\%(no\)\=rbind\%("\|\_s\)\@=/
syn region  sdBindPathList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBindPath,@sdList
exe 'syn match sdTmpfs       contained /' .. s:abspart .. '\%(:\S*\)\=' .. s:end .. '/ contains=@sdFormat,sdColon,sdDotDotErr'
syn region  sdTmpfsList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdTmpfs,@sdList
" Source: src/shared/gpt.c — partition_designator_table[]
let s:partition = '\%(root\%(-verity\%(-sig\)\=\)\=\|usr\%(-verity\%(-sig\)\=\)\=\|home\|srv\|esp\|xbootldr\|swap\|tmp\|var\)'
let s:mountopts = '\%(\%(:' .. s:partition .. ':[^:[:space:]]*\)\+\|:[^:[:space:]]*\)\='
exe 'syn match sdMountImage  contained /-\=' .. s:abspart .. ':' .. s:abspart .. s:mountopts .. s:end .. '/ contains=@sdFormat,sdPathFlag,sdColon,sdImagePartition,sdDotDotErr'
syn region  sdMountImageList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdMountImage,@sdList
exe 'syn match sdExtensionImage  contained /-\=' .. s:abspart .. s:mountopts .. s:end .. '/ contains=@sdFormat,sdPathFlag,sdColon,sdImagePartition,sdDotDotErr'
syn region  sdExtensionImageList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdExtensionImage,@sdList
exe 'syn match sdImageOpt    contained /\%(\%(' .. s:partition .. '\)\=:\)\=[^:[:space:]]*' .. s:end .. '/ contains=@sdFormat,sdColon,sdImagePartition'
syn region  sdImageOptList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdImageOpt,@sdList
exe 'syn match sdImagePartition contained /\%(^\|[:=[:space:]]\)\@1<=' .. s:partition .. ':\@=/'
syn match   sdRootHash       contained /\%(\x\x\)\{16,}\S\@!/
syn match   sdRootHashSig    contained /base64:[A-Za-z0-9+/[:space:]]\+=\{,2}\S\@!/
" ExecSearchPath=: colon-separated list of absolute paths
syn match   sdColonPathErr   contained /[^:[:space:]\\]\+/
exe 'syn match sdColonPath   contained /' .. s:abs .. '\%([^:\\]\|\\\n\@!\)*/ contains=@sdFormat,sdDotDotErr'
syn region  sdColonPathList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdColonPathErr,sdColonPath,sdColon,@sdCont

" credentials, see also sdCredentialName
syn match   sdSetCredentialID    contained /[^:/]\+:/ contains=@sdFormat,sdColon nextgroup=sdCredentialText
syn match   sdSetCredentialEncID contained /[^:/]\+:/ contains=@sdFormat,sdColon nextgroup=sdCredentialData
syn region  sdCredentialText contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEscape,sdEscapeErr,@sdCont
syn region  sdCredentialData contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBase64,@sdList
syn match   sdLoadCredentialID   contained /[^:/]\+:/ contains=@sdFormat,sdColon nextgroup=sdFilepathFmt,sdCredentialName
syn match   sdImportCredential   contained /\%([^:/*?[\]]\+\*\=\|\*\)\%(:[^:/]*\)\=\S\@!/ contains=@sdFormat,sdColon

" Source: src/basic/syslog-util.c — log_namespace_name_valid()
syn match   sdLogNamespace  contained /\%([A-Za-z0-9@:_.-]\|%\a\)\+\S\@!/ contains=@sdFormat
syn match   sdLogField      contained /[A-Z][A-Z0-9_]*=/he=e-1 nextgroup=sdEnvVal
syn region  sdLogFieldQuoted contained start=/"\ze[A-Z][A-Z0-9_]*=/ skip=/\\\\\|\\"/ end=/"/ contains=sdEnvQuotedDef,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdLogFieldQuoted contained start=/'\ze[A-Z][A-Z0-9_]*=/ skip=/\\\\\|\\'/ end=/'/ contains=sdEnvQuotedDef,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdLogFields     contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdLogField,sdLogFieldQuoted,@sdList
" both names and assignments
syn region  sdEnvUnsetList  contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdEnvName,sdEnvDef,sdEnvQuoted,@sdList

" Source: src/core/execute.c — exec_input_table[]
syn keyword sdStdin         contained null tty tty-force tty-fail tty-graceful socket data broker broker-log
" Source: src/core/execute.c — exec_output_table[]
"   'syslog' is an obsolete alias of 'journal'
syn keyword sdStdout        contained inherit null tty socket broker broker-log
syn match   sdStdout        contained /\%(syslog\|kmsg\|journal\)\%(+console\)\=\S\@!/
syn match   sdStdioFD       contained /fd\%(:[^:[:space:]]*\)\=\S\@!/ contains=@sdFormat
syn match   sdStdioFile     contained /file:/ nextgroup=sdFilepathFmt
syn match   sdStdoutFile    contained /\%(append\|truncate\):/ nextgroup=sdFilepathFmt
syn region  sdStdinText     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdStdinData     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBase64,@sdList

" Source: src/shared/ioprio-util.c — ioprio_class_table[]
syn keyword sdIOSchedClass  contained none realtime best-effort idle
syn match   sdIOSchedClass  contained /+\=0*[0-7]\S\@!/
syn match   sdIOSchedPrio   contained /+\=0*[0-7]\S\@!/
" Source: src/basic/process-util.c — sched_policy_table[]
syn keyword sdCPUSchedPol   contained other batch idle fifo ext rr
syn match   sdCPUSchedPol   contained /+\=0*[0-7]\S\@!/
syn match   sdCPUSchedPrio  contained /+\=0*\%([1-9]\=\d\)\S\@!/
syn match   sdNice          contained /+\=0*1\=\d\S\@!/
syn match   sdNice          contained /-0*\%(1\=\d\|20\)\S\@!/
" Source: src/basic/mountpoint-util.c — mount_propagation_flag_from_string()
syn keyword sdMountFlags    contained shared slave private
" Source: src/shared/coredump-util.c — coredump_filter_table[], coredump_filter_mask_from_string()
syn keyword sdCoredumpFilter contained default all private-anonymous shared-anonymous private-file-backed shared-file-backed elf-headers private-huge shared-huge private-dax shared-dax
syn match   sdCoredumpFilter contained /+\=\%(0[xX]\)\=0*\x\{1,16}\S\@!/
syn region  sdCoredumpFilterList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdCoredumpFilter,@sdList

" Source: src/core/execute.c — exec_utmp_mode_table[]
syn keyword sdUtmpMode      contained init login user
syn keyword sdCPUAffinityNUMA contained numa
syn keyword sdQuotaOff      contained off


" see io_uring_enter(2)
" Source: src/shared/io-uring-filter.c — io_uring_op_table[]
syn keyword sdIOUringOp       contained nop readv writev fsync read_fixed write_fixed poll_add poll_remove sync_file_range sendmsg recvmsg timeout timeout_remove accept async_cancel link_timeout connect fallocate openat close files_update statx read write fadvise madvise send recv openat2 epoll_ctl splice provide_buffers remove_buffers tee shutdown renameat unlinkat mkdirat symlinkat linkat msg_ring fsetxattr setxattr fgetxattr getxattr socket uring_cmd send_zc sendmsg_zc read_multishot waitid futex_wait futex_wake futex_waitv fixed_fd_install ftruncate bind listen recv_zc epoll_wait readv_fixed writev_fixed pipe nop128 uring_cmd128
syn region  sdIOUringOpList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIOUringOp,sdComma,@sdList

" see systemd.exec(5), RestrictFileSystems=
"   - groups are generated with `systemd-analyze filesystems`
"   - names are dependent on the kernel, hence they are not validated
syn keyword sdFilesystemGroup contained @basic-api @anonymous @application @auxiliary-api @common-block @historical-block @network @privileged-api @security @temporary @known
syn match   sdFilesystemName  contained /[A-Za-z0-9_.-]\+[^[:space:],]\@!/
syn region  sdFilesystemList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdFilesystemGroup,sdFilesystemName,sdComma,@sdList

" --- Exec context enum types ---
" Source: src/core/namespace.c — protect_system_table[]
syn keyword sdProtectSystem   contained full strict
" Source: src/core/namespace.c — protect_home_table[]
syn keyword sdProtectHome     contained read-only tmpfs
" Source: src/core/namespace.c — protect_proc_table[]
syn keyword sdProtectProc     contained default noaccess invisible ptraceable
" Source: src/core/namespace.c — proc_subset_table[]
syn keyword sdProcSubset      contained all pid
" Source: src/core/execute.c — exec_keyring_mode_table[]
syn keyword sdKeyringMode     contained inherit private shared
" Source: src/core/execute.c — exec_preserve_mode_table[]
syn keyword sdPreserveMode    contained restart on-success
" Source: src/core/namespace.c — protect_hostname_table[] (with boolean);
"   the value may be followed by an optional ':HOSTNAME' suffix
syn case ignore
syn keyword sdProtectHostname contained nextgroup=sdHostnameSuffix 1 yes y true t on
syn keyword sdProtectHostname contained 0 no n false f off
syn case match
syn keyword sdProtectHostname contained nextgroup=sdHostnameSuffix private
syn match   sdHostnameSuffix  contained /:\S\+/ contains=sdColon,@sdFormat
" Source: src/core/namespace.c — protect_control_groups_table[]
syn keyword sdProtectCG       contained private strict
" Source: src/core/namespace.c — private_tmp_table[]
syn keyword sdPrivateTmp      contained connected disconnected
" Source: src/core/namespace.c — private_users_table[]
syn keyword sdPrivateUsers    contained self identity full managed
" Source: src/core/execute.c — exec_memory_thp_table[]
syn keyword sdMemoryTHP       contained inherit disable madvise system
" Source: src/basic/namespace-util.c — namespace_info[]
syn keyword sdNamespace       contained cgroup ipc net mnt pid uts time
syn keyword sdUserNamespace   contained user
syn region  sdNamespaceList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNamespace,sdUserNamespace,@sdList
syn region  sdDelegateNamespaceList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNamespace,@sdList

" --- BPF token delegation ---
" The names are generated from the kernel headers, hence only the prefixes are validated
" Source: src/core/generate-bpf-delegate-configs.py
syn keyword sdBPFAny          contained any
syn match   sdBPFName         contained /BPF[A-Z]\w*[^[:space:],]\@!/
syn match   sdBPFMap          contained /BPFMapType\w\+[^[:space:],]\@!/
syn match   sdBPFProg         contained /BPFProgType\w\+[^[:space:],]\@!/
syn region  sdBPFCommandList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBPFName,sdComma,@sdList
syn region  sdBPFMapList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBPFMap,sdComma,@sdList
syn region  sdBPFProgList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBPFProg,sdComma,@sdList
syn region  sdBPFAttachList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBPFName,sdComma,@sdList

" === 3. Kill context keys and value types ===
" (for [Service|Socket|Mount|Swap|Scope])
" see systemd.kill(5)

syn match sdKillKey  contained /^\s*\%(KillSignal\|RestartKillSignal\|FinalKillSignal\|WatchdogSignal\)\s*=\s*/ nextgroup=sdSignalName
syn match sdKillKey  contained /^\s*KillMode\s*=\s*/ nextgroup=sdKillMode
syn match sdKillKey  contained /^\s*\%(SendSIGKILL\|SendSIGHUP\)\s*=\s*/ nextgroup=sdBool

" --- Kill context value types ---
" Source: src/core/kill.c — kill_mode_table[]
syn keyword sdKillMode contained control-group process mixed none

" === 4. Resource control (cgroup) context keys and value types ===
" (for [Service|Socket|Mount|Swap|Slice|Scope])
" see systemd.resource-control(5)

syn match sdResCtlKey contained /^\s*Slice\s*=\s*/ nextgroup=sdSliceName
" --- CPU ---
syn match sdResCtlKey contained /^\s*\%(CPUWeight\|StartupCPUWeight\)\s*=\s*/ nextgroup=sdWeight,sdCPUWeight
syn match sdResCtlKey contained /^\s*CPUQuota\s*=\s*/ nextgroup=sdPermyriadAny
syn match sdResCtlKey contained /^\s*CPUQuotaPeriodSec\s*=\s*/ nextgroup=sdDuration
syn match sdResCtlKey contained /^\s*\%(AllowedCPUs\|StartupAllowedCPUs\|AllowedMemoryNodes\|StartupAllowedMemoryNodes\)\s*=\s*/ nextgroup=sdCPUSet,sdSpecifiers
syn match sdResCtlKey contained /^\s*CPUSetPartition\s*=\s*/ nextgroup=sdCPUSetPartition
" --- Memory ---
syn match sdResCtlKey contained /^\s*\%(MemoryMin\|\%(Startup\)\=Memory\%(Low\|SwapMax\|ZSwapMax\)\)\s*=\s*/ nextgroup=sdDatasize,sdPermyriad,sdInfinity
syn match sdResCtlKey contained /^\s*\%(Startup\)\=Memory\%(High\|Max\)\s*=\s*/ nextgroup=sdDatasize,sdPermyriad,sdInfinity,sdZeroErr
syn match sdResCtlKey contained /^\s*MemoryZSwapWriteback\s*=\s*/ nextgroup=sdBool
" --- IO ---
syn match sdResCtlKey contained /^\s*\%(IOWeight\|StartupIOWeight\)\s*=\s*/ nextgroup=sdWeight
syn match sdResCtlKey contained /^\s*IODeviceWeight\s*=\s*/ nextgroup=sdDeviceWeight
syn match sdResCtlKey contained /^\s*\%(IOReadBandwidthMax\|IOWriteBandwidthMax\|IOReadIOPSMax\|IOWriteIOPSMax\)\s*=\s*/ nextgroup=sdIOLimit
syn match sdResCtlKey contained /^\s*IODeviceLatencyTargetSec\s*=\s*/ nextgroup=sdDeviceLatency
" --- Tasks ---
syn match sdResCtlKey contained /^\s*TasksMax\s*=\s*/ nextgroup=sdUInt,sdPermyriad,sdInfinity,sdZeroErr
" --- Device ---
syn match sdResCtlKey contained /^\s*DeviceAllow\s*=\s*/ nextgroup=sdDevAllow
syn match sdResCtlKey contained /^\s*DevicePolicy\s*=\s*/ nextgroup=sdDevPolicy
" --- Delegate ---
syn match sdResCtlKey contained /^\s*Delegate\s*=\s*/ nextgroup=sdControllerList,sdBool
syn match sdResCtlKey contained /^\s*DelegateSubgroup\s*=\s*/ nextgroup=sdFilename
syn match sdResCtlKey contained /^\s*DisableControllers\s*=\s*/ nextgroup=sdControllerList
" --- Accounting (bool) ---
syn match sdResCtlKey contained /^\s*\%(MemoryAccounting\|IOAccounting\|TasksAccounting\|IPAccounting\|CoredumpReceive\)\s*=\s*/ nextgroup=sdBool
" --- IP filtering ---
syn match sdResCtlKey contained /^\s*\%(IPAddressAllow\|IPAddressDeny\)\s*=\s*/ nextgroup=sdIPFilterList
syn match sdResCtlKey contained /^\s*\%(IPIngressFilterPath\|IPEgressFilterPath\)\s*=\s*/ nextgroup=sdFilepathFmt
" --- Managed OOM ---
syn match sdResCtlKey contained /^\s*\%(ManagedOOMSwap\|ManagedOOMMemoryPressure\)\s*=\s*/ nextgroup=sdManagedOOMMode
syn match sdResCtlKey contained /^\s*ManagedOOMMemoryPressureLimit\s*=\s*/ nextgroup=sdPermyriad
syn match sdResCtlKey contained /^\s*ManagedOOMMemoryPressureDurationSec\s*=\s*/ nextgroup=sdDuration,sdOOMDurationErr
" at least 1s, only the most obvious errors are detected
syn match sdOOMDurationErr contained /\%(0\+\|infinity\)\S\@!/
syn match sdResCtlKey contained /^\s*ManagedOOMPreference\s*=\s*/ nextgroup=sdManagedOOMPref
syn match sdResCtlKey contained /^\s*OOMRules\s*=\s*/ nextgroup=sdOOMRuleList
" --- Pressure ---
syn match sdResCtlKey contained /^\s*\%(CPU\|IO\|Memory\)PressureWatch\s*=\s*/ nextgroup=sdPressureWatch,sdBool
syn match sdResCtlKey contained /^\s*\%(CPU\|IO\|Memory\)PressureThresholdSec\s*=\s*/ nextgroup=sdDuration
" --- BPF / network ---
syn match sdResCtlKey contained /^\s*BPFProgram\s*=\s*/ nextgroup=sdBPFAttachType
syn match sdResCtlKey contained /^\s*\%(SocketBindAllow\|SocketBindDeny\)\s*=\s*/ nextgroup=sdSocketBind
syn match sdResCtlKey contained /^\s*RestrictNetworkInterfaces\s*=\s*\~\=\s*/ contains=sdInvertFlag nextgroup=sdIfnameList
syn match sdResCtlKey contained /^\s*BindNetworkInterface\s*=\s*/ nextgroup=sdIfnameAlt,sdSpecifiers
syn match sdResCtlKey contained /^\s*NFTSet\s*=\s*/ nextgroup=sdNFTSetList
" --- Legacy (deprecated, accepted for compat) ---
syn match sdResCtlKey contained /^\s*\%(CPUAccounting\|BlockIOAccounting\|CPUShares\|StartupCPUShares\|BlockIOWeight\|StartupBlockIOWeight\|BlockIODeviceWeight\|BlockIOReadBandwidth\|BlockIOWriteBandwidth\|MemoryLimit\|NetClass\|DefaultMemoryMin\|DefaultMemoryLow\|DefaultStartupMemoryLow\)\s*=\s*/ nextgroup=sdString

" --- Resource control value types ---
exe 'syn match sdSliceName  contained /\%([A-Za-z0-9:_.\\-]\|%\a\)\+\.slice' .. s:end .. '/ contains=@sdFormat'
syn match   sdSliceName     contained /\S*%[a-zA-Z]\S*/ contains=@sdFormat
" Source: src/core/load-fragment.c — config_parse_device_allow()
syn match   sdDevAllow      contained /\%(\/dev\/\|\/run\/systemd\/inaccessible\/\|%\a\|char-\|block-\)\S*/ contains=@sdFormat nextgroup=sdDevAllowPerm skipwhite
syn match   sdDevAllowPerm  contained /[rwm]\+\S\@!/
" Source: src/core/cgroup.c — cgroup_device_policy_table[]
syn keyword sdDevPolicy     contained strict closed auto
" Source: src/shared/cgroup-setup.c — cg_weight_parse(), cg_cpu_weight_parse()
syn match   sdWeight        contained /+\=0*\%(10000\|[1-9]\d\{,3}\)\S\@!/
syn keyword sdCPUWeight     contained idle
" Source: src/core/cgroup.c — cpuset_partition_table[]
syn keyword sdCPUSetPartition contained member root isolated
" Source: src/basic/cgroup-util.c — cgroup_controller_table[]
syn keyword sdControllerName contained cpu cpuacct cpuset io blkio memory devices pids bpf-firewall bpf-devices bpf-foreign bpf-socket-bind bpf-restrict-network-interfaces bpf-bind-network-interface
syn region  sdControllerList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdControllerName,@sdList
" Source: src/shared/in-addr-prefix-util.c — config_parse_in_addr_prefixes()
syn keyword sdIPFilterName  contained any localhost link-local multicast
syn region  sdIPFilterList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIPFilterName,@sdIPAddress,@sdIPPrefix,@sdList
syn match   sdOOMRule       contained /[^/[:space:]\\"'?*[]\+\S\@!/
syn region  sdOOMRuleList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdOOMRule,@sdList
" Source: src/shared/bpf-program.c — bpf_cgroup_attach_type_table[]
syn match   sdBPFAttachType contained /\%(ingress\|egress\|sock_create\|sock_ops\|device\|bind[46]\|connect[46]\|post_bind[46]\|sendmsg[46]\|recvmsg[46]\|sysctl\|[gs]etsockopt\):/ contains=sdColon nextgroup=sdFilepathFmt
let s:port = '+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)'
" [ipv4:|ipv6:][tcp:|udp:](PORT[-PORT]|any)
" Source: src/shared/parse-helpers.c — parse_socket_bind_item()
exe 'syn match sdSocketBind contained /\%(ipv[46]\S\@!\|\%(ipv[46]:\)\=\%(tcp\|udp\)\S\@!\|\%(ipv[46]:\)\=\%(\%(tcp\|udp\):\)\=\%(' .. s:port .. '\%(-' .. s:port .. '\)\=\|0\%(-' .. s:port .. '\)\=\|any\)\S\@!\)/ contains=sdColon'
exe 'syn match sdIfnameItem contained /\%(\%(+\=\d\+\|0[xXbBoO]\x\+\|all\|default\|\.\.\=\)[^[:space:],]\@!\)\@![!-$&-+.0-9;-~-]\+[^[:space:],]\@!/'
syn region  sdIfnameList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIfnameItem,sdComma,@sdList
" SOURCE:FAMILY:TABLE:SET
" Source: src/shared/firewall-util.c — config_parse_nft_set()
syn match   sdNFTSet        contained /\%(cgroup\|user\|group\):\%(arp\|bridge\|inet\|ip\|ip6\|netdev\):\a[A-Za-z0-9/\\_.]*:\a[A-Za-z0-9/\\_.]*\S\@!/ contains=sdColon
syn region  sdNFTSetList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNFTSet,@sdList

" --- Resource control enum types ---
" Source: src/basic/cgroup-util.c — managed_oom_mode_table[]
syn keyword sdManagedOOMMode  contained auto kill
" Source: src/basic/cgroup-util.c — managed_oom_preference_table[]
syn keyword sdManagedOOMPref  contained none avoid omit
" --- Resource control compound types ---
" Source: src/core/load-fragment.c — config_parse_io_device_weight()
syn match   sdDeviceWeight    contained /[/%]\S*\s\+/ contains=@sdFormat nextgroup=sdWeight
" Source: src/core/load-fragment.c — config_parse_io_device_latency()
syn match   sdDeviceLatency   contained /[/%]\S*\s\+/ contains=@sdFormat nextgroup=sdDuration
" Source: src/core/load-fragment.c — config_parse_io_limit()
syn match   sdIOLimit         contained /[/%]\S*\s\+/ contains=@sdFormat nextgroup=sdDatasize,sdInfinity


" === 5. Section blocks and section-specific keys ===

" --- [Unit] ---
" see systemd.unit(5)
syn region sdUnitBlock matchgroup=sdHeader start=/^\s*\[Unit\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdUnitKey,@sdLine
syn match sdUnitKey contained /^\s*Description\s*=\s*/ nextgroup=sdDescription
syn match sdUnitKey contained /^\s*Documentation\s*=\s*/ nextgroup=sdDocUriList
syn match sdUnitKey contained /^\s*SourcePath\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdUnitKey contained /^\s*Tags\s*=\s*/ nextgroup=sdTagList
syn match sdUnitKey contained /^\s*\%(Requires\|RequiresOverridable\|Requisite\|RequisiteOverridable\|Wants\|Binds\=To\|PartOf\|Upholds\|Conflicts\|Before\|After\|OnSuccess\|OnFailure\|Propagates\=ReloadTo\|ReloadPropagatedFrom\|PropagateReloadFrom\|PropagatesStopTo\|StopPropagatedFrom\|JoinsNamespaceOf\)\s*=\s*/ nextgroup=sdUnitList
syn match sdUnitKey contained /^\s*\%(OnFailureIsolate\|IgnoreOnIsolate\|StopWhenUnneeded\|RefuseManualStart\|RefuseManualStop\|AllowIsolate\|DefaultDependencies\|SurviveFinalKillSignal\)\s*=\s*/ nextgroup=sdBool
syn match sdUnitKey contained /^\s*\%(OnSuccess\|OnFailure\)JobMode\s*=\s*/ nextgroup=sdJobMode
syn match sdUnitKey contained /^\s*\%(StartLimitInterval\|StartLimitIntervalSec\|JobTimeoutSec\|JobRunningTimeoutSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdUnitKey contained /^\s*\%(StartLimitAction\|JobTimeoutAction\)\s*=\s*/ nextgroup=sdEmergencyAction
syn match sdUnitKey contained /^\s*StartLimitBurst\s*=\s*/ nextgroup=sdUInt
syn match sdUnitKey contained /^\s*\%(FailureAction\|SuccessAction\)\s*=\s*/ nextgroup=sdEmergencyAction
syn match sdUnitKey contained /^\s*\%(FailureAction\|SuccessAction\)ExitStatus\s*=\s*/ nextgroup=sdByteVal
syn match sdUnitKey contained /^\s*\%(RebootArgument\|JobTimeoutRebootArgument\)\s*=\s*/ nextgroup=sdFormatted
syn match sdUnitKey contained /^\s*\%(Requires\|Wants\)MountsFor\s*=\s*/ nextgroup=sdFileList
syn match sdUnitKey contained /^\s*CollectMode\s*=\s*/ nextgroup=sdCollectMode
" Legacy (deprecated, accepted for compat)
syn match sdUnitKey contained /^\s*IgnoreOnSnapshot\s*=\s*/ nextgroup=sdString
" ConditionXXX/AssertXXX.
" Flags: '|' (trigger) and '!' (negate) appear between '=' and the value.
" condition_path types take a path value:
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)\%(PathExists\|PathExistsGlob\|PathIsDirectory\|PathIsMountPoint\|PathIsReadWrite\|PathIsSymbolicLink\|PathIsEncrypted\|PathIsSocket\|DirectoryNotEmpty\|FileNotEmpty\|FileIsExecutable\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFilepathFmt
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)NeedsUpdate\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondUpdateDir,sdSpecifiers
" condition_string types with specific value groups:
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Architecture\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdArch,sdArchNative,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Virtualization\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdVirtType,sdVirtClass,sdBool,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Security\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdSecurityType,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Capability\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCapName,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)User\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdUser,sdUserGroup
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Group\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdUser
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)ControlGroupController\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCgroupVer,sdControllerList,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)\%(ACPower\|FirstBoot\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdBool,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(\%(Condition\|Assert\)\%(KernelVersion\|Version\)\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=@sdVersion
syn match sdUnitKey contained /^\s*ConditionFirmware\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFirmware,sdFirmwareArg,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Credential\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCredentialName
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Memory\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondMemoryOp,sdDatasize,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)CPUs\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondCPUsOp,sdUInt,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)OSRelease\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondOSRelease
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)\%(MemoryPressure\|CPUPressure\|IOPressure\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondPressure,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Fraction\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondFractionTag,sdPermyriad,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)Environment\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondEnvironment,sdSpecifiers
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)\%(CPUFeature\|KernelModuleLoaded\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondWord,sdSpecifiers
" condition_string types with free-form values (no specific value group):
syn match sdUnitKey contained /^\s*\%(Condition\|Assert\)\%(KernelCommandLine\|Host\|MachineTag\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFormatted

" --- [Unit] value types ---
syn region  sdDescription     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdFormat,@sdCont,@Spell
" Source: src/shared/condition.c — condition_test_control_group_controller()
syn keyword sdCgroupVer       contained v1 v2
syn match   sdCondUpdateDir   contained /\/\%(etc\|var\)\/\=\S\@!/
syn keyword sdUserGroup       contained @system
syn match   sdCondWord        contained /[A-Za-z0-9_.-]\+\S\@!/
syn match   sdCondEnvironment contained /\h\w*\%(=.*\)\=$/
let s:op = '\%(<>\|[<>]=\=\|==\=\|!=\)'
exe 'syn match sdCondMemoryOp contained /' .. s:op .. '\s*/ contains=sdCompareOp nextgroup=sdDatasize'
exe 'syn match sdCondCPUsOp  contained /' .. s:op .. '\s*/ contains=sdCompareOp nextgroup=sdUInt'
" Source: src/shared/condition.c — condition_test_psi()
syn match   sdCondPressure    contained /\%([A-Za-z0-9:_.\\-]\+\.slice:\)\=\%(100\|\d\{1,2}\)\%(\.\d\{1,2}\)\=%\%(\/\s*\%(10sec\|1min\|5min\)\)\=\S\@!/
" Repeat the definition from systemdcommon.vim, so that it takes precedence over
" the value types defined in this file up to here.
syn region  sdSpecifiers      contained start=/\ze\S\=.*%\a/ skip=/\\$/ end=/$/ contains=@sdFormat,@sdCont
" Source: src/shared/condition.c — condition_test_fraction()
" Source: src/basic/unit-def.c — job_mode_table[]
syn keyword sdJobMode         contained fail lenient replace replace-irreversibly isolate flush ignore-dependencies ignore-requirements triggering restart-dependencies
" Source: src/core/unit.c — collect_mode_table[]
syn keyword sdCollectMode     contained inactive inactive-or-failed

" --- [Install] ---
" see systemd.unit(5)
" Source: src/shared/install.c — unit_file_load()
syn region sdInstallBlock matchgroup=sdHeader start=/^\s*\[Install\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdInstallKey,@sdLine
syn match sdInstallKey contained /^\s*\%(WantedBy\|RequiredBy\|UpheldBy\|Alias\|Also\)\s*=\s*/ nextgroup=sdUnitList
syn match sdInstallKey contained /^\s*DefaultInstance\s*=\s*/ nextgroup=sdInstance
" sdInstance: valid instance names are [A-Za-z0-9@:._\\-]+
syn match sdInstance   contained /\%([A-Za-z0-9@:._\\-]\|%[%A-Za-z]\)\+\S\@!/ contains=@sdFormat

" --- [Service] ---
syn region sdServiceBlock matchgroup=sdHeader start=/^\s*\[Service\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdServiceKey,sdExecKey,sdKillKey,sdResCtlKey,@sdLine
syn match sdServiceKey contained /^\s*Type\s*=\s*/ nextgroup=sdServiceType
syn match sdServiceKey contained /^\s*ExitType\s*=\s*/ nextgroup=sdExitType
syn match sdServiceKey contained /^\s*Restart\s*=\s*/ nextgroup=sdRestartType
syn match sdServiceKey contained /^\s*RestartMode\s*=\s*/ nextgroup=sdRestartMode
syn match sdServiceKey contained /^\s*\%(RemainAfterExit\|GuessMainPID\|PermissionsStartOnly\|RootDirectoryStartOnly\|NonBlocking\)\s*=\s*/ nextgroup=sdBool
syn match sdServiceKey contained /^\s*PIDFile\s*=\s*/ nextgroup=sdPIDFile
syn match sdServiceKey contained /^\s*BusName\s*=\s*/ nextgroup=sdBusName,sdSpecifiers
syn match sdServiceKey contained /^\s*NotifyAccess\s*=\s*/ nextgroup=sdNotifyType
syn match sdServiceKey contained /^\s*Sockets\s*=\s*/ nextgroup=sdSocketUnitList
syn match sdServiceKey contained /^\s*\%(RestartSec\|RestartMaxDelaySec\|RestartRandomizedDelaySec\|WatchdogSec\|RuntimeMaxSec\|RuntimeRandomizedExtraSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdServiceKey contained /^\s*Timeout\%(Sec\|StartSec\|StopSec\|AbortSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdServiceKey contained /^\s*\%(TimeoutStartFailureMode\|TimeoutStopFailureMode\)\s*=\s*/ nextgroup=sdTimeoutMode
syn match sdServiceKey contained /^\s*\%(RestartSteps\|FileDescriptorStoreMax\|StartLimitBurst\)\s*=\s*/ nextgroup=sdUInt
syn match sdServiceKey contained /^\s*FileDescriptorStorePreserve\s*=\s*/ nextgroup=sdPreserveMode,sdBool
syn match sdServiceKey contained /^\s*LUOSession\s*=\s*/ nextgroup=sdLUOSessionList
syn match sdServiceKey contained /^\s*\%(RestartPrevent\|RestartForce\|Success\)ExitStatus\s*=\s*/ nextgroup=sdExitStatusList
syn match sdServiceKey contained /^\s*OOMPolicy\s*=\s*/ nextgroup=sdOOMPolicy
syn match sdServiceKey contained /^\s*OpenFile\s*=\s*/ nextgroup=sdOpenFile
syn match sdServiceKey contained /^\s*ReloadSignal\s*=\s*/ nextgroup=sdSignalName
syn match sdServiceKey contained /^\s*RefreshOnReload\s*=\s*/ nextgroup=sdRefreshOnReloadList,sdBool
syn match sdServiceKey contained /^\s*RefreshOnReload\s*=\s*\~\s*/ contains=sdInvertFlag nextgroup=sdRefreshOnReloadList
syn match sdServiceKey contained /^\s*\%(USBFunctionDescriptors\|USBFunctionStrings\)\s*=\s*/ nextgroup=sdFilepathFmt
" Legacy compat keys (these moved to [Unit] but are still accepted in [Service])
syn match sdServiceKey contained /^\s*StartLimitInterval\s*=\s*/ nextgroup=sdDuration
syn match sdServiceKey contained /^\s*\%(StartLimitAction\|FailureAction\)\s*=\s*/ nextgroup=sdEmergencyAction
syn match sdServiceKey contained /^\s*RebootArgument\s*=\s*/ nextgroup=sdFormatted
" Legacy (deprecated, accepted for compat)
syn match sdServiceKey contained /^\s*\%(SysVStartPriority\|BusPolicy\)\s*=\s*/ nextgroup=sdString

" --- [Service] value types ---
" Source: src/core/service.c — service_type_table[]
syn keyword sdServiceType  contained simple exec forking dbus oneshot notify notify-reload idle
" Source: src/core/service.c — service_restart_table[]
syn keyword sdRestartType  contained no on-success on-failure on-abnormal on-watchdog on-abort always
" Source: src/basic/unit-def.c — notify_access_table[]
syn keyword sdNotifyType   contained none all main exec
" Source: src/core/service.c — service_exit_type_table[]
syn keyword sdExitType     contained main cgroup
" Source: src/core/service.c — service_restart_mode_table[]
syn keyword sdRestartMode  contained normal direct debug
" Source: src/core/service.c — service_timeout_failure_mode_table[]
syn keyword sdTimeoutMode  contained terminate abort kill
" Source: src/core/service.c — service_refresh_on_reload_flag_table[]
syn keyword sdRefreshOnReload contained extensions credentials
syn region  sdRefreshOnReloadList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdRefreshOnReload,@sdList
" see systemd.exec(5), "PROCESS EXIT CODES"
"   - generated with `systemd-analyze exit-status`
" Source: src/shared/exit-status.c — exit_status_mappings[]
syn keyword sdExitStatusName contained SUCCESS FAILURE INVALIDARGUMENT NOTIMPLEMENTED NOPERMISSION NOTINSTALLED NOTCONFIGURED NOTRUNNING USAGE DATAERR NOINPUT NOUSER NOHOST UNAVAILABLE SOFTWARE OSERR OSFILE CANTCREAT IOERR TEMPFAIL PROTOCOL NOPERM CONFIG CHDIR NICE FDS EXEC MEMORY LIMITS OOM_ADJUST SIGNAL_MASK STDIN STDOUT CHROOT IOPRIO TIMERSLACK SECUREBITS SETSCHEDULER CPUAFFINITY GROUP USER CAPABILITIES CGROUP SETSID CONFIRM STDERR PAM NETWORK NAMESPACE NO_NEW_PRIVILEGES SECCOMP SELINUX_CONTEXT PERSONALITY APPARMOR ADDRESS_FAMILIES RUNTIME_DIRECTORY CHOWN SMACK_PROCESS_LABEL KEYRING STATE_DIRECTORY CACHE_DIRECTORY LOGS_DIRECTORY CONFIGURATION_DIRECTORY NUMA_POLICY CREDENTIALS BPF KSM MEMORY_THP EXCEPTION
syn region  sdExitStatusList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdExitStatusName,sdSignalName,sdByteVal,@sdList
exe 'syn match sdSocketUnit contained /\%([A-Za-z0-9:_.\\@-]\|%\a\)\+\.socket' .. s:end .. '/ contains=@sdFormat'
syn match   sdSocketUnit    contained /\S*%[a-zA-Z]\S*/ contains=@sdFormat
syn region  sdSocketUnitList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSocketUnit,@sdList
" Source: src/libsystemd/sd-bus/bus-internal.c — service_name_is_valid()
syn match   sdBusName       contained /[A-Za-z_-][A-Za-z0-9_-]*\%(\.[A-Za-z_-][A-Za-z0-9_-]*\)\+\S\@!/
" relative paths are allowed
syn region  sdPIDFile       contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdFormat,sdDotDotErr,@sdCont
" PATH[:FD-NAME[:OPTIONS]]
" Source: src/shared/open-file.c — open_file_parse()
syn match   sdOpenFile      contained /\/[^:]*\%(:[^:]*\%(:\%(\%(read-only\|append\|truncate\|graceful\)\%(,\|\S\@!\)\)*\)\=\)\=$/ contains=sdColon,sdOpenFileFlag
syn match   sdOpenFileFlag  contained /[:,]\@1<=\%(read-only\|append\|truncate\|graceful\)[^,]\@!/
syn match   sdLUOSession    contained /[!#$%&(),-9;->@A-Z\]^_`a-z{|}~+]\+\S\@!/
syn region  sdLUOSessionList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdLUOSession,@sdList

" --- [Socket] ---
syn region sdSocketBlock matchgroup=sdHeader start=/^\s*\[Socket\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSocketKey,sdExecKey,sdKillKey,sdResCtlKey,@sdLine
syn match sdSocketKey contained /^\s*Listen\%(Stream\|Datagram\|SequentialPacket\)\s*=\s*/ nextgroup=sdPort,sdSocketAddress,sdSocketAbstract,sdSocketVsock,sdFilepathFmt,sdSpecifiers
syn match sdSocketKey contained /^\s*Listen\%(FIFO\|Special\|MessageQueue\|USBFunction\)\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdSocketKey contained /^\s*ListenNetlink\s*=\s*/ nextgroup=sdListenNetlink,sdSpecifiers
syn match sdSocketKey contained /^\s*\%(SocketMode\|DirectoryMode\)\s*=\s*/ nextgroup=sdOctal
syn match sdSocketKey contained /^\s*\%(Backlog\|MaxConnections\|MaxConnectionsPerSource\|KeepAliveProbes\)\s*=\s*/ nextgroup=sdUInt
syn match sdSocketKey contained /^\s*\%(Priority\|IPTTL\|Mark\|MessageQueueMaxMessages\)\s*=\s*/ nextgroup=sdInt
syn match sdSocketKey contained /^\s*\%(ReceiveBuffer\|SendBuffer\|PipeSize\|MessageQueueMessageSize\)\s*=\s*/ nextgroup=sdDatasize
syn match sdSocketKey contained /^\s*\%(Accept\|FlushPending\|KeepAlive\|FreeBind\|Transparent\|Broadcast\|Writable\|NoDelay\|PassCredentials\|PassPIDFD\|PassSecurity\|PassPacketInfo\|AcceptFileDescriptors\|ReusePort\|RemoveOnStop\|SELinuxContextFromNet\|PassFileDescriptorsToExec\)\s*=\s*/ nextgroup=sdBool
syn match sdSocketKey contained /^\s*\%(KeepAliveTimeSec\|KeepAliveIntervalSec\|DeferAcceptSec\|TimeoutSec\|TriggerLimitIntervalSec\|PollLimitIntervalSec\|DeferTriggerMaxSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdSocketKey contained /^\s*\%(TriggerLimitBurst\|PollLimitBurst\)\s*=\s*/ nextgroup=sdUInt
syn match sdSocketKey contained /^\s*BindToDevice\s*=\s*/ nextgroup=sdIfname,sdBindToAny,sdSpecifiers
syn match sdSocketKey contained /^\s*Service\s*=\s*/ nextgroup=sdServiceUnit
syn match sdSocketKey contained /^\s*BindIPv6Only\s*=\s*/ nextgroup=sdBindIPv6,sdBool
syn match sdSocketKey contained /^\s*IPTOS\s*=\s*/ nextgroup=sdIPTOS,sdByteVal
syn match sdSocketKey contained /^\s*TCPCongestion\s*=\s*/ nextgroup=sdTCPCongest
syn match sdSocketKey contained /^\s*Timestamping\s*=\s*/ nextgroup=sdSocketTimestamping,sdBool
syn match sdSocketKey contained /^\s*DeferTrigger\s*=\s*/ nextgroup=sdDeferTrigger,sdBool
syn match sdSocketKey contained /^\s*SocketProtocol\s*=\s*/ nextgroup=sdSocketProtocol
syn match sdSocketKey contained /^\s*\%(SocketUser\|SocketGroup\)\s*=\s*/ nextgroup=sdUser
syn match sdSocketKey contained /^\s*Symlinks\s*=\s*/ nextgroup=sdFileList
syn match sdSocketKey contained /^\s*FileDescriptorName\s*=\s*/ nextgroup=sdFDName
syn match sdSocketKey contained /^\s*\%(SmackLabel\|SmackLabelIPIn\|SmackLabelIPOut\)\s*=\s*/ nextgroup=sdFormatted
syn match sdSocketKey contained /^\s*XAttr\%(EntryPoint\|Listen\|Accept\)\s*=\s*/ nextgroup=sdXAttrName,sdSpecifiers

" --- [Socket] value types ---
" Source: src/basic/socket-util.c — netlink_family_table[]
syn keyword sdListenNetlink  contained nextgroup=sdUInt,sdSpecifiers skipwhite route firewall inet-diag nflog xfrm selinux iscsi audit fib-lookup connector netfilter ip6-fw dnrtmsg kobject-uevent generic scsitransport ecryptfs rdma
syn match   sdListenNetlink  contained nextgroup=sdUInt,sdSpecifiers skipwhite /+\=\d\+\S\@!/
syn match   sdBindToAny      contained /\*\S\@!/
exe 'syn match sdServiceUnit contained /\%([A-Za-z0-9:_.\\@-]\|%\a\)\+@\@1<!\.service' .. s:end .. '/ contains=@sdFormat'
syn match   sdServiceUnit    contained /\S*%[a-zA-Z]\S*/ contains=@sdFormat
" Source: src/basic/fd-util.c — fdname_is_valid()
syn match   sdFDName         contained /[ -9;-~]\+$/ contains=@sdFormat
syn match   sdXAttrName      contained /user\.[^=]\+=/he=e-1 contains=@sdFormat nextgroup=sdFormatted
" Source: src/shared/socket-label.c — socket_address_bind_ipv6_only_table[]
syn keyword sdBindIPv6   contained default both ipv6-only
" Source: src/basic/socket-util.c — ip_tos_table[]
syn keyword sdIPTOS      contained low-delay throughput reliability low-cost
" see tcp_congestion_control in tcp(7), the available values are dependent on the kernel
syn match   sdTCPCongest contained /[a-z0-9_-]\+\S\@!/
" Source: src/core/socket.c — socket_timestamping_table[]
syn keyword sdSocketTimestamping contained off us usec ns nsec
syn match   sdSocketTimestamping contained /[µμ]s\S\@!/
" Source: src/core/socket.c — socket_defer_trigger_table[]
syn keyword sdDeferTrigger contained patient
" Source: src/core/load-fragment.c — config_parse_socket_protocol()
syn keyword sdSocketProtocol contained udplite sctp mptcp mptcp-auto

" --- [Timer] ---
syn region sdTimerBlock matchgroup=sdHeader start=/^\s*\[Timer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdTimerKey,@sdLine
syn match sdTimerKey contained /^\s*On\%(Active\|Boot\|Startup\|UnitActive\|UnitInactive\)Sec\s*=\s*/ nextgroup=sdDuration,sdSpecifiers
syn match sdTimerKey contained /^\s*\%(AccuracySec\|RandomizedDelaySec\|RandomizedOffsetSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdTimerKey contained /^\s*\%(Persistent\|WakeSystem\|RemainAfterElapse\|FixedRandomDelay\|DeferReactivation\|OnClockChange\|OnTimezoneChange\)\s*=\s*/ nextgroup=sdBool
syn match sdTimerKey contained /^\s*OnCalendar\s*=\s*/ nextgroup=@sdCalendar,sdSpecifiers
syn match sdTimerKey contained /^\s*Unit\s*=\s*/ nextgroup=sdUnitName

" --- [Automount] ---
syn region sdAutomountBlock matchgroup=sdHeader start=/^\s*\[Automount\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdAutomountKey,@sdLine
syn match sdAutomountKey contained /^\s*Where\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdAutomountKey contained /^\s*DirectoryMode\s*=\s*/ nextgroup=sdOctal
syn match sdAutomountKey contained /^\s*ExtraOptions\s*=\s*/ nextgroup=sdFormatted
syn match sdAutomountKey contained /^\s*TimeoutIdleSec\s*=\s*/ nextgroup=sdDuration

" --- [Mount] ---
syn region sdMountBlock matchgroup=sdHeader start=/^\s*\[Mount\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdMountKey,sdExecKey,sdKillKey,sdResCtlKey,@sdLine
syn match sdMountKey contained /^\s*\%(SloppyOptions\|LazyUnmount\|ForceUnmount\|ReadWriteOnly\)\s*=\s*/ nextgroup=sdBool
" sources are not necessarily paths, e.g. 'UUID=...', 'tmpfs', or 'host:/export'
syn match sdMountKey contained /^\s*\%(What\|Type\|Options\)\s*=\s*/ nextgroup=sdFormatted
syn match sdMountKey contained /^\s*Where\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdMountKey contained /^\s*TimeoutSec\s*=\s*/ nextgroup=sdDuration
syn match sdMountKey contained /^\s*DirectoryMode\s*=\s*/ nextgroup=sdOctal

" --- [Swap] ---
syn region sdSwapBlock matchgroup=sdHeader start=/^\s*\[Swap\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSwapKey,sdExecKey,sdKillKey,sdResCtlKey,@sdLine
syn match sdSwapKey contained /^\s*\%(What\|Options\)\s*=\s*/ nextgroup=sdFormatted
syn match sdSwapKey contained /^\s*Priority\s*=\s*/ nextgroup=sdSwapPriority
syn match sdSwapKey contained /^\s*TimeoutSec\s*=\s*/ nextgroup=sdDuration

" Source: src/core/load-fragment.c — config_parse_swap_priority()
syn match sdSwapPriority contained /\%(-1\|+\=0*\%(3276[0-7]\|327[0-5]\d\|32[0-6]\d\d\|3[01]\d\{3}\|[12]\d\{4}\|\d\{1,4}\)\)\S\@!/

" --- [Path] ---
syn region sdPathBlock matchgroup=sdHeader start=/^\s*\[Path\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdPathKey,@sdLine
syn match sdPathKey contained /^\s*\%(PathExists\|PathExistsGlob\|PathChanged\|PathModified\|DirectoryNotEmpty\)\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdPathKey contained /^\s*MakeDirectory\s*=\s*/ nextgroup=sdBool
syn match sdPathKey contained /^\s*DirectoryMode\s*=\s*/ nextgroup=sdOctal
syn match sdPathKey contained /^\s*Unit\s*=\s*/ nextgroup=sdUnitName
syn match sdPathKey contained /^\s*TriggerLimitIntervalSec\s*=\s*/ nextgroup=sdDuration
syn match sdPathKey contained /^\s*TriggerLimitBurst\s*=\s*/ nextgroup=sdUInt

" --- [Slice] ---
syn region sdSliceBlock matchgroup=sdHeader start=/^\s*\[Slice\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSliceKey,sdResCtlKey,@sdLine
syn match sdSliceKey contained /^\s*\%(ConcurrencySoftMax\|ConcurrencyHardMax\|ActivatingConcurrencyMax\)\s*=\s*/ nextgroup=sdUInt,sdInfinity

" --- [Scope] ---
syn region sdScopeBlock matchgroup=sdHeader start=/^\s*\[Scope\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdScopeKey,sdResCtlKey,sdKillKey,@sdLine
syn match sdScopeKey contained /^\s*\%(RuntimeMaxSec\|RuntimeRandomizedExtraSec\|TimeoutStopSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdScopeKey contained /^\s*OOMPolicy\s*=\s*/ nextgroup=sdOOMPolicy

" --- Podman Quadlet ---
" These files are translated to units by a generator, see podman-systemd.unit(5).
" They have the usual unit sections and one of the following; the directives of
" the latter are not validated.
syn region sdQuadletBlock matchgroup=sdHeader start=/^\s*\[\%(Artifact\|Build\|Container\|Image\|Kube\|Network\|Pod\|Quadlet\|Volume\)\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdQuadletKey,@sdLine
syn match sdQuadletKey contained /^\s*\a\w*\s*=\s*/ nextgroup=sdFormatted

" === 6. Highlight definitions ===

" --- Key links ---
hi def link sdUnitKey           sdKey
hi def link sdInstallKey        sdKey
hi def link sdExecKey           sdKey
hi def link sdKillKey           sdKey
hi def link sdResCtlKey         sdKey
hi def link sdSocketKey         sdKey
hi def link sdServiceKey        sdKey
hi def link sdTimerKey          sdKey
hi def link sdMountKey          sdKey
hi def link sdAutomountKey      sdKey
hi def link sdSwapKey           sdKey
hi def link sdPathKey           sdKey
hi def link sdSliceKey          sdKey
hi def link sdScopeKey          sdKey
hi def link sdQuadletKey        sdKey

" --- Value links ---
hi def link sdHomeDir           sdValue
hi def link sdExecDirFlag       sdValue
hi def link sdBindFlag          sdValue
hi def link sdRootHash          sdValue
hi def link sdRootHashSig       sdValue
hi def link sdStdin             sdValue
hi def link sdStdout            sdValue
hi def link sdStdioFD           sdValue
hi def link sdStdioFile         sdValue
hi def link sdStdoutFile        sdValue
hi def link sdNice              sdValue
hi def link sdIOSchedClass      sdValue
hi def link sdIOSchedPrio       sdValue
hi def link sdCPUSchedPol       sdValue
hi def link sdCPUSchedPrio      sdValue
hi def link sdMountFlags        sdValue
hi def link sdCoredumpFilter    sdValue
hi def link sdUtmpMode          sdValue
hi def link sdCPUAffinityNUMA   sdValue
hi def link sdQuotaOff          sdValue
hi def link sdIOUringOp         sdValue
hi def link sdFilesystemGroup   sdValue
hi def link sdProtectSystem     sdValue
hi def link sdProtectHome       sdValue
hi def link sdProtectProc       sdValue
hi def link sdProcSubset        sdValue
hi def link sdKeyringMode       sdValue
hi def link sdPreserveMode      sdValue
hi def link sdProtectHostname   sdValue
hi def link sdProtectCG         sdValue
hi def link sdPrivateTmp        sdValue
hi def link sdPrivateUsers      sdValue
hi def link sdMemoryTHP         sdValue
hi def link sdNamespace         sdValue
hi def link sdUserNamespace     sdValue
hi def link sdBPFAny            sdValue
hi def link sdBPFName           sdValue
hi def link sdBPFMap            sdValue
hi def link sdBPFProg           sdValue
hi def link sdKillMode          sdValue
hi def link sdDevAllowPerm      sdValue
hi def link sdDevPolicy         sdValue
hi def link sdWeight            sdValue
hi def link sdCPUWeight         sdValue
hi def link sdCPUSetPartition   sdValue
hi def link sdControllerName    sdValue
hi def link sdIPFilterName      sdValue
hi def link sdBPFAttachType     sdValue
hi def link sdSocketBind        sdValue
hi def link sdNFTSet            sdValue
hi def link sdManagedOOMMode    sdValue
hi def link sdManagedOOMPref    sdValue
hi def link sdCgroupVer         sdValue
hi def link sdCondUpdateDir     sdValue
hi def link sdUserGroup         sdValue
hi def link sdCondWord          sdValue
hi def link sdCondPressure      sdValue
hi def link sdJobMode           sdValue
hi def link sdCollectMode       sdValue
hi def link sdServiceType       sdValue
hi def link sdRestartType       sdValue
hi def link sdNotifyType        sdValue
hi def link sdExitType          sdValue
hi def link sdRestartMode       sdValue
hi def link sdTimeoutMode       sdValue
hi def link sdSwapPriority      sdValue
hi def link sdRefreshOnReload   sdValue
hi def link sdExitStatusName    sdValue
hi def link sdOpenFileFlag      sdValue
hi def link sdListenNetlink     sdValue
hi def link sdBindToAny         sdValue
hi def link sdBindIPv6          sdValue
hi def link sdIPTOS             sdValue
hi def link sdTCPCongest        sdValue
hi def link sdSocketTimestamping sdValue
hi def link sdDeferTrigger      sdValue
hi def link sdSocketProtocol    sdValue
"hi def link sdFilesystemName    sdValue " free-form, do not highlight

" --- Symbol/flag links ---
hi def link sdExecFlag          sdSymbol
hi def link sdExecSep           sdSymbol
hi def link sdExecSepEsc        sdSymbol
hi def link sdPathFlag          sdSymbol

" --- Other links ---
hi def link sdEnvArg            PreProc
hi def link sdSliceName         sdUnitName
hi def link sdServiceUnit       sdUnitName
hi def link sdSocketUnit        sdUnitName
hi def link sdLogField          sdEnvDef
hi def link sdXAttrName         sdEnvDef
hi def link sdImagePartition    Identifier
hi def link sdColonPathErr      Error
hi def link sdOOMDurationErr    Error

let b:current_syntax = "systemd"

let &cpo = s:cpo_save
unlet s:cpo_save
