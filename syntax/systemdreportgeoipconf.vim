" Filename:     systemdreportgeoipconf.vim
" Purpose:      Vim syntax file
" Language:     systemd report-geoip.conf files, see report-geoip.conf(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" specifiers are not expanded in this file
syn cluster sdFormat remove=sdFormatErr,sdFormatStr

" === 1. [GeoIP] ===
" Source: src/report/report-geoip.c

syn region sdGeoIPBlock matchgroup=sdHeader start=/^\s*\[GeoIP\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdGeoIPKey,@sdLine
syn match sdGeoIPKey contained /^\s*Endpoint\s*=\s*/ nextgroup=sdHttpUrl
syn match sdGeoIPKey contained /^\s*RefreshSec\s*=\s*/ nextgroup=sdDuration

" Source: src/basic/web-util.c — http_url_is_valid()
syn match sdHttpUrl contained /https\=:\/\/[!-~]\+\S\@!/

" === 2. Highlight definitions ===

hi def link sdGeoIPKey sdKey

hi def link sdHttpUrl sdValue

let b:current_syntax = "systemdreportgeoipconf"

let &cpo = s:cpo_save
unlet s:cpo_save
