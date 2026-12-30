" Filename:     systemdresolvedconf.vim
" Purpose:      Vim syntax file
" Language:     systemd resolved.conf files, see resolved.conf(5)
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

" === 1. [Resolve] ===
" The directives are listed in the same order as in the manual page.
" Source: src/resolve/resolved-gperf.gperf

syn region sdResolveBlock matchgroup=sdHeader start=/^\s*\[Resolve\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdResolveKey,@sdLine
syn match sdResolveKey contained /^\s*\%(DNS\|FallbackDNS\)\s*=\s*/ nextgroup=sdDNSServerList
syn match sdResolveKey contained /^\s*Domains\s*=\s*/ nextgroup=sdRouteDomainList
syn match sdResolveKey contained /^\s*\%(LLMNR\|MulticastDNS\)\s*=\s*/ nextgroup=sdBool,sdResolveSupport
syn match sdResolveKey contained /^\s*DNSSEC\s*=\s*/ nextgroup=sdBool,sdDNSSECMode
syn match sdResolveKey contained /^\s*DNSOverTLS\s*=\s*/ nextgroup=sdBool,sdDNSOverTLSMode
syn match sdResolveKey contained /^\s*Cache\s*=\s*/ nextgroup=sdBool,sdDNSCacheMode
syn match sdResolveKey contained /^\s*\%(CacheFromLocalhost\|ReadEtcHosts\|ReadStaticRecords\|ResolveUnicastSingleLabel\)\s*=\s*/ nextgroup=sdBool
syn match sdResolveKey contained /^\s*\%(DNSCacheSize\|MulticastDNSCacheSize\|LLMNRCacheSize\)\s*=\s*/ nextgroup=sdUInt
syn match sdResolveKey contained /^\s*DNSStubListener\s*=\s*/ nextgroup=sdBool,sdDNSStubMode
syn match sdResolveKey contained /^\s*DNSStubListenerExtra\s*=\s*/ nextgroup=sdDNSStubListener,sdDNSServer
syn match sdResolveKey contained /^\s*RefuseRecordTypes\s*=\s*/ nextgroup=sdDNSTypeList
syn match sdResolveKey contained /^\s*StaleRetentionSec\s*=\s*/ nextgroup=sdDuration

" Source: src/shared/resolve-util.c — dns_cache_mode_table[]
syn keyword sdDNSCacheMode    contained no-negative
" Source: src/resolve/resolved-dns-stub.c — dns_stub_listener_mode_table[]
syn keyword sdDNSStubMode     contained udp tcp
" [udp:|tcp:]ADDRESS[:PORT]
" Source: src/resolve/resolved-conf.c — config_parse_dns_stub_listener_extra()
syn match   sdDNSStubListener contained /\%(udp\|tcp\):/ contains=sdColon nextgroup=sdDNSServer
" Source: src/shared/dns-type.c — dns_type_from_string()
"   - generated from dns_type-list.txt in the build directory
syn case ignore
syn keyword sdDNSType         contained A A6 AAAA AFSDB AMTRELAY ANY APL ATMA AVC AXFR CAA CDNSKEY CDS CERT CNAME CSYNC DHCID DLV DNAME DNSKEY DOA DS EID EUI48 EUI64 GID GPOS HINFO HIP HTTPS IPSECKEY ISDN IXFR KEY KX L32 L64 LOC LP MAILA MAILB MB MD MF MG MINFO MR MX NAPTR NID NIMLOC NINFO NS NSAP NSAP-PTR NSEC NSEC3 NSEC3PARAM NULL NXT OPENPGPKEY OPT PTR PX RESINFO RKEY RP RRSIG RT SIG SINK SMIMEA SOA SPF SRV SSHFP SVCB TA TALINK TKEY TLSA TSIG TXT UID UINFO UNSPEC URI WKS X25 ZONEMD
syn case match
syn match   sdDNSType         contained /\c\<TYPE+\=0*\%(6553[0-5]\|655[0-2]\d\|65[0-4]\d\d\|6[0-4]\d\{3}\|[1-5]\d\{4}\|\d\{1,4}\)\S\@!/
syn region  sdDNSTypeList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdDNSType,@sdList

" === 2. Highlight definitions ===

hi def link sdResolveKey sdKey

hi def link sdDNSCacheMode    sdValue
hi def link sdDNSStubMode     sdValue
hi def link sdDNSStubListener sdValue
hi def link sdDNSType         sdValue

let b:current_syntax = "systemdresolvedconf"

let &cpo = s:cpo_save
unlet s:cpo_save
