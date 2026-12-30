" Filename:     ukifyconf.vim
" Purpose:      Vim syntax file
" Language:     ukify configuration files (uki.conf), see ukify(1)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case match
syn iskeyword @,48-57,_,-
syn sync fromstart

" === 1. Line grammar ===
" These files are not read by the parser that is used for the other systemd
" configuration files, but by the 'configparser' module of Python:
"   - values are continued on the following lines if those are indented, until
"     the next empty line or comment
"   - a comment may follow a value, if it is separated with whitespace
" Source: src/ukify/ukify.py — apply_config()

syn match   ukifyErr       /\S\+/
syn keyword ukifyTodo      contained TODO XXX FIXME NOTE
syn match   ukifyComment   /\%(^\|\s\)\@1<=#.*/ contains=ukifyTodo,@Spell

syn cluster ukifyLine      contains=ukifyErr,ukifyComment

" === 2. Value types ===

syn region  ukifyString    contained start=/\S/ end=/$\n\%(\s\+[^[:space:]#]\)\@!/ contains=ukifyComment
" the contents, or a path to the file
syn match   ukifyAtPath    contained /@\ze\S/ nextgroup=ukifyPath
syn match   ukifyPath      contained /[^#[:space:]]\%(\s\@1<!#\|[^#]\)\{-}\ze\s*\%(\s#.*\)\=$/
" several paths, separated with whitespace
syn region  ukifyPathList  contained start=/\S/ end=/$\n\%(\s\+[^[:space:]#]\)\@!/ contains=ukifyComment

" Source: src/ukify/ukify.py — ConfigItem.parse_boolean()
syn match   ukifyBool      contained /\c\%(1\|true\|yes\|y\|t\|on\|0\|false\|no\|n\|f\|off\)\S\@!/
syn match   ukifyInt       contained /[-+]\=\d\+\%(_\d\+\)*\S\@!/
syn keyword ukifyEFIArch   contained ia32 x64 arm aa64 riscv32 riscv64 loongarch32 loongarch64
syn keyword ukifySignTool  contained sbsign pesign systemd-sbsign

" separators, and anything that is not matched by the items below
syn match   ukifyPhaseErr  contained /[^[:space:],:]\+\|[,:]/
syn match   ukifyBankOther contained /[^[:space:],#]\+/
syn match   ukifyComma     contained /,\ze\s*\%([^[:space:],#]\|$\|#\)/

" see systemd-measure(1), --bank=
syn keyword ukifyBank      contained sha1 sha256 sha384 sha512
syn region  ukifyBankList  contained start=/\S/ end=/$\n\%(\s\+[^[:space:]#]\)\@!/ contains=ukifyBank,ukifyComma,ukifyBankOther,ukifyComment

" see systemd-measure(1), --phase=
" Source: src/ukify/ukify.py — KNOWN_PHASES
syn match   ukifyPhase     contained /[=,:[:space:]]\@1<=\%(enter-initrd\|leave-initrd\|sysinit\|ready\|shutdown\|final\)[^[:space:],:]\@!/
syn match   ukifyColon     contained /[^=,:[:space:]]\@1<=:\ze[^[:space:],:]/
syn region  ukifyPhaseList contained start=/\S/ end=/$\n\%(\s\+[^[:space:]#]\)\@!/ contains=ukifyPhaseErr,ukifyPhase,ukifyColon,ukifyComma,ukifyComment

" === 3. [UKI] ===
" The settings are listed in the same order as in the manual page.
" Source: src/ukify/ukify.py — CONFIG_ITEMS

syn match  ukifyHeaderErr  /^\s*\[.*/ contains=ukifyComment
syn region ukifyUKIBlock matchgroup=ukifyHeader start=/^\[UKI\]/ end=/^\[/me=s-1 fold contains=ukifyUKIKey,@ukifyLine
syn match ukifyUKIKey contained /^\%(Linux\|Microcode\|Splash\|DeviceTree\|HWIDs\|PCRPKey\|Stub\|SecureBootCertificateDir\)\s*=/ nextgroup=ukifyPath skipwhite
syn match ukifyUKIKey contained /^\%(OSRelease\|Cmdline\|SBAT\|Profile\|PCRSig\)\s*=/ nextgroup=ukifyAtPath,ukifyString skipwhite
syn match ukifyUKIKey contained /^\%(Firmware\|Uname\|SecureBootPrivateKey\|SecureBootCertificate\|SecureBootCertificateCommonName\|SecureBootCertificateName\|SigningEngine\|SigningProvider\|CertificateProvider\)\s*=/ nextgroup=ukifyString skipwhite
syn match ukifyUKIKey contained /^\%(Initrd\|DeviceTreeAuto\)\s*=/ nextgroup=ukifyPathList skipwhite skipnl
syn match ukifyUKIKey contained /^EFIArch\s*=/ nextgroup=ukifyEFIArch skipwhite
syn match ukifyUKIKey contained /^PCRBanks\s*=/ nextgroup=ukifyBankList skipwhite
syn match ukifyUKIKey contained /^\%(SignInitrdPCRs\|SignKernel\)\s*=/ nextgroup=ukifyBool skipwhite
syn match ukifyUKIKey contained /^SecureBootSigningTool\s*=/ nextgroup=ukifySignTool skipwhite
syn match ukifyUKIKey contained /^SecureBootCertificateValidity\s*=/ nextgroup=ukifyInt skipwhite

" === 4. [PCRSignature:NAME] ===

syn region ukifyPCRSignatureBlock matchgroup=ukifyHeader start=/^\[PCRSignature:[^]:]\+\]/ end=/^\[/me=s-1 fold contains=ukifyPCRSignatureKey,@ukifyLine
syn match ukifyPCRSignatureKey contained /^\%(PCRPrivateKey\|PCRPublicKey\|PCRCertificate\|PolicyRef\)\s*=/ nextgroup=ukifyString skipwhite
syn match ukifyPCRSignatureKey contained /^Phases\s*=/ nextgroup=ukifyPhaseList skipwhite skipnl

" === 5. Highlight definitions ===

hi def link ukifyErr             Error
hi def link ukifyHeader          Type
hi def link ukifyHeaderErr       Error
hi def link ukifyPhaseErr        Error
hi def link ukifyTodo            Todo
hi def link ukifyComment         Comment
hi def link ukifyHeader          Type
hi def link ukifyUKIKey          Statement
hi def link ukifyPCRSignatureKey Statement
hi def link ukifyAtPath          Special
hi def link ukifyComma           Delimiter
hi def link ukifyColon           Delimiter
hi def link ukifyBool            Constant
hi def link ukifyInt             Number
hi def link ukifyEFIArch         Constant
hi def link ukifySignTool        Constant
hi def link ukifyBank            Constant
hi def link ukifyPhase           Constant

let b:current_syntax = "ukifyconf"

let &cpo = s:cpo_save
unlet s:cpo_save
