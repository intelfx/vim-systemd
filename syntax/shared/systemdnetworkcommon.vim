" Filename:     shared/systemdnetworkcommon.vim
" Purpose:      Vim syntax definitions shared by the systemd network configuration files
" Language:     systemd .network, .netdev, and .link files, see systemd.syntax(7)

" This file is loaded with `runtime` from the syntax files of the individual
" formats. It includes shared/systemdcommon.vim.

let s:cpo_save = &cpo
set cpo&vim

runtime syntax/shared/systemdcommon.vim

" specifiers are not expanded in these files, except for a few directives in .link files
syn cluster sdFormat remove=sdFormatErr,sdFormatStr

" === 1. [Match] ===
" see systemd.network(5), systemd.netdev(5), systemd.link(5)

" --- Conditions ---
" These are the same as the ones in systemd.unit(5), but without the prefix.
" Source: src/shared/net-condition.c — config_parse_net_condition()
syn match sdNetConditionKey contained /^\s*Architecture\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdArch,sdArchNative
syn match sdNetConditionKey contained /^\s*Credential\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCredentialName
syn match sdNetConditionKey contained /^\s*Firmware\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFirmware,sdFirmwareArg
syn match sdNetConditionKey contained /^\s*\%(Host\|KernelCommandLine\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdString
syn match sdNetConditionKey contained /^\s*\%(KernelVersion\|Version\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=@sdVersion
syn match sdNetConditionKey contained /^\s*MachineTag\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdTag
syn match sdNetConditionKey contained /^\s*Virtualization\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdVirtType,sdVirtClass,sdBool

" --- Devices ---
" (for .network and .link files)
syn match sdNetMatchKey contained /^\s*\%(MACAddress\|PermanentMACAddress\)\s*=\s*/ nextgroup=sdHwAddrList
syn match sdNetMatchKey contained /^\s*\%(Driver\|Kind\|Path\|Type\)\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdWordList
syn match sdNetMatchKey contained /^\s*Property\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdEnvDefs

" === 3. Value types ===

" Source: src/basic/ether-addr-util.c — parse_hw_addr_full()
"   an address of 4, 6, 16, or 20 bytes, or an IP address
syn match   sdHwAddr         contained /\x\{1,2}\%(\%(:\x\{1,2}\)\{19}\|\%(:\x\{1,2}\)\{15}\|\%(:\x\{1,2}\)\{5}\|\%(:\x\{1,2}\)\{3}\)\S\@!/
syn match   sdHwAddr         contained /\x\{1,2}\%(\%(-\x\{1,2}\)\{19}\|\%(-\x\{1,2}\)\{15}\|\%(-\x\{1,2}\)\{5}\|\%(-\x\{1,2}\)\{3}\)\S\@!/
syn match   sdHwAddr         contained /\x\{1,4}\%(\%(\.\x\{1,4}\)\{9}\|\%(\.\x\{1,4}\)\{7}\|\%(\.\x\{1,4}\)\{1,2}\)\S\@!/
syn region  sdHwAddrList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdHwAddr,@sdIPAddress,@sdList

" Source: src/basic/parse-util.c — parse_mtu()
"   IEC size
syn cluster sdMTU            contains=sdDatasize

" lists of interface names
syn region  sdIfnameList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIfname,@sdList
syn region  sdIfnameAltList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdIfnameAlt,@sdList

" === 4. Highlight definitions ===

hi def link sdNetConditionKey sdKey
hi def link sdNetMatchKey     sdKey

hi def link sdHwAddr         sdValue

let &cpo = s:cpo_save
unlet s:cpo_save
