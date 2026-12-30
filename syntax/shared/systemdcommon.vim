" Filename:     shared/systemdcommon.vim
" Purpose:      Vim syntax definitions shared by all systemd configuration files
" Language:     systemd configuration files, see systemd.syntax(7)

" This file is loaded with `runtime` from the syntax files of the individual
" formats. It provides the line grammar, the common value types, and the base
" highlight groups.
"
" A format defines its sections and directives as follows:
"
"     syn region sdFooBlock matchgroup=sdHeader start=/^\s*\[Foo\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdFooKey,@sdLine
"     syn match  sdFooKey   contained /^\s*\%(Bar\|Baz\)\s*=\s*/ nextgroup=sdBool
"
" There is no need to handle invalid values explicitly: whatever is left over
" after a directive and its value was matched is highlighted as an error by
" sdErr, which is a part of @sdLine. This means that every directive needs a
" value type. Use sdString or sdFormatted for free-form values.
"
" Values which are lists need to be regions, so that they can be continued on
" the next line. The items must not match a part of a word:
"
"     syn region sdFooList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdFooItem,@sdList
"     syn match  sdFooItem  contained /[a-z]\+\S\@!/
"
" Do not use '$' in the items: it would extend the list to the next line, see
" :help :syn-excludenl. Use '\S\@!' instead.
"
" The other values are only validated if they are not split into several lines.
"
" If more than one item matches at the same position, the one defined last is
" used. Hence, generic items need to be defined before the specific ones.

let s:cpo_save = &cpo
set cpo&vim

syn case match
syn sync fromstart
syn iskeyword @,48-57,_,192-255,-,@-@

" === 1. Line grammar ===
" Source: src/shared/conf-parser.c — parse_line(), config_parse()

" anything that is not matched by a value type
syn match   sdErr           contained /\%([^[:space:]\\]\|\\\n\@!\)\+/

" unknown directives and lines without '='
syn match   sdKeyErr        /^\s*\zs[^[:space:]#;[][^=]*=\=/ nextgroup=sdString skipwhite
" directives and sections with the 'X-' prefix are reserved for extensions and ignored
syn match   sdKeyExt        contained /^\s*X-[^=]*=\s*/ nextgroup=sdString

" unknown sections
syn region  sdUnknownBlock  matchgroup=sdHeaderErr start=/^\s*\[.*$/ end=/^\s*\[/me=s-1 fold contains=sdComment
syn region  sdExtBlock      matchgroup=sdHeader start=/^\s*\[X-[^]]*\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdComment

" comments
syn keyword sdTodo          contained TODO XXX FIXME NOTE
syn match   sdComment       /^\s*[;#].*/ contains=sdTodo,@Spell

" Continuation lines: a trailing backslash joins the line with the next one.
" Comments are skipped, even if they do not end with a backslash. The comment
" match includes the line break, so that the enclosing item is not ended by it.
syn match   sdContinue      contained /\\$/
syn match   sdContComment   contained /^\s*[;#].*\n/ contains=sdTodo,@Spell
syn cluster sdCont          contains=sdContinue,sdContComment
" the remaining part of a value which is not a region, this is not validated
syn region  sdContinued     contained matchgroup=sdContinue start=/\\\n/ matchgroup=NONE skip=/\\$/ end=/$/ contains=@sdCont

" everything that may appear in a section, in addition to its own directives
syn cluster sdLine          contains=sdErr,sdKeyErr,sdKeyExt,sdComment,sdContinued
" everything that may appear in a list, in addition to its own items
syn cluster sdList          contains=sdErr,@sdCont

" === 2. Common value types ===

" --- Primitives ---
" Source: src/basic/parse-util.c

" free-form value, no specifiers
syn region  sdString        contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdCont
" free-form value, or a value which cannot be validated because of a specifier
" Source: src/shared/specifier.c — specifier_printf()
"   All alphanumeric characters are reserved. The specifiers listed here are the
"   ones available in units, other formats need to redefine sdFormatStr.
syn cluster sdFormat        contains=sdFormatErr,sdFormatStr
syn match   sdFormatErr     contained /%[A-Za-z0-9]/
syn match   sdFormatStr     contained /%[%aAbBcCdDEfgGhHiIjJlLmMnNoPpqrRsStTuUvVwWyY]/
syn region  sdFormatted     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdFormat,@sdCont

" free-form values, but quotes and backslashes, or non-ASCII characters, are not allowed
" Source: src/shared/conf-parser.c — config_parse_string(), CONFIG_PARSE_STRING_SAFE, CONFIG_PARSE_STRING_ASCII
syn match   sdSafeString     contained /[^"'\\]\+$/
syn match   sdAsciiString    contained /[ -~]\+$/
syn match   sdSafeAscii      contained /[^"'\\[:cntrl:]\x80-\U10ffff]\+$/

" parse_boolean()
syn case ignore
syn keyword sdBool          contained 1 yes y true t on 0 no n false f off
" for values which can also start with a digit, because keywords have priority over matches
syn keyword sdBoolWord      contained yes y true t on no n false f off
syn match   sdBoolWord      contained /[01]\S\@!/
syn case match

syn keyword sdInfinity      contained infinity

" safe_atou(), safe_atoi()
let s:uint = '\%(0[xX]\x\+\|0[bB][01]\+\|0[oO]\o\+\|\d\+\)'
exe 'syn match sdUInt       contained /+\=' .. s:uint .. '\S\@!/'
exe 'syn match sdInt        contained /[-+]\=' .. s:uint .. '\S\@!/'
" safe_atou8(), safe_atou16()
syn match   sdUInt16        contained /+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|\d\{1,4}\)\S\@!/
syn match   sdUInt16        contained /+\=0[xX]0*\x\{1,4}\S\@!/
syn match   sdByteVal       contained /+\=0*\%(25[0-5]\|2[0-4]\d\|1\=\d\{1,2}\)\S\@!/
syn match   sdByteVal       contained /+\=0[xX]0*\x\{1,2}\S\@!/
" parse_mode()
syn match   sdOctal         contained /0*\o\{1,4}\S\@!/

" parse_oom_score_adjust()
syn match   sdOOMScoreAdj   contained /[-+]\=0*\%(1000\|\d\{1,3}\)\S\@!/

" parse_percent(), parse_permille(), parse_permyriad(); up to 100% and unbounded
syn match   sdPermyriad     contained /\%(100\%(\.0\{1,2}\)\=\|\d\{1,2}\%(\.\d\{1,2}\)\=\)%\S\@!/
syn match   sdPermyriad     contained /\%(1000\%(\.0\)\=\|\d\{1,3}\%(\.\d\)\=\)‰\S\@!/
syn match   sdPermyriad     contained /\%(10000\|\d\{1,4}\)‱\S\@!/
syn match   sdPermyriadAny  contained /\d\+\%(\.\d\{1,2}\)\=%\S\@!/
syn match   sdPermyriadAny  contained /\d\+\%(\.\d\)\=‰\S\@!/
syn match   sdPermyriadAny  contained /\d\+‱\S\@!/

" parse_size()
let s:num = '\d\+\%(\.\d\+\)\=[0-9.]\@!'
let s:size = s:num .. '\%(\s*[EPTGMKB]\%(\s*' .. s:num .. '\s*[EPTGMKB]\)*\%(\s*' .. s:num .. '\)\=\)\='
exe 'syn match sdDatasize   contained /+\=' .. s:size .. '\S\@!/'

" --- Durations: see systemd.time(7) ---
" Source: src/basic/time-util.c — parse_time(), parse_nsec()
let s:units = '\%(seconds\=\|sec\|s\|minutes\=\|min\|months\=\|msec\|ms\|[mM]\|hours\=\|hr\|h\|days\=\|d\|weeks\=\|w\|years\=\|y\|usec\|[uµμ]s\)'
let s:nunits = substitute(s:units, 'usec', 'usec\\|nsec\\|ns', '')
exe 'syn match sdDuration     contained /+\=\%(infinity\|' .. s:num .. '\%(\s*' .. s:units .. '\)\=\%(\s*' .. s:num .. '\%(\s*' .. s:units .. '\)\=\)*\)\S\@!/'
exe 'syn match sdDurationNSec contained /+\=\%(infinity\|' .. s:num .. '\%(\s*' .. s:nunits .. '\)\=\%(\s*' .. s:num .. '\%(\s*' .. s:nunits .. '\)\=\)*\)\S\@!/'

" --- Calendar events: see systemd.time(7) ---
" A calendar event has the form:  [WEEKDAYS] [DATE] [TIME] [TIMEZONE]
"   WEEKDAYS  comma/range list of English weekday names, abbreviated (Wed) or
"             full (Wednesday), case-insensitive, e.g. 'Mon..Fri', 'Sat,Sun'
"   DATE      [YEAR-]MONTH-DAY; each component is '*' or a value list; '~'
"             before the day counts from the end of the month (e.g. '*-02~03')
"   TIME      HOUR:MINUTE[:SECOND]; the seconds may carry a decimal fraction
"   TIMEZONE  'UTC', a local timezone, or an IANA 'Area/Location' name
"   Value lists use ',' to separate, '..' for ranges and '/N' for repetition.
" A whole expression may instead be one of the case-insensitive shorthands
" below, optionally followed by a timezone.
" Source: src/shared/calendarspec.c — calendar_spec_from_string()
" Each field self-consumes the leading whitespace that separates it from the
" previous one and chains to the fields that may follow via nextgroup.
syn cluster sdCalendar     contains=sdCalShorthand,sdCalWeekdays,sdCalDate,sdCalTime,sdCalTimestamp
syn case ignore
" Matched (not a keyword) because `syn iskeyword` includes '-', which would
" make Vim treat the backwards-compat range form 'Mon-Fri' as a single token.
" The trailing \a\@! anchors the name so e.g. 'Mont' or 'Monday' are handled.
syn match   sdCalWeekday   contained nextgroup=sdCalWeekSep /\%(mon\%(day\)\=\|tue\%(sday\)\=\|wed\%(nesday\)\=\|thu\%(rsday\)\=\|fri\%(day\)\=\|sat\%(urday\)\=\|sun\%(day\)\=\)\a\@!/
syn keyword sdCalShorthand contained nextgroup=sdCalTZ minutely hourly daily monthly weekly yearly annually anually quarterly biannually bi-annually semiannually semi-annually
syn case match
" numeric components and separators, shared by the date and time fields
syn match   sdCalNum       contained /\d\+\%(\.\d\+\)\=\|\*/
syn match   sdCalSym       contained /\.\.\|[-~,:/]/
" weekday list → date / time / timezone (date and time may both be omitted)
syn match   sdCalWeekdays  contained /\s*\a[[:alpha:],.-]*/ contains=sdCalWeekday,sdErr nextgroup=sdCalDate,sdCalTime,sdCalTZ
syn match   sdCalWeekSep   contained /\.\.\|[-,]/ nextgroup=sdCalWeekday
" date → time / timezone
syn match   sdCalDate      contained /\s*[0-9*][0-9*,./]*\%([-~][0-9*,./]\+\)\{1,2}/ contains=sdCalNum,sdCalSym nextgroup=sdCalTime,sdCalTZ
" time → timezone
syn match   sdCalTime      contained /\s*[0-9*][0-9*,./]*\%(:[0-9*,./]\+\)\{1,2}/ contains=sdCalNum,sdCalSym nextgroup=sdCalTZ
" timezone (terminal)
syn match   sdCalTZ        contained /\s*\<\a[A-Za-z0-9_+-]*\%(\/[A-Za-z0-9_+-]\+\)*/
" seconds since the epoch
syn match   sdCalTimestamp contained /@\d\+\%(\.\d\+\)\=/ nextgroup=sdCalTZ

" --- Flags and separators ---
syn match   sdDashFlag      contained /-/
syn match   sdInvertFlag    contained /\~/
syn match   sdColon         contained /:/
syn match   sdComma         contained /,/

" --- Words and escape sequences ---
" Source: src/basic/extract-word.c, src/basic/escape.c — cunescape_one()
syn match   sdEscapeErr     contained /\\[^[:space:]]/
syn match   sdEscape        contained /\\\%([abfnrtv\\"'s]\|x\x\x\|u\x\{4}\|U\x\{8}\|\o\{3}\)/
" an item of a whitespace-separated list ends here
let s:end = '\%(\S\@!\|\\\n\)\@='
" the rest of a word, starting outside of quotes
let s:char = '\%([^[:space:]"' .. "'" .. '\\]\|\\\S\|"\%([^"\\]\|\\.\)*"\|' .. "'\\%([^'\\\\]\\|\\\\.\\)*'" .. '\)'
let s:rest = s:char .. '*'
exe 'syn match sdWord       contained /' .. s:char .. '\+' .. s:end .. '/ contains=@sdFormat'
syn region  sdWordList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdWord,@sdList

" --- File names and paths ---
" Source: src/shared/conf-parser.c — config_parse_path()
"         src/shared/parse-helpers.c — path_simplify_and_warn()
" The following specifiers may expand to an absolute path:
"   %c %C %d %D %E %f %h %I %J %L %P %r %R %s %S %t %T %V %y %Y
syn match   sdDotDotErr     contained /[/:=[:space:]]\@1<=\.\.\%([/:]\|\_s\)\@=/
" sdFilepath: absolute path, this may contain whitespace
syn region  sdFilepath      contained start=/\ze\// skip=/\\$/ end=/$/ contains=sdDotDotErr,@sdCont
" sdFilepathFmt: as above, but specifiers are expanded
syn region  sdFilepathFmt   contained start=/\ze\%(\/\|%[cCdDEfhIJLPrRsStTVyY]\)/ skip=/\\$/ end=/$/ contains=@sdFormat,sdDotDotErr,@sdCont
" sdFilename: a single file name
syn match   sdFilename      contained /[^/[:space:]]\%([^/]*[^/[:space:]]\)\=\S\@!/
" sdFileList: whitespace-separated list of absolute paths, which can be quoted
let s:abs = '\%(\/\|%[cCdDEfhIJLPrRsStTVyY]\)'
let s:pathword = '\%(' .. s:abs .. s:rest .. '\|"' .. s:abs .. '\%([^"\\]\|\\.\)*"' .. s:rest .. '\|' .. "'" .. s:abs .. "\\%([^'\\\\]\\|\\\\.\\)*'" .. s:rest .. '\)'
exe 'syn match sdFileItem   contained /' .. s:pathword .. s:end .. '/ contains=@sdFormat,sdDotDotErr'
syn region  sdFileList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdFileItem,@sdList

" --- Unit names ---
" Source: src/basic/unit-name.c — unit_name_is_valid()
let s:unitchar = '\%([A-Za-z0-9:_.\\-]\|%[%A-Za-z]\)'
let s:unitname = s:unitchar .. '\+\%(@\%(' .. s:unitchar .. '\|@\)*\)\='
exe 'syn match sdUnitName   contained /' .. s:unitname .. '\.\%(service\|socket\|target\|device\|mount\|automount\|swap\|timer\|path\|slice\|scope\)' .. s:end .. '/ contains=@sdFormat'
" the suffix may be a part of a specifier
exe 'syn match sdUnitName   contained /\%(' .. s:unitchar .. '\|@\)*%[nNiIjJpP]\%(' .. s:unitchar .. '\|@\)*' .. s:end .. '/ contains=@sdFormat'
syn region  sdUnitList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdUnitName,@sdList

" --- Users ---
" Source: src/basic/user-util.c — valid_user_group_name()
exe 'syn match sdUser       contained /\%(\%(-\d\+\|0\d\+\|65535\|4294967295\)\S\@!\)\@!\%([^[:space:]:\/%\\]\|\\\S\|%\a\)\+' .. s:end .. '/ contains=@sdFormat'
syn region  sdUserList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdUser,@sdList

" --- Environment ---
" Source: src/basic/env-util.c — env_name_is_valid(), env_assignment_is_valid()
syn match   sdEnvName       contained /\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*\S\@!/ contains=@sdFormat
syn region  sdEnvNameList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEnvName,@sdList
syn match   sdEnvDef        contained /\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*=/he=e-1 contains=@sdFormat nextgroup=sdEnvVal
exe 'syn match sdEnvVal     contained /' .. s:rest .. '/ contains=@sdFormat,sdEscape,sdEscapeErr'
syn region  sdEnvQuoted     contained start=/"\ze\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*=/ skip=/\\\\\|\\"/ end=/"/ contains=sdEnvQuotedDef,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn region  sdEnvQuoted     contained start=/'\ze\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*=/ skip=/\\\\\|\\'/ end=/'/ contains=sdEnvQuotedDef,@sdFormat,sdEscape,sdEscapeErr,@sdCont
syn match   sdEnvQuotedDef  contained /["']\@1<=\%(\w\|%\a\)\+=/he=e-1 contains=@sdFormat
syn region  sdEnvDefs       contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdEnvDef,sdEnvQuoted,@sdList

" --- Resource limits ---
" Source: src/basic/rlimit-util.c — rlimit_parse()
exe 'syn match sdRlimit     contained /\%(infinity\|+\=' .. s:uint .. '\)\%(:\%(infinity\|+\=' .. s:uint .. '\)\)\=\S\@!/'
exe 'syn match sdRlimitSize contained /\%(infinity\|+\=' .. s:size .. '\)\%(:\%(infinity\|+\=' .. s:size .. '\)\)\=\S\@!/'
let s:time = '+\=\%(infinity\|' .. s:num .. '\%(\s*' .. s:units .. '\)\=\%(\s*' .. s:num .. '\%(\s*' .. s:units .. '\)\=\)*\)'
exe 'syn match sdRlimitTime contained /' .. s:time .. '\%(:' .. s:time .. '\)\=\S\@!/'
syn match   sdRlimitNice    contained /\%(+\%(1\=\d\|20\)\|-\%(1\=\d\|20\)\|0*\%([1-3]\=\d\|40\)\)\%(:\%(+\%(1\=\d\|20\)\|-\%(1\=\d\|20\)\|0*\%([1-3]\=\d\|40\)\)\)\=\S\@!/

" --- CPU sets ---
" Source: src/shared/cpu-set-util.c — parse_cpu_set()
"   the indices are limited by CPU_SET_MAX_NCPU
let s:cpu = '+\=0*\%(819[01]\|81[0-8]\d\|80\d\d\|[1-7]\d\{3}\|\d\{1,3}\)'
let s:cpus = s:cpu .. '\%(-' .. s:cpu .. '\)\='
exe 'syn match sdCPUSet     contained /' .. s:cpus .. '\%([,[:space:]]\+' .. s:cpus .. '\)*,*\S\@!/'

" --- Hashes and identifiers ---
syn match   sdBase64        contained /[A-Za-z0-9+/_-]\+=\{,2}\S\@!/
" Source: src/libsystemd/sd-id128/id128-util.c — id128_from_string_nonzero()
syn match   sdUUID          contained /\%(\x\{32}\|\x\{8}-\x\{4}-\x\{4}-\x\{4}-\x\{12}\)\S\@!/

" --- Documentation URIs ---
" Source: src/basic/web-util.c — documentation_url_is_valid()
syn match   sdDocUri        contained /\%(https\=:\/\/\|file:\/\|info:\|man:\)[^[:space:]\\]\+/
syn region  sdDocUriList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDocUri,@sdList

" === 3. Voluminous keyword lists ===

" see signal(7)
" Source: src/basic/signal-util.c — signal_from_string()
"   SIGRTMIN and SIGRTMAX can be followed by an offset
syn keyword sdSignalName contained HUP INT QUIT ILL TRAP ABRT BUS FPE KILL USR1 SEGV USR2 PIPE ALRM TERM STKFLT CHLD CONT STOP TSTP TTIN TTOU URG XCPU XFSZ VTALRM PROF WINCH IO PWR SYS
syn keyword sdSignalName contained SIGHUP SIGINT SIGQUIT SIGILL SIGTRAP SIGABRT SIGBUS SIGFPE SIGKILL SIGUSR1 SIGSEGV SIGUSR2 SIGPIPE SIGALRM SIGTERM SIGSTKFLT SIGCHLD SIGCONT SIGSTOP SIGTSTP SIGTTIN SIGTTOU SIGURG SIGXCPU SIGXFSZ SIGVTALRM SIGPROF SIGWINCH SIGIO SIGPWR SIGSYS
syn match   sdSignalName contained /\%(SIG\)\=RT\%(MIN\%(+\d\+\)\=\|MAX\%(-\d\+\)\=\)\S\@!/
syn match   sdSignalName contained /+\=0*\%([1-9]\|[1-5]\d\|6[0-4]\)\S\@!/

" see capabilities(7)
"   - generated with `systemd-analyze capability`
" Source: src/basic/capability-list.c — capability_from_name()
syn case ignore
syn keyword sdCapName contained CAP_CHOWN CAP_DAC_OVERRIDE CAP_DAC_READ_SEARCH CAP_FOWNER CAP_FSETID CAP_KILL CAP_SETGID CAP_SETUID CAP_SETPCAP CAP_LINUX_IMMUTABLE CAP_NET_BIND_SERVICE CAP_NET_BROADCAST CAP_NET_ADMIN CAP_NET_RAW CAP_IPC_LOCK CAP_IPC_OWNER CAP_SYS_MODULE CAP_SYS_RAWIO CAP_SYS_CHROOT CAP_SYS_PTRACE CAP_SYS_PACCT CAP_SYS_ADMIN CAP_SYS_BOOT CAP_SYS_NICE CAP_SYS_RESOURCE CAP_SYS_TIME CAP_SYS_TTY_CONFIG CAP_MKNOD CAP_LEASE CAP_AUDIT_WRITE CAP_AUDIT_CONTROL CAP_SETFCAP CAP_MAC_OVERRIDE CAP_MAC_ADMIN CAP_SYSLOG CAP_WAKE_ALARM CAP_BLOCK_SUSPEND CAP_AUDIT_READ CAP_PERFMON CAP_BPF CAP_CHECKPOINT_RESTORE
syn case match
" capabilities may be specified by number, too
syn match   sdCapName     contained /+\=0*\%([1-5]\=\d\|6[0-2]\)\S\@!/
syn region  sdCapNameList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdCapName,@sdList

" see systemd.unit(5), ConditionArchitecture=
"   - generated with `systemd-analyze architectures`
" Source: src/basic/architecture.c — architecture_table[]
syn keyword sdArch         contained alpha arc arc-be arm arm64 arm64-be arm-be cris ia64 loongarch64 m68k mips mips64 mips64-le mips-le nios2 parisc parisc64 ppc ppc64 ppc64-le ppc-le riscv32 riscv64 s390 s390x sh sh64 sparc sparc64 tilegx x86 x86-64
syn keyword sdArchNative   contained native

" see systemd.unit(5), ConditionVirtualization=
"   - generated with `systemd-detect-virt --list`
" Source: src/basic/virt.c — virtualization_table[]
syn keyword sdVirtType     contained none kvm amazon qemu bochs xen uml vmware oracle microsoft zvm parallels bhyve qnx acrn powervm apple sre google vm-other systemd-nspawn lxc-libvirt lxc openvz docker podman rkt wsl proot pouch container-other
" Source: src/shared/condition.c — condition_test_virtualization()
syn keyword sdVirtClass    contained vm container private-users

" see errno(3)
"   - generated with `errno --list`
syn case ignore
syn keyword sdErrno        contained EPERM ENOENT ESRCH EINTR EIO ENXIO E2BIG ENOEXEC EBADF ECHILD EAGAIN ENOMEM EACCES EFAULT ENOTBLK EBUSY EEXIST EXDEV ENODEV ENOTDIR EISDIR EINVAL ENFILE EMFILE ENOTTY ETXTBSY EFBIG ENOSPC ESPIPE EROFS EMLINK EPIPE EDOM ERANGE EDEADLK ENAMETOOLONG ENOLCK ENOSYS ENOTEMPTY ELOOP EWOULDBLOCK ENOMSG EIDRM ECHRNG EL2NSYNC EL3HLT EL3RST ELNRNG EUNATCH ENOCSI EL2HLT EBADE EBADR EXFULL ENOANO EBADRQC EBADSLT EDEADLOCK EBFONT ENOSTR ENODATA ETIME ENOSR ENONET ENOPKG EREMOTE ENOLINK EADV ESRMNT ECOMM EPROTO EMULTIHOP EDOTDOT EBADMSG EOVERFLOW ENOTUNIQ EBADFD EREMCHG ELIBACC ELIBBAD ELIBSCN ELIBMAX ELIBEXEC EILSEQ ERESTART ESTRPIPE EUSERS ENOTSOCK EDESTADDRREQ EMSGSIZE EPROTOTYPE ENOPROTOOPT EPROTONOSUPPORT ESOCKTNOSUPPORT EOPNOTSUPP EPFNOSUPPORT EAFNOSUPPORT EADDRINUSE EADDRNOTAVAIL ENETDOWN ENETUNREACH ENETRESET ECONNABORTED ECONNRESET ENOBUFS EISCONN ENOTCONN ESHUTDOWN ETOOMANYREFS ETIMEDOUT ECONNREFUSED EHOSTDOWN EHOSTUNREACH EALREADY EINPROGRESS ESTALE EUCLEAN ENOTNAM ENAVAIL EISNAM EREMOTEIO EDQUOT ENOMEDIUM EMEDIUMTYPE ECANCELED ENOKEY EKEYEXPIRED EKEYREVOKED EKEYREJECTED EOWNERDEAD ENOTRECOVERABLE ERFKILL EHWPOISON ENOTSUP
syn case match

" see syslog(3)
" Source: src/basic/syslog-util.c — log_facility_unshifted_table[], log_level_table[]
syn keyword sdSyslogFacil  contained kern user mail daemon auth syslog lpr news uucp cron authpriv ftp local0 local1 local2 local3 local4 local5 local6 local7
syn match   sdSyslogFacil  contained /+\=0*\%(12[0-7]\|1[01]\d\|\d\{1,2}\)\S\@!/
syn keyword sdSyslogLevel  contained emerg alert crit err warning notice info debug
syn match   sdSyslogLevel  contained /+\=0*[0-7]\S\@!/

" --- System calls ---
" see syscalls(2)
"   - generated with `systemd-analyze syscall-filter` (as root)
"   - groups:
"     systemd-analyze syscall-filter \
"       | grep -E '^@'
"   - syscalls:
"     systemd-analyze syscall-filter \
"       | sed -r 's|^#   |    |' \
"       | sed -nr 's|^    (.+)|\1|p' \
"       | grep -E -v '^(@|#)' \
"       | sort -u
syn keyword sdSystemCallGroup contained nextgroup=sdSyscallAction @default @aio @basic-io @chown @clock @cpu-emulation @debug @file-system @io-event @ipc @keyring @memlock @module @mount @network-io @obsolete @pkey @privileged @process @raw-io @reboot @resources @sandbox @setuid @signal @swap @sync @system-service @timer @known
syn keyword sdSystemCallName  contained nextgroup=sdSyscallAction accept accept4 access acct add_key adjtimex afs_syscall alarm arc_gettls arch_prctl arc_settls arc_usr_cmpxchg arm_fadvise64_64 atomic_barrier atomic_cmpxchg_32 bdflush bind bpf break breakpoint brk cachectl cacheflush cachestat capget capset chdir chmod chown chown32 chroot clock_adjtime clock_adjtime64 clock_getres clock_getres_time64 clock_gettime clock_gettime64 clock_nanosleep clock_nanosleep_time64 clock_settime clock_settime64 clone clone3 close close_range connect copy_file_range creat create_module delete_module dipc dup dup2 dup3 epoll_create epoll_create1 epoll_ctl epoll_ctl_old epoll_pwait epoll_pwait2 epoll_wait epoll_wait_old eventfd eventfd2 execv execve execveat exec_with_loader exit exit_group faccessat faccessat2 fadvise64 fadvise64_64 fallocate fanotify_init fanotify_mark fchdir fchmod fchmodat fchmodat2 fchown fchown32 fchownat fchroot fcntl fcntl64 fdatasync fgetxattr file_getattr file_setattr finit_module flistxattr flock fork fremovexattr fsconfig fsetxattr fsmount fsopen fspick fstat fstat64 fstatat fstatat64 fstatfs fstatfs64 fsync ftime ftruncate ftruncate64 futex futex_requeue futex_time64 futex_wait futex_waitv futex_wake futimesat getcpu getcwd getdents getdents64 getdomainname getdtablesize getegid getegid32 geteuid geteuid32 getgid getgid32 getgroups getgroups32 gethostname getitimer get_kernel_syms get_mempolicy getpagesize getpeername getpgid getpgrp getpid getpmsg getppid getpriority getrandom getresgid getresgid32 getresuid getresuid32 getrlimit get_robust_list getrusage getsid getsockname getsockopt get_thread_area gettid gettimeofday get_tls getuid getuid32 getxattr getxattrat getxgid getxpid getxuid gtty idle init_module inotify_add_watch inotify_init inotify_init1 inotify_rm_watch io_cancel ioctl io_destroy io_getevents ioperm io_pgetevents io_pgetevents_time64 iopl ioprio_get ioprio_set io_setup io_submit io_uring_enter io_uring_register io_uring_setup ipc kcmp kern_features kexec_file_load kexec_load keyctl kill landlock_add_rule landlock_create_ruleset landlock_restrict_self lchown lchown32 lgetxattr link linkat listen listmount listns listxattr listxattrat llistxattr _llseek llseek lock lookup_dcookie lremovexattr lseek lsetxattr lsm_get_self_attr lsm_list_modules lsm_set_self_attr lstat lstat64 madvise map_shadow_stack mbind membarrier memfd_create memfd_secret memory_ordering migrate_pages mincore mkdir mkdirat mknod mknodat mlock mlock2 mlockall mmap mmap2 modify_ldt mount mount_setattr move_mount move_pages mprotect mpx mq_getsetattr mq_notify mq_open mq_timedreceive mq_timedreceive_time64 mq_timedsend mq_timedsend_time64 mq_unlink mremap mseal msgctl msgget msgrcv msgsnd msync multiplexer munlock munlockall munmap name_to_handle_at nanosleep newfstat newfstatat _newselect nfsservctl nice old_adjtimex oldfstat oldlstat oldolduname oldstat oldumount olduname open openat openat2 open_by_handle_at open_tree open_tree_attr or1k_atomic osf_fstat osf_fstatfs osf_fstatfs64 osf_getdirentries osf_getdomainname osf_getitimer osf_getrusage osf_getsysinfo osf_gettimeofday osf_lstat osf_mount osf_proplist_syscall osf_select osf_setitimer osf_set_program_attributes osf_setsysinfo osf_settimeofday osf_shmat osf_sigprocmask osf_sigstack osf_stat osf_statfs osf_statfs64 osf_swapon osf_syscall osf_sysinfo osf_usleep_thread osf_utimes osf_utsname osf_wait4 pause pciconfig_iobase pciconfig_read pciconfig_write perfctr perf_event_open personality pidfd_getfd pidfd_open pidfd_send_signal pipe pipe2 pivot_root pkey_alloc pkey_free pkey_mprotect poll ppoll ppoll_time64 prctl pread64 preadv preadv2 prlimit64 process_madvise process_mrelease process_vm_readv process_vm_writev prof profil pselect6 pselect6_time64 ptrace putpmsg pwrite64 pwritev pwritev2 query_module quotactl quotactl_fd read readahead readdir readlink readlinkat readv reboot recv recvfrom recvmmsg recvmmsg_time64 recvmsg remap_file_pages removexattr removexattrat rename renameat renameat2 request_key restart_syscall riscv_flush_icache riscv_hwprobe rmdir rseq rseq_slice_yield rtas rt_sigaction rt_sigpending rt_sigprocmask rt_sigqueueinfo rt_sigreturn rt_sigsuspend rt_sigtimedwait rt_sigtimedwait_time64 rt_tgsigqueueinfo s390_guarded_storage s390_pci_mmio_read s390_pci_mmio_write s390_runtime_instr s390_sthyi sched_get_affinity sched_getaffinity sched_getattr sched_getparam sched_get_priority_max sched_get_priority_min sched_getscheduler sched_rr_get_interval sched_rr_get_interval_time64 sched_set_affinity sched_setaffinity sched_setattr sched_setparam sched_setscheduler sched_yield seccomp security select semctl semget semop semtimedop semtimedop_time64 send sendfile sendfile64 sendmmsg sendmsg sendto setdomainname setfsgid setfsgid32 setfsuid setfsuid32 setgid setgid32 setgroups setgroups32 sethae sethostname setitimer set_mempolicy set_mempolicy_home_node setns setpgid setpgrp setpriority setregid setregid32 setresgid setresgid32 setresuid setresuid32 setreuid setreuid32 setrlimit set_robust_list setsid setsockopt set_thread_area set_tid_address settimeofday set_tls setuid setuid32 setxattr setxattrat sgetmask shmat shmctl shmdt shmget shutdown sigaction sigaltstack signal signalfd signalfd4 sigpending sigprocmask sigreturn sigsuspend socket socketcall socketpair splice spu_create spu_run ssetmask stat stat64 statfs statfs64 statmount statx stime stty subpage_prot swapcontext swapoff swapon switch_endian symlink symlinkat sync sync_file_range sync_file_range2 syncfs syscall _sysctl sys_debug_setcontext sysfs sysinfo syslog sysmips tee tgkill time timer_create timer_delete timerfd timerfd_create timerfd_gettime timerfd_gettime64 timerfd_settime timerfd_settime64 timer_getoverrun timer_gettime timer_gettime64 timer_settime timer_settime64 times tkill truncate truncate64 tuxcall ugetrlimit ulimit umask umount umount2 uname unlink unlinkat unshare uprobe uretprobe uselib userfaultfd usr26 usr32 ustat utime utimensat utimensat_time64 utimes utrap_install vfork vhangup vm86 vm86old vmsplice vserver wait4 waitid waitpid write writev
" Source: src/shared/seccomp-util.c — seccomp_parse_errno_or_action()
syn match   sdSyscallAction   contained /:/ nextgroup=sdErrno,sdSyscallErrnoNum,sdSyscallKill
syn match   sdSyscallErrnoNum contained /+\=0*\%(\d\{1,3}\|[1-3]\d\{3}\|40[0-8]\d\|409[0-5]\)[^[:space:],]\@!/
syn keyword sdSyscallKill     contained kill
syn region  sdSyscallList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSystemCallGroup,sdSystemCallName,sdComma,@sdList

" see address_families(7)
" Source: src/shared/parse-helpers.c — parse_address_families_full()
"   - generated from bits/socket.h
syn keyword sdAddressFamily     contained AF_LOCAL AF_UNIX AF_FILE AF_INET AF_AX25 AF_IPX AF_APPLETALK AF_NETROM AF_BRIDGE AF_ATMPVC AF_X25 AF_INET6 AF_ROSE AF_DECnet AF_NETBEUI AF_SECURITY AF_KEY AF_NETLINK AF_ROUTE AF_PACKET AF_ASH AF_ECONET AF_ATMSVC AF_RDS AF_SNA AF_IRDA AF_PPPOX AF_WANPIPE AF_LLC AF_IB AF_MPLS AF_CAN AF_TIPC AF_BLUETOOTH AF_IUCV AF_RXRPC AF_ISDN AF_PHONET AF_IEEE802154 AF_CAIF AF_ALG AF_NFC AF_VSOCK AF_KCM AF_QIPCRTR AF_SMC AF_XDP AF_MCTP
syn region  sdAddressFamilyList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdAddressFamily,sdComma,@sdList
syn match   sdAddressFamilyNone contained /none\S\@!/

" === 4. Partitions and image policies ===

" Source: src/shared/gpt.c — gpt_partition_type_table[], partition_name_expand()
let s:arch = '\%(alpha\|arc\|arm\|armv7l\|arm64\|aarch64\|ia64\|loongarch64\|loong64\|mips\|mips64\|mips-le\|mipsel\|mips64-le\|mips64el\|parisc\|hppa\|ppc\|ppc64\|ppc64-le\|ppc64le\|ppc64el\|riscv32\|riscv64\|s390\|s390x\|tilegx\|x86\|i[3-6]86\|x86-64\|x86_64\|amd64\)'
let s:verity = '\%(-verity\%(-sig\)\=\|-vty\|-vsig\)\='
exe 'syn match sdGPTType        contained /\%(root\|usr\)\%(-secondary\|-' .. s:arch .. '\)\=' .. s:verity .. '\S\@!/'
exe 'syn match sdGPTType        contained /\%(root\|usr\)' .. s:verity .. '2\S\@!/'
syn match   sdGPTType        contained /\%(esp\|xbootldr\|swap\|home\|srv\|var\|tmp\|user-home\|linux-generic\)\S\@!/

" --- Image policies: see systemd.image-policy(7) ---
" Source: src/shared/gpt.c — partition_designator_table[]
let s:designator = '\%(\%(root\|usr\)\%(-verity\%(-sig\)\=\|-vty\|-vsig\)\=\|home\|srv\|esp\|xbootldr\|swap\|tmp\|var\)'
" Source: src/shared/image-policy.c — image_policy_from_string()
syn match   sdImagePolicyAll   contained /[-*~]\S\@!/
exe 'syn match sdImagePolicyPart  contained /\%(' .. s:designator .. '\)\=\s*=\s*/ contains=sdImagePolicyOp nextgroup=sdImagePolicyFlag'
syn match   sdImagePolicyFlag  contained /\%(verity\|signed\|encrypted\%(withintegrity\)\=\|unprotected\|unused\|absent\|open\|ignore\|read-only-o\%(n\|ff\)\|growfs-o\%(n\|ff\)\|btrfs\|erofs\|ext4\|f2fs\|squashfs\|vfat\|xfs\)\%([+:]\|\_s\)\@=/ nextgroup=sdImagePolicyPlus,sdImagePolicySep skipwhite
syn match   sdImagePolicyPlus  contained /+\s*/ nextgroup=sdImagePolicyFlag
syn match   sdImagePolicySep   contained /:\s*/ nextgroup=sdImagePolicyPart
syn match   sdImagePolicyOp    contained /=/
syn cluster sdImagePolicy      contains=sdImagePolicyAll,sdImagePolicyPart

" === 5. Network addresses and names ===

" Source: src/basic/in-addr-util.c
let s:octet = '\%(25[0-5]\|2[0-4]\d\|1\d\d\|[1-9]\=\d\)'
let s:ipv4 = s:octet .. '\%(\.' .. s:octet .. '\)\{3}'
let s:h = '\x\{1,4}'
let s:ipv6 = '\%(' .. join([
	\ '\%(' .. s:h .. ':\)\{7}' .. s:h,
	\ '\%(' .. s:h .. ':\)\{6}' .. s:ipv4,
	\ '\%(' .. s:h .. ':\)\{1,5}\%(:' .. s:h .. '\)\{,4}:' .. s:ipv4,
	\ '::\%(' .. s:h .. ':\)\{,5}' .. s:ipv4,
	\ '\%(' .. s:h .. ':\)\{1,6}:' .. s:h,
	\ '\%(' .. s:h .. ':\)\{1,5}\%(:' .. s:h .. '\)\{1,2}',
	\ '\%(' .. s:h .. ':\)\{1,4}\%(:' .. s:h .. '\)\{1,3}',
	\ '\%(' .. s:h .. ':\)\{1,3}\%(:' .. s:h .. '\)\{1,4}',
	\ '\%(' .. s:h .. ':\)\{1,2}\%(:' .. s:h .. '\)\{1,5}',
	\ s:h .. ':\%(:' .. s:h .. '\)\{1,6}',
	\ ':\%(:' .. s:h .. '\)\{1,7}',
	\ '\%(' .. s:h .. ':\)\{1,7}:',
	\ '::',
	\ ], '\|') .. '\)'
let s:len4 = '\%(3[0-2]\|[12]\=\d\)'
let s:len6 = '\%(12[0-8]\|1[01]\d\|[1-9]\=\d\)'
exe 'syn match sdIPv4Address contained /' .. s:ipv4 .. s:end .. '/'
exe 'syn match sdIPv6Address contained /' .. s:ipv6 .. s:end .. '/'
exe 'syn match sdIPv4Prefix  contained /' .. s:ipv4 .. '\/' .. s:len4 .. s:end .. '/'
exe 'syn match sdIPv6Prefix  contained /' .. s:ipv6 .. '\/' .. s:len6 .. s:end .. '/'
syn cluster sdIPAddress      contains=sdIPv4Address,sdIPv6Address
syn cluster sdIPPrefix       contains=sdIPv4Prefix,sdIPv6Prefix

" ADDRESS[:PORT][%IFNAME][#SERVERNAME], see systemd-resolved.service(8)
" Source: src/shared/socket-netlink.c — in_addr_port_ifindex_name_from_string_auto()
let s:notifname = '\%(\%(+\=\d\+\|0[xXbBoO]\x\+\|all\|default\|\.\.\=\)\S\@!\)\@!'
let s:ifname = '[!-$&-.0-9;-~]\{1,15}'
let s:port = '\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|[1-9]\d\{,3}\)'
let s:servername = '\%(#[A-Za-z0-9._-]\+\)\='
exe 'syn match sdDNSServer   contained /' .. s:ipv4 .. '\%(:' .. s:port .. '\)\=\%(%[!"$&-.0-9;-~]\{1,15}\)\=' .. s:servername .. s:end .. '/'
exe 'syn match sdDNSServer   contained /' .. s:ipv6 .. '\%(%[!"$&-.0-9;-~]\{1,15}\)\=' .. s:servername .. s:end .. '/'
exe 'syn match sdDNSServer   contained /\[' .. s:ipv6 .. '\]\%(:' .. s:port .. '\)\=\%(%[!"$&-.0-9;-~]\{1,15}\)\=' .. s:servername .. s:end .. '/'
syn region  sdDNSServerList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDNSServer,@sdList

" Source: src/basic/parse-util.c — parse_ip_port(), parse_ip_port_range()
exe 'syn match sdPort        contained /+\=0*' .. s:port .. '\S\@!/'
exe 'syn match sdPortRange   contained /+\=0*' .. s:port .. '\%(-+\=0*' .. s:port .. '\)\=\S\@!/'
" Source: src/basic/socket-util.c — ifname_valid_full()
"   a name must not be a number, or one of the names used by the kernel in sysctls
exe 'syn match sdIfname      contained /' .. s:notifname .. s:ifname .. s:end .. '/'
exe 'syn match sdIfnameAlt   contained /' .. s:notifname .. '[!-$&-.0-9;-~]\+' .. s:end .. '/'
" Source: src/basic/ether-addr-util.c — parse_ether_addr()
let s:ether = '\%(\x\{1,2}\%(:\x\{1,2}\)\{5}\|\x\{1,2}\%(-\x\{1,2}\)\{5}\|\x\{1,4}\%(\.\x\{1,4}\)\{2}\)'
exe 'syn match sdEtherAddr   contained /' .. s:ether .. s:end .. '/'
syn region  sdEtherAddrList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdEtherAddr,@sdList
" Source: src/basic/hostname-util.c — hostname_is_valid()
syn match   sdHostname       contained /[A-Za-z0-9]\%([A-Za-z0-9-]*[A-Za-z0-9]\)\=\%(\.[A-Za-z0-9]\%([A-Za-z0-9-]*[A-Za-z0-9]\)\=\)*\S\@!/
" Source: src/shared/dns-domain.c — dns_name_is_valid()
syn match   sdDomain         contained /\%(\.\S\@!\|\%([^.[:space:]\\]\|\\\S\)\{1,63}\%(\.\%([^.[:space:]\\]\|\\\S\)\{1,63}\)*\.\=\)\S\@!/
syn region  sdDomainList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDomain,@sdList
" search domains, and routing domains with the '~' prefix
" Source: src/network/networkd-dns.c, src/resolve/resolved-conf.c — config_parse_domains(), config_parse_search_domains()
syn match   sdRouteDomain       contained /\~\@=\S\+/ contains=sdRouteDomainFlag
syn match   sdRouteDomain       contained /\~\=\*\S\@!/ contains=sdRouteDomainFlag
syn match   sdRouteDomainFlag   contained /\~/
syn region  sdRouteDomainList   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDomain,sdRouteDomain,@sdList

" --- Sockets ---
" Source: src/shared/socket-netlink.c — socket_address_parse()
exe 'syn match sdSocketAddress contained /\%(\d\{1,3}\.\)\{3}\d\{1,3}:' .. s:port .. '\%(%\S\+\)\=\S\@!/'
exe 'syn match sdSocketAddress contained /\[[0-9A-Fa-f:.]*:[0-9A-Fa-f:.]*]:' .. s:port .. '\%(%\S\+\)\=\S\@!/'
syn match   sdSocketAbstract contained /@.\+/ contains=@sdFormat
" Source: src/basic/socket-util.c — socket_address_parse_vsock()
syn match   sdSocketVsock    contained /vsock\%(-stream\|-dgram\|-seqpacket\)\=:\%(\d\+\|-1\|any\|hypervisor\|local\|host\)\=:\d\+\S\@!/

" --- Name resolution ---
" addresses or domain names
syn region  sdServerList        contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDomain,@sdIPAddress,@sdList
" Source: src/shared/resolve-util.c — resolve_support_table[], dns_over_tls_mode_table[], dnssec_mode_table[]
syn keyword sdResolveSupport    contained resolve
syn keyword sdDNSOverTLSMode    contained opportunistic
syn keyword sdDNSSECMode        contained allow-downgrade

" === 6. Conditions: see systemd.unit(5) ===
" The conditions listed here are also used in the [Match] sections of the
" network configuration files.
" Source: src/shared/condition.c

" '|' makes a condition a triggering one, and '!' negates it. The directive
" match includes the flags, so that its nextgroup= can refer to the value type.
syn match   sdConditionFlag  contained /[!|]/

" Source: src/shared/compare-operator.c — parse_compare_operator()
let s:op = '\%(<>\|[<>]=\=\|==\=\|!=\|!\=\$=\)'
exe 'syn match sdCompareOp   contained /' .. s:op .. '/'
" [systemd|kernel|glibc] [OPERATOR] VERSION...
" Source: src/shared/condition.c — condition_test_version()
syn keyword sdVersionSubject contained systemd kernel glibc nextgroup=sdVersionCompare skipwhite
exe 'syn match sdVersionCompare contained /' .. s:op .. '\s*/ contains=sdCompareOp nextgroup=sdVersionNumber'
syn match   sdVersionNumber  contained /[^[:space:]<>=!$]\S*/ contains=@sdFormat nextgroup=sdVersionCompare,sdVersionNumber skipwhite
syn cluster sdVersion        contains=sdVersionSubject,sdVersionCompare,sdVersionNumber
" Source: src/shared/condition.c — condition_test_firmware()
syn keyword sdFirmware       contained uefi device-tree
syn region  sdFirmwareArg    contained matchgroup=sdFirmware start=/device-tree-compatible(/ end=/)$/ oneline
exe 'syn region sdFirmwareArg contained matchgroup=sdFirmware start=/smbios-field(\ze\s*[a-z_]\+\s*' .. s:op .. '/ end=/)$/ contains=sdCompareOp oneline'
" Source: src/shared/condition.c — condition_test_security()
syn keyword sdSecurityType    contained selinux apparmor tomoyo smack ima audit uefi-secureboot tpm2 cvm measured-uki measured-os
" Source: src/shared/condition.c — condition_test_osrelease()
exe 'syn match sdOSReleaseKey contained /\h\w*' .. s:op .. '\S\@=/ contains=sdCompareOp nextgroup=sdOSReleaseVal'
exe 'syn match sdOSReleaseKey contained /["' .. "'" .. ']\h\w*' .. s:op .. '\S\@=/ contains=sdCompareOp nextgroup=sdOSReleaseQuoted'
syn match   sdOSReleaseVal    contained /\S\+/ contains=@sdFormat,sdContinue
syn match   sdOSReleaseQuoted contained /[^"']*["']/ contains=@sdFormat
syn region  sdCondOSRelease   contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdOSReleaseKey,@sdList
" [TAG] PERCENTAGE
" Source: src/shared/condition.c — condition_test_fraction()
syn match   sdCondFractionTag contained /\S\+\s\+/ nextgroup=sdPermyriad
" Source: src/shared/creds-util.c — credential_name_valid(), credential_glob_valid()
syn match   sdCredentialName contained /[^/:[:space:]]\%([^/:]*[^/:[:space:]]\)\=\S\@!/ contains=@sdFormat
" Source: src/shared/object-tags.c — object_tag_is_valid()
syn match   sdTag            contained /\%([A-Za-z0-9]\|%\a\)\%(\%([A-Za-z0-9.-]\|%\a\)*\%([A-Za-z0-9]\|%\a\)\)\=\%(=\%([A-Za-z0-9.=-]\|%\a\)*\)\=\S\@!/ contains=@sdFormat
syn region  sdTagList        contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdTag,@sdList

" === 7. Execution environment: see systemd.exec(5) ===

" Source: src/shared/securebits-util.c — secure_bits_from_string()
syn keyword sdSecureBits    contained keep-caps keep-caps-locked noroot noroot-locked no-setuid-fixup no-setuid-fixup-locked no-cap-ambient-raise no-cap-ambient-raise-locked exec-restrict-file exec-restrict-file-locked exec-deny-interactive exec-deny-interactive-locked
syn region  sdSecureBitList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSecureBits,@sdList
" Source: src/shared/numa-util.c — mpol_table[]
syn keyword sdNUMAPolicy    contained default preferred bind interleave local preferred-many weighted-interleave
syn keyword sdNUMAMaskAll   contained all
" Source: src/shared/seccomp-util.c — seccomp_arch_from_string()
syn keyword sdSyscallArch     contained native x86 x86-64 x32 arm arm64 loongarch64 mips mips64 mips64-n32 mips-le mips64-le mips64-le-n32 parisc parisc64 ppc ppc64 ppc64-le riscv64 s390 s390x
syn region  sdSyscallArchList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSyscallArch,@sdList
" Source: src/core/cgroup.c — cgroup_pressure_watch_table[]
syn keyword sdPressureWatch   contained auto skip
" Source: src/core/emergency-action.c — emergency_action_table[]
syn keyword sdEmergencyAction contained none exit exit-force reboot reboot-force reboot-immediate poweroff poweroff-force poweroff-immediate soft-reboot soft-reboot-force kexec kexec-force halt halt-force halt-immediate
" Source: src/core/unit.c — oom_policy_table[]
syn keyword sdOOMPolicy    contained continue stop kill

" === 8. Values with specifiers ===

" If a value contains a specifier, it is not possible to tell whether it is
" valid. This takes precedence over all value types defined above, so it can
" be added to nextgroup= of the directives which expand specifiers.
syn region  sdSpecifiers     contained start=/\ze\S\=.*%\a/ skip=/\\$/ end=/$/ contains=@sdFormat,@sdCont

" zero is not valid where a positive value is required, this overrides the types above
syn match   sdZeroErr       contained /+\=0\+[KMGTPEB]\=\S\@!/

" === 9. Highlight definitions ===

" --- Base highlights ---
hi def link sdComment         Comment
hi def link sdContComment     Comment
hi def link sdTodo            Todo
hi def link sdHeader          Type
hi def link sdHeaderErr       Error
hi def link sdZeroErr         Error
hi def link sdErr             Error
hi def link sdKeyErr          Error
hi def link sdKeyExt          PreProc
hi def link sdKey             Statement
hi def link sdValue           Constant
hi def link sdSymbol          Special
hi def link sdContinue        Special
hi def link sdFormatStr       Special
hi def link sdFormatErr       Error
hi def link sdEscape          Special
hi def link sdEscapeErr       Error
hi def link sdDotDotErr       Error
hi def link sdUnitName        PreProc
hi def link sdEnvDef          Identifier
hi def link sdEnvQuotedDef    Identifier
hi def link sdOSReleaseKey    Identifier

" --- Value links ---
hi def link sdBool            sdValue
hi def link sdBoolWord        sdValue
hi def link sdInfinity        sdValue
hi def link sdUInt            sdValue
hi def link sdInt             sdValue
hi def link sdByteVal         sdValue
hi def link sdUInt16          sdValue
hi def link sdOctal           sdValue
hi def link sdPermyriad       sdValue
hi def link sdPermyriadAny    sdValue
hi def link sdDatasize        sdValue
hi def link sdDuration        sdValue
hi def link sdDurationNSec    sdValue
hi def link sdCalWeekday      sdValue
hi def link sdCalShorthand    sdValue
hi def link sdCalNum          sdValue
hi def link sdCalTZ           sdValue
hi def link sdCalTimestamp    sdValue
hi def link sdRlimit          sdValue
hi def link sdRlimitSize      sdValue
hi def link sdRlimitTime      sdValue
hi def link sdRlimitNice      sdValue
hi def link sdCPUSet          sdValue
hi def link sdBase64          sdValue
hi def link sdUUID            sdValue
hi def link sdDocUri          sdValue
hi def link sdSignalName      sdValue
hi def link sdCapName         sdValue
hi def link sdArch            sdValue
hi def link sdArchNative      sdValue
hi def link sdVirtType        sdValue
hi def link sdVirtClass       sdValue
hi def link sdErrno           sdValue
hi def link sdSyslogFacil     sdValue
hi def link sdSyslogLevel     sdValue
hi def link sdSystemCallGroup sdValue
hi def link sdSystemCallName  sdValue
hi def link sdSyscallErrnoNum sdValue
hi def link sdSyscallKill     sdValue
hi def link sdAddressFamily   sdValue
hi def link sdAddressFamilyNone sdValue
hi def link sdOOMScoreAdj     sdValue
hi def link sdGPTType         sdValue
hi def link sdImagePolicyAll  sdValue
hi def link sdImagePolicyPart Identifier
hi def link sdImagePolicyFlag sdValue
hi def link sdIPv4Address     sdValue
hi def link sdIPv6Address     sdValue
hi def link sdIPv4Prefix      sdValue
hi def link sdIPv6Prefix      sdValue
hi def link sdDNSServer       sdValue
hi def link sdPort            sdValue
hi def link sdPortRange       sdValue
hi def link sdEtherAddr       sdValue
hi def link sdVersionSubject  sdValue
hi def link sdVersionNumber   sdValue
hi def link sdFirmware        sdValue
hi def link sdSecurityType    sdValue
hi def link sdSocketAddress   sdValue
hi def link sdSocketVsock     sdValue
hi def link sdResolveSupport  sdValue
hi def link sdDNSOverTLSMode  sdValue
hi def link sdDNSSECMode      sdValue
hi def link sdSecureBits      sdValue
hi def link sdNUMAPolicy      sdValue
hi def link sdNUMAMaskAll     sdValue
hi def link sdSyscallArch     sdValue
hi def link sdPressureWatch   sdValue
hi def link sdEmergencyAction sdValue
hi def link sdOOMPolicy       sdValue

" --- Symbol links ---
hi def link sdCalSym          sdSymbol
hi def link sdCalWeekSep      sdSymbol
hi def link sdConditionFlag   sdSymbol
hi def link sdCompareOp       sdSymbol
hi def link sdImagePolicyOp   sdSymbol
hi def link sdDashFlag        sdSymbol
hi def link sdInvertFlag      sdSymbol
hi def link sdColon           sdSymbol
hi def link sdComma           sdSymbol
hi def link sdRouteDomainFlag sdSymbol
hi def link sdSyscallAction   sdSymbol
hi def link sdImagePolicyPlus sdSymbol
hi def link sdImagePolicySep  sdSymbol

let &cpo = s:cpo_save
unlet s:cpo_save
