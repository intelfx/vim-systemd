" Filename:     systemddnssd.vim
" Purpose:      Vim syntax file
" Language:     systemd .dnssd files, see systemd.dnssd(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" Source: src/resolve/resolved-dnssd.c — config_parse_dnssd_name()
syn clear sdFormatStr
syn match sdFormatStr contained /%[%aAbBHmovwW]/

" === 1. [Service] ===
" Source: src/resolve/resolved-dnssd-gperf.gperf

syn region sdDNSSDServiceBlock matchgroup=sdHeader start=/^\s*\[Service\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdDNSSDServiceKey,@sdLine
syn match sdDNSSDServiceKey contained /^\s*Name\s*=\s*/ nextgroup=sdFormatted,sdDNSSDLabelErr
syn match sdDNSSDServiceKey contained /^\s*Type\s*=\s*/ nextgroup=sdDNSSDType
syn match sdDNSSDServiceKey contained /^\s*SubType\s*=\s*/ nextgroup=sdString,sdDNSSDLabelErr
syn match sdDNSSDServiceKey contained /^\s*Port\s*=\s*/ nextgroup=sdPort
syn match sdDNSSDServiceKey contained /^\s*\%(Priority\|Weight\)\s*=\s*/ nextgroup=sdUInt16
syn match sdDNSSDServiceKey contained /^\s*TxtText\s*=\s*/ nextgroup=sdTxtList
syn match sdDNSSDServiceKey contained /^\s*TxtData\s*=\s*/ nextgroup=sdTxtDataList

" _SERVICE._tcp or _SERVICE._udp, see RFC 6763, section 7
" Source: src/shared/dns-domain.c — dnssd_srv_type_is_valid_full()
syn match   sdDNSSDType    contained /\c_\%([a-z0-9-]\{1,15}\.\)\@=\%([0-9-]*[a-z]\)\@=[a-z0-9]\%(-\=[a-z0-9]\)*\._\%(tcp\|udp\)\.\=\S\@!/
" at most 63 bytes
" Source: src/shared/dns-domain.c — dns_service_name_is_valid(), dns_subtype_name_is_valid()
syn match   sdDNSSDLabelErr contained /[^%]\{63}[^%]*[^%[:space:]]\s*$/
" KEY[=VALUE], the whole item can be quoted
" Source: src/resolve/resolved-dnssd.c — config_parse_dnssd_txt()
syn match   sdTxtKey       contained /\%([!#-&(-<>-\[\]-~]\|\\.\)\+=\=/ contains=sdEscape nextgroup=sdTxtValue
syn match   sdTxtValue     contained /\%([^[:space:]"'\\]\|\\\S\|"\%([^"\\]\|\\.\)*"\|'\%([^'\\]\|\\.\)*'\)\+/ contains=sdEscape
syn region  sdTxtQuoted    contained matchgroup=sdTxtKey start=/"[^="]\+=\=/ matchgroup=NONE skip=/\\\\\|\\"/ end=/"/ contains=sdEscape,@sdCont
syn region  sdTxtQuoted    contained matchgroup=sdTxtKey start=/'[^=']\+=\=/ matchgroup=NONE skip=/\\\\\|\\'/ end=/'/ contains=sdEscape,@sdCont
syn region  sdTxtList      contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdTxtKey,sdTxtQuoted,@sdList
syn match   sdTxtDataKey   contained /\%([!#-&(-<>-\[\]-~]\|\\.\)\+=\=\%(\%([A-Za-z0-9+\/_-]\+=\{,2}\)\=\S\@!\)\@=/ contains=sdEscape nextgroup=sdBase64
syn match   sdTxtDataQuoted contained /\(["']\)[^="']\+\%(=\%([A-Za-z0-9+\/_-]\+=\{,2}\)\=\)\=\1\S\@!/
syn region  sdTxtDataList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdTxtDataKey,sdTxtDataQuoted,@sdList

" === 2. Highlight definitions ===

" --- Key links ---
hi def link sdDNSSDServiceKey sdKey

" --- Value links ---
hi def link sdDNSSDType sdValue
hi def link sdDNSSDLabelErr Error
hi def link sdTxtKey     Identifier
hi def link sdTxtDataKey Identifier

let b:current_syntax = "systemddnssd"

let &cpo = s:cpo_save
unlet s:cpo_save
