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

" === 2. [Files] ===

syn region sdNspawnFilesBlock matchgroup=sdHeader start=/^\s*\[Files\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNspawnFilesKey,@sdLine
syn match sdNspawnFilesKey contained /^\s*ReadOnly\s*=\s*/ nextgroup=sdBool
syn match sdNspawnFilesKey contained /^\s*Volatile\s*=\s*/ nextgroup=sdBool,sdVolatile
syn match sdNspawnFilesKey contained /^\s*\%(Bind\|BindReadOnly\)\s*=\s*/ nextgroup=sdNspawnBind
syn match sdNspawnFilesKey contained /^\s*TemporaryFileSystem\s*=\s*/ nextgroup=sdNspawnTmpfs
syn match sdNspawnFilesKey contained /^\s*Inaccessible\s*=\s*/ nextgroup=sdFilepath
syn match sdNspawnFilesKey contained /^\s*\%(Overlay\|OverlayReadOnly\)\s*=\s*/ nextgroup=sdNspawnOverlay
syn match sdNspawnFilesKey contained /^\s*PrivateUsersOwnership\s*=\s*/ nextgroup=sdBool,sdUsersOwnership
syn match sdNspawnFilesKey contained /^\s*BindUser\s*=\s*/ nextgroup=sdBindUserList
syn match sdNspawnFilesKey contained /^\s*BindUserShell\s*=\s*/ nextgroup=sdBool,sdFilepath
" Legacy (deprecated, accepted for compat)
syn match sdNspawnFilesKey contained /^\s*PrivateUsersChown\s*=\s*/ nextgroup=sdBool

" Source: src/basic/user-util.c — valid_user_group_name()
syn match   sdBindUser         contained /[A-Za-z_][A-Za-z0-9_-]\{,30}\S\@!/
syn region  sdBindUserList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdBindUser,@sdList
" Source: src/shared/volatile-util.c — volatile_mode_table[]
syn keyword sdVolatile         contained state overlay
" Source: src/nspawn/nspawn-settings.c — user_namespace_ownership_table[]
syn keyword sdUsersOwnership   contained chown map foreign auto
" The source may be relative, or relative to the root directory of the container with the '+' prefix.
" [+]SOURCE[:DESTINATION[:OPTIONS]]
" Source: src/nspawn/nspawn-mount.c — bind_mount_parse(), parse_mount_bind_options()
syn match   sdNspawnBind       contained /\%(+\=\/\%([^:\\]\|\\.\)*\|\%(\%([^:+\\]\|\\.\)\%([^:\\]\|\\.\)*\)\=:\@=\)\%(:\/\%([^:\\]\|\\.\)*\%(:\%(\%(\%(no\)\=rbind\|\%(no\|root\|owner\)\=idmap\)\%(,\S\@=\|\S\@!\)\)*\)\=\)\=$/ contains=sdNspawnFlag,sdColon,sdNspawnBindOpt
syn match   sdNspawnFlag       contained /^+\|[=:[:space:]]\@1<=+\//me=s+1
syn match   sdNspawnBindOpt    contained /[:,]\@1<=\%(\%(no\)\=rbind\|\%(no\|root\|owner\)\=idmap\)\%(,\|\S\@!\)\@=/
" PATH[:OPTIONS]
" Source: src/nspawn/nspawn-mount.c — tmpfs_mount_parse()
syn match   sdNspawnTmpfs      contained /\/\%([^:\\]\|\\.\)*\%(:.*\)\=$/ contains=sdColon
" LOWER[:LOWER...]:UPPER[:DESTINATION]
" Source: src/nspawn/nspawn-mount.c — overlay_mount_parse()
syn match   sdNspawnOverlay    contained /\%([^:\\]\|\\.\)\+:\%([^:\\]\|\\.\)\+$/ contains=sdNspawnFlag,sdColon
syn match   sdNspawnOverlay    contained /\%(\%([^:\\]\|\\.\)\+:\)\+\%([^:\\]\|\\.\)*:\/\%([^:\\]\|\\.\)*$/ contains=sdNspawnFlag,sdColon

" === 3. [Network] ===

syn region sdNspawnNetworkBlock matchgroup=sdHeader start=/^\s*\[Network\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdNspawnNetworkKey,@sdLine
syn match sdNspawnNetworkKey contained /^\s*\%(Private\|VirtualEthernet\)\s*=\s*/ nextgroup=sdBool
syn match sdNspawnNetworkKey contained /^\s*VirtualEthernetExtra\s*=\s*/ nextgroup=sdNspawnVeth
syn match sdNspawnNetworkKey contained /^\s*\%(Interface\|MACVLAN\|IPVLAN\)\s*=\s*/ nextgroup=sdNspawnIfaceList
syn match sdNspawnNetworkKey contained /^\s*Bridge\s*=\s*/ nextgroup=sdIfname
syn match sdNspawnNetworkKey contained /^\s*Zone\s*=\s*/ nextgroup=sdNspawnZone
syn match sdNspawnNetworkKey contained /^\s*Port\s*=\s*/ nextgroup=sdNspawnPort
syn match sdNspawnNetworkKey contained /^\s*NamespacePath\s*=\s*/ nextgroup=sdFilepath

" HOST[:CONTAINER]
" Source: src/nspawn/nspawn-network.c — veth_extra_parse()
" Source: src/shared/nspawn-util.c, src/nspawn/nspawn-settings.c — network_iface_pair_parse()
let s:ifname = '\%(\%(+\=\d\+\|0[xXbBoO]\x\+\|all\|default\|\.\.\=\)\%(:\|\S\@!\)\)\@![!-$&-.0-9;-~]\{1,15}'
exe 'syn match sdNspawnVeth     contained /' .. s:ifname .. '\%(:\%(' .. s:ifname .. '\)\=\)\=\S\@!/ contains=sdColon'
exe 'syn match sdNspawnIface    contained /' .. s:ifname .. '\%(:\%(' .. s:ifname .. '\)\=\)\=\S\@!/ contains=sdColon'
syn region  sdNspawnIfaceList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNspawnIface,@sdList
" the name of the bridge is prefixed with 'vz-'
syn match   sdNspawnZone       contained /[!-$&-.0-9;-~]\{1,12}\S\@!/
" [PROTOCOL:]HOST[:CONTAINER]
" Source: src/nspawn/nspawn-expose-ports.c — expose_port_parse()
let s:port = '+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)'
exe 'syn match sdNspawnPort     contained /\%(\%(tcp\|udp\):\)\=' .. s:port .. '\%(:' .. s:port .. '\)\=\S\@!/ contains=sdColon'

" === 4. Highlight definitions ===

" --- Key links ---
hi def link sdNspawnExecKey    sdKey
hi def link sdNspawnFilesKey   sdKey
hi def link sdNspawnNetworkKey sdKey

" --- Value links ---
hi def link sdNspawnCapAll   sdValue
hi def link sdPrivateUsers   sdValue
hi def link sdUIDRange       sdValue
hi def link sdResolvConf     sdValue
hi def link sdTimezoneMode   sdValue
hi def link sdLinkJournal    sdValue
hi def link sdBindUser       sdValue
hi def link sdVolatile       sdValue
hi def link sdUsersOwnership sdValue
hi def link sdNspawnBindOpt  sdValue
hi def link sdNspawnVeth     sdValue
hi def link sdNspawnIface    sdValue
hi def link sdNspawnZone     sdValue
hi def link sdNspawnPort     sdValue

" --- Symbol links ---
hi def link sdNspawnFlag sdSymbol

let b:current_syntax = "systemdnspawn"

let &cpo = s:cpo_save
unlet s:cpo_save
