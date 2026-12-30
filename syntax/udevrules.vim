" Vim syntax file
" Language:             udev(7) rules files
" Previous Maintainer:  Nikolai Weibull <now@bitwi.se>
" Last Change:          systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case match
" operators may follow a key without whitespace, so '-' is not a part of a key
syn iskeyword @,48-57,_
syn sync linecont /\\$/
syn sync minlines=20

" === 1. Line grammar ===
" Source: src/udev/udev-rules.c — udev_rules_parse_file(), parse_line()

" anything that is not matched by the items below
syn match   udevrulesErr        /[^[:space:],\\]\+\|\\/

syn keyword udevrulesTodo       contained TODO FIXME XXX NOTE
" There are no comments at the end of a line. Comments between continued lines
" are skipped.
syn match   udevrulesComment    /^\s*#.*/ contains=udevrulesTodo,@Spell
syn match   udevrulesContinue   /\\$/

" A continued line may also be split in the middle of an assignment. This is
" only supported after an operator and within strings.
syn match   udevrulesStrContinue contained /\\\n\%(\s*#.*\n\)*/ contains=udevrulesComment

" === 2. Values ===
" Source: src/udev/udev-rules.c — udev_rule_parse_value()

" Prefixes: 'e' for strings with escape sequences, 'i' for case-insensitive
" matches. In strings without the 'e' prefix, only the quote can be escaped.
syn match   udevrulesStrQuote   contained /\\"/
syn match   udevrulesStrEscErr  contained /\\./
syn match   udevrulesStrEsc     contained /\\\%([abfnrtv\\"'s]\|x\x\x\|u\x\{4}\|U\x\{8}\|[0-3]\o\o\)/

" --- Matches ---
" Source: src/udev/udev-rules.c — token_match_string()

syn cluster udevrulesPatterns   contains=udevrulesPattern,udevrulesPatternSep
syn match   udevrulesPattern    contained /[*?]/
syn region  udevrulesPattern    contained oneline start=/\[[!^]\=\]\=\%([^]"]*\]\)\@=/ end=/\]/ contains=udevrulesPatRange
syn match   udevrulesPatRange   contained /[^[-]-[^]-]/
syn match   udevrulesPatternSep contained /|/

syn region  udevrulesString     contained start=/i\="\%(\%(\\"\|\\\n\%(\s*#.*\n\)*\|[^"]\)*"\)\@=/rs=e+1 skip=/\\"/ end=/"/ contains=udevrulesStrQuote,udevrulesStrContinue,@udevrulesPatterns
syn region  udevrulesString     contained start=/\%(e\|ei\|ie\)"\%(\%(\\\n\%(\s*#.*\n\)*\|\\.\|[^\\"]\)*"\)\@=/rs=e+1 skip=/\\./ end=/"/ contains=udevrulesStrEscErr,udevrulesStrEsc,udevrulesStrContinue,@udevrulesPatterns

" --- Validated matches ---
" If there are no wildcards in the string, then every alternative is checked.
" Source: src/udev/udev-rules.c — verify_token(), verify_match_token()

for [s:name, s:item] in items({
	\ 'Action': '\%(add\|remove\|change\|move\|online\|offline\|bind\|unbind\)',
	\ 'AbsPath': '\%([^|"]*\/\/\|\/\%([^|"/]*\/\)*\.\{1,2}[/|"]\)\@!\/[^|"]*',
	\ 'RelPath': '\%([^|"]*\/\/\|\%([^|"/]*\/\)*\.\{1,2}[/|"]\)\@!\/\@!\%([^|"]\)\+',
	\ 'Filename': '\%(\.\{1,2}[|"]\)\@!\%([^|"/]\)\{1,255}',
	\ 'Ifname': '\%(\%(\d\+\|\.\{1,2}\|all\|default\)[|"]\)\@!\%([^|"/:%[:space:]]\)\{1,15}',
	\ })
  execute 'syn match udevrules' .. s:name .. 'Err contained'
	\ (s:name ==# 'Action' ? '/e\=' : '/[ei]\{,2}') .. '"\%(\%([^"*?[\\]\|\\"\@!\)*"\)\@=\%(\%(\%(' .. s:item .. '\)\=|\)*\%(' .. s:item .. '\)\="\)\@!' .. '[^"]*"/'
endfor
" the 'i' prefix is allowed as well
syn match   udevrulesActionErr  contained /\%(i\|ei\|ie\)"\%(\%([^"*?[\\]\|\\"\@!\)*"\)\@=\c\%(\%(\%(add\|remove\|change\|move\|online\|offline\|bind\|unbind\)\=|\)*\%(add\|remove\|change\|move\|online\|offline\|bind\|unbind\)\="\)\@!\C[^"]*"/

" these properties are never empty
syn match   udevrulesNonEmptyErr contained /[ei]\{,2}"\%(?\*\||*\)"/
" must be specified as 'subsystem'
syn match   udevrulesSubsystemErr contained /[ei]\{,2}"\%(bus\|class\)"/

" --- Substitutions ---
" Source: src/udev/udev-format.c — map[], get_subst_type(), udev_check_format()

syn cluster udevrulesStrSubst   contains=udevrulesStrSubstErr,udevrulesStrVars,udevrulesStrEscapes
syn match   udevrulesStrSubstErr contained /[$%]/
syn match   udevrulesStrVars    contained /\$\$/
syn match   udevrulesStrVars    contained /\$\%(devnode\|tempnode\|kernel\|number\|driver\|devpath\|id\|major\|minor\|parent\|name\|links\|root\|sys\)\%({[^}"]\+}\|{\@!\)/
syn match   udevrulesStrVars    contained /\$result\%({\d\++\=}\|{\@!\)/ contains=udevrulesStrNumber
syn match   udevrulesStrVars    contained /\$\%(attr\|sysfs\){[^}"]\+}/ contains=udevrulesPath
syn match   udevrulesStrVars    contained /\$env{[^}"]\+}/ contains=udevrulesVariable
syn match   udevrulesStrEscapes contained /%%/
syn match   udevrulesStrEscapes contained /%[NkndpbMmPDLrS]\%({[^}"]\+}\|{\@!\)/
syn match   udevrulesStrEscapes contained /%c\%({\d\++\=}\|{\@!\)/ contains=udevrulesStrNumber
syn match   udevrulesStrEscapes contained /%s{[^}"]\+}/ contains=udevrulesPath
syn match   udevrulesStrEscapes contained /%E{[^}"]\+}/ contains=udevrulesVariable
syn match   udevrulesStrNumber  contained /{\@1<=\d\++\=/

syn region  udevrulesEString    contained start=/"\%(\%(\\"\|\\\n\%(\s*#.*\n\)*\|[^"]\)*"\)\@=/rs=e+1 skip=/\\"/ end=/"/ contains=udevrulesStrQuote,udevrulesStrContinue,@udevrulesStrSubst
syn region  udevrulesEString    contained start=/e"\%(\%(\\\n\%(\s*#.*\n\)*\|\\.\|[^\\"]\)*"\)\@=/rs=e+1 skip=/\\./ end=/"/ contains=udevrulesStrEscErr,udevrulesStrEsc,udevrulesStrContinue,@udevrulesStrSubst

syn match   udevrulesEmptyErr   contained /e\=""/
" Source: src/udev/udev-rules.c — parse_token()
syn match   udevrulesNameErr    contained /e\="\%(%k\)\="/

" --- Other types ---

" a number, or a string with substitutions
syn match   udevrulesMode       contained /e\="\%(0*[0-7]\{1,4}\|[^"$%]*[$%][^"]*\)"/ contains=@udevrulesStrSubst
syn match   udevrulesUser       contained /e\="\%([a-zA-Z0-9_][a-zA-Z0-9_.-]*\$\=\|[^"$%]*[$%][^"]*\)"/ contains=@udevrulesStrSubst
syn match   udevrulesLabel      contained /"\%(\\"\|[^"]\)*"\|e"\%(\\.\|[^\\"]\)*"/ contains=udevrulesStrQuote
" the names of properties
" Source: src/libsystemd/sd-device/sd-device.c — device_property_name_is_valid()
syn match   udevrulesPropName   contained /"[A-Za-z0-9_.]\+"\|e"\%([A-Za-z0-9_.]\|\\[^"]\)\+"/

" Source: src/udev/udev-builtin.c — builtins[]
syn match   udevrulesBuiltin    contained /\%("\s*\)\@5<=\%(blkid\|btrfs\|dissect_image\|factory_reset\|hwdb\|input_id\|keyboard\|kmod\|net_driver\|net_id\|net_setup_link\|path_id\|tpm2_id\|uaccess\|usb_id\)[^[:space:]"]\@!/
syn region  udevrulesBuiltinStr contained start=/e\="\%(\s*\%(blkid\|btrfs\|dissect_image\|factory_reset\|hwdb\|input_id\|keyboard\|kmod\|net_driver\|net_id\|net_setup_link\|path_id\|tpm2_id\|uaccess\|usb_id\)\%(\s\+\%(\\"\|\\\n\%(\s*#.*\n\)*\|[^"]\)*\)\="\)\@=/rs=e+1 skip=/\\"/ end=/"/ contains=udevrulesStrQuote,udevrulesStrContinue,udevrulesBuiltin,@udevrulesStrSubst

syn region  udevrulesOptions    contained oneline start=/e\="\%([^"]\+"\)\@=/rs=e+1 end=/"/ contains=udevrulesOption,udevrulesOptionErr
syn match   udevrulesOptionErr  contained /[^"]\+/
syn match   udevrulesOption     contained /\%(dump\%(-json\)\=\|string_escape=\%(none\|replace\)\|db_persist\|\%(no\)\=watch\|static_node=[^"]*\|link_priority=[-+]\=\d\+\)"\@=/ contains=udevrulesOptionValue
syn match   udevrulesOption     contained /log_level=\%([0-7]\|emerg\|alert\|crit\|err\|warning\|notice\|info\|debug\|null\|reset\)"\@=/ contains=udevrulesOptionValue
syn match   udevrulesOptionValue contained /=\@1<=[^"]\+/

" === 3. Operators ===
" The value may be placed on the next line after a line continuation.
" Source: src/udev/udev-rules.c — parse_operator(), parse_token()

syn match   udevrulesRuleTest   contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString
syn match   udevrulesActionTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesActionErr,udevrulesNonEmptyErr
syn match   udevrulesDevpathTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesAbsPathErr,udevrulesNonEmptyErr
syn match   udevrulesKernelTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesRelPathErr,udevrulesNonEmptyErr
syn match   udevrulesSymlinkTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesRelPathErr
syn match   udevrulesNameTest   contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesIfnameErr
syn match   udevrulesSubsystemTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesFilenameErr,udevrulesNonEmptyErr,udevrulesSubsystemErr
syn match   udevrulesDriverTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesFilenameErr
syn match   udevrulesEStringTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesEmptyErr

syn match   udevrulesAttrEq     contained /==\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString
syn match   udevrulesEnvEq      contained /+\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString
syn match   udevrulesNameEq     contained /:\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesNameErr
syn match   udevrulesSymlinkEq  contained /[-+:]\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString
syn match   udevrulesTagEq      contained /[-+]\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesEmptyErr
syn match   udevrulesSecLabelEq contained /+\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesEmptyErr
syn match   udevrulesUserEq     contained /:\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesUser
syn match   udevrulesModeEq     contained /:\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesMode
syn match   udevrulesLabelEq    contained /==\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesLabel
syn match   udevrulesRunEq      contained /[+:]\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesEmptyErr
syn match   udevrulesRunBuiltinEq contained /[+:]\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesBuiltinStr
syn match   udevrulesOptionsEq  contained /[+:]\===\@!\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesOptions,udevrulesEmptyErr
" PROGRAM and IMPORT are matches, but '=', '+=' and ':=' are accepted as well
syn match   udevrulesEStringEq  contained /[=!+:]\==\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesEString,udevrulesEmptyErr
syn match   udevrulesBuiltinEq  contained /[=!+:]\==\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesBuiltinStr
syn match   udevrulesPropNameEq contained /[=!+:]\==\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesPropName

" === 4. Attributes ===
" An attribute directly follows the key, and ends at the first '}'.

syn match   udevrulesPath       contained /[^][{}$%"]\+/
syn match   udevrulesVariable   contained /[^{}$%"]\+/

" KEY{path}
syn cluster udevrulesPathItems  contains=udevrulesPath,udevrulesStrSubstErr,udevrulesPathVars,udevrulesSubsysPath
syn match   udevrulesPathVars   contained /\$\%(\$\|devnode\|tempnode\|kernel\|number\|driver\|devpath\|id\|major\|minor\|result\|parent\|name\|links\|root\|sys\%(fs\)\@!\)\|%[%NkndpbMmcPDLrS]/
" [SUBSYSTEM/KERNEL]ATTRIBUTE
syn match   udevrulesSubsysPath contained /{\@1<=\[[^]/]\+\/[^]]\+\]/
syn region  udevrulesAttrPath   contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%([^}]\+}\)\@=/ end=/}/
	\ contains=@udevrulesPathItems nextgroup=udevrulesRuleTest,udevrulesAttrEq skipwhite
syn region  udevrulesAttrsPath  contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%([^}]\+}\)\@=/ end=/}/
	\ contains=@udevrulesPathItems,udevrulesAttrsPathErr nextgroup=udevrulesRuleTest skipwhite
" these links may not be available in future kernels
syn match   udevrulesAttrsPathErr contained /{\@1<=device\/\|\.\.\//

" ENV{name}
" Source: src/libsystemd/sd-device/sd-device.c — device_property_name_is_valid()
syn region  udevrulesEnvVar     contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%([A-Za-z0-9_.]\+}\)\@=/ end=/}/
	\ contains=udevrulesVariable nextgroup=udevrulesRuleTest,udevrulesEnvEq skipwhite
" properties which cannot be set
" Source: src/libsystemd/sd-device/device-util.c — device_property_can_set()
syn match   udevrulesEnvErr     contained /{\%(ACTION\|SEQNUM\|SYNTH_UUID\|DEVPATH\|DEVPATH_OLD\|SUBSYSTEM\|DEVTYPE\|DRIVER\|MODALIAS\|DEVNAME\|DEVMODE\|DEVUID\|DEVGID\|MAJOR\|MINOR\|DISKSEQ\|PARTN\|IFINDEX\|INTERFACE\|INTERFACE_OLD\|DEVLINKS\|TAGS\|CURRENT_TAGS\|USEC_INITIALIZED\|UDEV_DATABASE_VERSION\|SYNTH_ARG_[A-Za-z0-9_.]*\)}\%(\s*+\===\@!\)\@=/
	\ nextgroup=udevrulesEnvEq skipwhite

syn region  udevrulesConst      contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(\%(arch\|virt\|cvm\)}\)\@=/ end=/}/
	\ contains=udevrulesConstType nextgroup=udevrulesRuleTest skipwhite
syn keyword udevrulesConstType  contained arch virt cvm

syn region  udevrulesTestMode   contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(0*[0-7]\{,4}}\)\@=/ end=/}/
	\ contains=udevrulesTestModeNum nextgroup=udevrulesEStringTest skipwhite
syn match   udevrulesTestModeNum contained /\o\+/

syn region  udevrulesSecModule  contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%([^}]\+}\)\@=/ end=/}/
	\ contains=udevrulesVariable nextgroup=udevrulesSecLabelEq skipwhite

syn keyword udevrulesRunType    contained program builtin
syn region  udevrulesRun        contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(program}\)\@=/ end=/}/
	\ contains=udevrulesRunType nextgroup=udevrulesRunEq skipwhite
syn region  udevrulesRun        contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(builtin}\)\@=/ end=/}/
	\ contains=udevrulesRunType nextgroup=udevrulesRunBuiltinEq skipwhite

syn keyword udevrulesImportType contained program builtin file db cmdline parent
syn region  udevrulesImport     contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(\%(program\|file\|parent\)}\)\@=/ end=/}/
	\ contains=udevrulesImportType nextgroup=udevrulesEStringEq skipwhite
syn region  udevrulesImport     contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(builtin}\)\@=/ end=/}/
	\ contains=udevrulesImportType nextgroup=udevrulesBuiltinEq skipwhite
syn region  udevrulesImport     contained transparent matchgroup=udevrulesDelimiter start=/\k\@1<={\%(\%(db\|cmdline\)}\)\@=/ end=/}/
	\ contains=udevrulesImportType nextgroup=udevrulesPropNameEq skipwhite

" === 5. Keys ===
" The keys are listed in the same order as in the manual page.
" Source: src/udev/udev-rules.c — parse_token()

" --- Match keys ---

syn keyword udevrulesRuleKey    ACTION nextgroup=udevrulesActionTest skipwhite
syn keyword udevrulesRuleKey    DEVPATH nextgroup=udevrulesDevpathTest skipwhite
syn keyword udevrulesRuleKey    KERNEL KERNELS nextgroup=udevrulesKernelTest skipwhite
syn keyword udevrulesRuleKey    SUBSYSTEM nextgroup=udevrulesSubsystemTest skipwhite
syn keyword udevrulesRuleKey    SUBSYSTEMS DRIVER DRIVERS nextgroup=udevrulesDriverTest skipwhite
syn keyword udevrulesRuleKey    ATTRS nextgroup=udevrulesAttrsPath
syn keyword udevrulesRuleKey    CONST nextgroup=udevrulesConst
syn keyword udevrulesRuleKey    TAGS RESULT nextgroup=udevrulesRuleTest skipwhite
syn keyword udevrulesRuleKey    TEST nextgroup=udevrulesTestMode,udevrulesEStringTest skipwhite
syn keyword udevrulesRuleKey    PROGRAM nextgroup=udevrulesEStringEq skipwhite

" --- Match and assignment keys ---

syn keyword udevrulesAssignKey  NAME nextgroup=udevrulesNameTest,udevrulesNameEq skipwhite
syn keyword udevrulesAssignKey  SYMLINK nextgroup=udevrulesSymlinkTest,udevrulesSymlinkEq skipwhite
syn keyword udevrulesAssignKey  ATTR SYSCTL nextgroup=udevrulesAttrPath
syn keyword udevrulesAssignKey  ENV nextgroup=udevrulesEnvVar,udevrulesEnvErr
syn keyword udevrulesAssignKey  TAG nextgroup=udevrulesRuleTest,udevrulesTagEq skipwhite

" --- Assignment keys ---

syn keyword udevrulesAssignKey  OWNER GROUP nextgroup=udevrulesUserEq skipwhite
syn keyword udevrulesAssignKey  MODE nextgroup=udevrulesModeEq skipwhite
syn keyword udevrulesAssignKey  SECLABEL nextgroup=udevrulesSecModule
syn keyword udevrulesAssignKey  RUN nextgroup=udevrulesRun,udevrulesRunEq skipwhite
syn keyword udevrulesAssignKey  LABEL GOTO nextgroup=udevrulesLabelEq skipwhite
syn keyword udevrulesAssignKey  IMPORT nextgroup=udevrulesImport
syn keyword udevrulesAssignKey  OPTIONS nextgroup=udevrulesOptionsEq skipwhite

" === 6. Highlight definitions ===

hi def link udevrulesTodo       Todo
hi def link udevrulesComment    Comment
hi def link udevrulesContinue   Special
hi def link udevrulesStrContinue udevrulesContinue
hi def link udevrulesRuleKey    Keyword
hi def link udevrulesDelimiter  Delimiter
hi def link udevrulesAssignKey  Identifier
hi def link udevrulesPath       Identifier
hi def link udevrulesPathVars   udevrulesStrVars
hi def link udevrulesSubsysPath SpecialChar
hi def link udevrulesVariable   Identifier
hi def link udevrulesConstType  Type
hi def link udevrulesRunType    Type
hi def link udevrulesImportType Type
hi def link udevrulesTestModeNum Number
" XXX: setting this to Operator makes for extremely intense highlighting.
hi def link udevrulesEq         Normal
hi def link udevrulesRuleTest   udevrulesEq
hi def link udevrulesActionTest udevrulesEq
hi def link udevrulesDevpathTest udevrulesEq
hi def link udevrulesKernelTest udevrulesEq
hi def link udevrulesSymlinkTest udevrulesEq
hi def link udevrulesNameTest   udevrulesEq
hi def link udevrulesSubsystemTest udevrulesEq
hi def link udevrulesDriverTest udevrulesEq
hi def link udevrulesEStringTest udevrulesEq
hi def link udevrulesAttrEq     udevrulesEq
hi def link udevrulesEnvEq      udevrulesEq
hi def link udevrulesNameEq     udevrulesEq
hi def link udevrulesSymlinkEq  udevrulesEq
hi def link udevrulesTagEq      udevrulesEq
hi def link udevrulesSecLabelEq udevrulesEq
hi def link udevrulesUserEq     udevrulesEq
hi def link udevrulesModeEq     udevrulesEq
hi def link udevrulesLabelEq    udevrulesEq
hi def link udevrulesRunEq      udevrulesEq
hi def link udevrulesRunBuiltinEq udevrulesEq
hi def link udevrulesOptionsEq  udevrulesEq
hi def link udevrulesEStringEq  udevrulesEq
hi def link udevrulesBuiltinEq  udevrulesEq
hi def link udevrulesPropNameEq udevrulesEq
hi def link udevrulesString     String
hi def link udevrulesEString    udevrulesString
hi def link udevrulesBuiltinStr udevrulesString
hi def link udevrulesUser       udevrulesString
hi def link udevrulesLabel      udevrulesString
hi def link udevrulesPropName   udevrulesString
hi def link udevrulesOptions    udevrulesString
hi def link udevrulesMode       Number
hi def link udevrulesBuiltin    Function
hi def link udevrulesOption     Type
hi def link udevrulesOptionValue udevrulesString
hi def link udevrulesStrQuote   SpecialChar
hi def link udevrulesStrEsc     SpecialChar
hi def link udevrulesStrEscapes SpecialChar
hi def link udevrulesStrNumber  Number
hi def link udevrulesStrVars    Identifier
hi def link udevrulesPattern    SpecialChar
hi def link udevrulesPatRange   SpecialChar
hi def link udevrulesPatternSep Delimiter
hi def link udevrulesErr        Error
hi def link udevrulesStrEscErr  udevrulesErr
hi def link udevrulesStrSubstErr udevrulesErr
hi def link udevrulesEmptyErr   udevrulesErr
hi def link udevrulesNameErr    udevrulesErr
hi def link udevrulesOptionErr  udevrulesErr
hi def link udevrulesActionErr  udevrulesErr
hi def link udevrulesAbsPathErr udevrulesErr
hi def link udevrulesRelPathErr udevrulesErr
hi def link udevrulesFilenameErr udevrulesErr
hi def link udevrulesIfnameErr  udevrulesErr
hi def link udevrulesNonEmptyErr udevrulesErr
hi def link udevrulesSubsystemErr udevrulesErr
hi def link udevrulesAttrsPathErr udevrulesErr
hi def link udevrulesEnvErr     udevrulesErr

unlet s:name s:item

let b:current_syntax = "udevrules"

let &cpo = s:cpo_save
unlet s:cpo_save
