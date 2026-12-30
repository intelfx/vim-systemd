" Filename:     kernelinstallconf.vim
" Purpose:      Vim syntax file
" Language:     kernel-install install.conf files, see kernel-install(8)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" Source: src/kernel-install/kernel-install.c — context_resolve_entry_name()
syn clear sdFormatStr
syn match sdFormatStr contained /%[%aABeHlmMoqvwW]/

" === 1. Settings ===
" There are no sections in this file.
" Source: src/shared/kernel-config.c — load_kernel_install_conf()

syn region sdKernelInstallBlock start=/\%^/ end=/\%$/ contains=sdKernelInstallKey,@sdLine
syn match sdKernelInstallKey contained /^\s*MACHINE_ID\s*=\s*/ nextgroup=sdUUID
syn match sdKernelInstallKey contained /^\s*BOOT_ROOT\s*=\s*/ nextgroup=sdFilepath
syn match sdKernelInstallKey contained /^\s*layout\s*=\s*/ nextgroup=sdKernelLayout,sdKernelLayoutName
syn match sdKernelInstallKey contained /^\s*\%(initrd_generator\|uki_generator\)\s*=\s*/ nextgroup=sdKernelGenerator
syn match sdKernelInstallKey contained /^\s*entry_name_format\s*=\s*/ nextgroup=sdFormatted

" The names are passed to the plugins, so other values can be valid as well.
" see kernel-install(8), Environment variables
syn match   sdKernelLayoutName contained /[^[:space:]\\]\+\S\@!/
syn match   sdKernelLayout     contained /\%(bls\|uki\|auto\|other\)\S\@!/
syn match   sdKernelGenerator  contained /[^[:space:]\\]\+\S\@!/

" === 2. Highlight definitions ===

hi def link sdKernelInstallKey sdKey

hi def link sdKernelLayout sdValue

let b:current_syntax = "kernelinstallconf"

let &cpo = s:cpo_save
unlet s:cpo_save
