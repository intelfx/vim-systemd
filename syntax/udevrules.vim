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

" === 3. Operators ===
" The value may be placed on the next line after a line continuation.
" Source: src/udev/udev-rules.c — parse_operator(), parse_token()

syn match   udevrulesRuleTest   contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString
syn match   udevrulesActionTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesActionErr,udevrulesNonEmptyErr
syn match   udevrulesDevpathTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesAbsPathErr,udevrulesNonEmptyErr
syn match   udevrulesKernelTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesRelPathErr,udevrulesNonEmptyErr
syn match   udevrulesSubsystemTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesFilenameErr,udevrulesNonEmptyErr,udevrulesSubsystemErr
syn match   udevrulesDriverTest contained /[=!]=\s*\%(\\\n\%(\s*#.*\n\)*\s*\)\=/ nextgroup=udevrulesString,udevrulesFilenameErr

" === 5. Keys ===
" The keys are listed in the same order as in the manual page.
" Source: src/udev/udev-rules.c — parse_token()

" --- Match keys ---

syn keyword udevrulesRuleKey    ACTION nextgroup=udevrulesActionTest skipwhite
syn keyword udevrulesRuleKey    DEVPATH nextgroup=udevrulesDevpathTest skipwhite
syn keyword udevrulesRuleKey    KERNEL KERNELS nextgroup=udevrulesKernelTest skipwhite
syn keyword udevrulesRuleKey    SUBSYSTEM nextgroup=udevrulesSubsystemTest skipwhite
syn keyword udevrulesRuleKey    SUBSYSTEMS DRIVER DRIVERS nextgroup=udevrulesDriverTest skipwhite
syn keyword udevrulesRuleKey    TAGS RESULT nextgroup=udevrulesRuleTest skipwhite

" === 6. Highlight definitions ===

hi def link udevrulesTodo       Todo
hi def link udevrulesComment    Comment
hi def link udevrulesContinue   Special
hi def link udevrulesStrContinue udevrulesContinue
hi def link udevrulesRuleKey    Keyword
" XXX: setting this to Operator makes for extremely intense highlighting.
hi def link udevrulesEq         Normal
hi def link udevrulesRuleTest   udevrulesEq
hi def link udevrulesActionTest udevrulesEq
hi def link udevrulesDevpathTest udevrulesEq
hi def link udevrulesKernelTest udevrulesEq
hi def link udevrulesSubsystemTest udevrulesEq
hi def link udevrulesDriverTest udevrulesEq
hi def link udevrulesString     String
hi def link udevrulesStrQuote   SpecialChar
hi def link udevrulesStrEsc     SpecialChar
hi def link udevrulesPattern    SpecialChar
hi def link udevrulesPatRange   SpecialChar
hi def link udevrulesPatternSep Delimiter
hi def link udevrulesErr        Error
hi def link udevrulesStrEscErr  udevrulesErr
hi def link udevrulesActionErr  udevrulesErr
hi def link udevrulesAbsPathErr udevrulesErr
hi def link udevrulesRelPathErr udevrulesErr
hi def link udevrulesFilenameErr udevrulesErr
hi def link udevrulesNonEmptyErr udevrulesErr
hi def link udevrulesSubsystemErr udevrulesErr

unlet s:name s:item

let b:current_syntax = "udevrules"

let &cpo = s:cpo_save
unlet s:cpo_save
