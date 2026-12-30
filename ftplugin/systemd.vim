" Vim filetype plugin file
" Language:             systemd configuration files, see systemd.syntax(7)
" Previous Maintainer:  Will Woods <wwoods@redhat.com>
" Last Change:          systemd v263

" This file is also loaded by the filetype plugins of the other systemd
" configuration files.

if exists("b:did_ftplugin")
  finish
endif
let b:did_ftplugin = 1

let s:cpo_save = &cpo
set cpo&vim

let b:undo_ftplugin = "setl com< cms< fo< isk<"

setlocal comments=:#,:; commentstring=#\ %s formatoptions-=t formatoptions+=croql
setlocal iskeyword+=-

" --- Keyword lookup ---
" Based on the version included in Vim by Enno Nagel <enno.nagel+vim@gmail.com>

if has('unix') && executable('less') && has('terminal')
  command! -buffer -nargs=1 SystemdKeywordPrg call s:KeywordLookup(<q-args>)
  setlocal keywordprg=:SystemdKeywordPrg
  let b:undo_ftplugin .= " kp< | sil! delc -buffer SystemdKeywordPrg"
endif

if !exists("*s:KeywordLookup")
  " Manual pages for the filetypes, and for the directives in unit files
  let s:pages = {
	\ 'systemd': 'systemd.unit',
	\ 'systemdnetwork': 'systemd.network',
	\ 'systemdnetdev': 'systemd.netdev',
	\ 'systemdlink': 'systemd.link',
	\ 'systemddnssd': 'systemd.dnssd',
	\ 'systemddnsdelegate': 'systemd.dns-delegate',
	\ 'systemdnspawn': 'systemd.nspawn',
	\ 'systemdoomrule': 'oomd.conf',
	\ 'systemdrepart': 'repart.d',
	\ 'systemdsystemconf': 'systemd-system.conf',
	\ 'systemdcoredumpconf': 'coredump.conf',
	\ 'systemdhomedconf': 'homed.conf',
	\ 'systemdjournalremoteconf': 'journal-remote.conf',
	\ 'systemdjournaluploadconf': 'journal-upload.conf',
	\ 'systemdjournaldconf': 'journald.conf',
	\ 'systemdlogindconf': 'logind.conf',
	\ 'systemdnetworkdconf': 'networkd.conf',
	\ 'systemdoomdconf': 'oomd.conf',
	\ 'systemdpstoreconf': 'pstore.conf',
	\ 'systemdreportgeoipconf': 'report-geoip.conf',
	\ 'systemdresolvedconf': 'resolved.conf',
	\ 'systemdsleepconf': 'systemd-sleep.conf',
	\ 'systemdsysextconf': 'sysext.conf',
	\ 'systemdtimesyncdconf': 'timesyncd.conf',
	\ 'iocostconf': 'iocost.conf',
	\ 'kernelinstallconf': 'kernel-install',
	\ 'ukifyconf': 'ukify',
	\ 'udevconf': 'udev.conf',
	\ 'udevrules': 'udev',
	\ 'udevhwdb': 'hwdb',
	\ 'sdUnitKey': 'systemd.unit',
	\ 'sdInstallKey': 'systemd.unit',
	\ 'sdExecKey': 'systemd.exec',
	\ 'sdKillKey': 'systemd.kill',
	\ 'sdResCtlKey': 'systemd.resource-control',
	\ 'sdServiceKey': 'systemd.service',
	\ 'sdSocketKey': 'systemd.socket',
	\ 'sdTimerKey': 'systemd.timer',
	\ 'sdPathKey': 'systemd.path',
	\ 'sdMountKey': 'systemd.mount',
	\ 'sdAutomountKey': 'systemd.automount',
	\ 'sdSwapKey': 'systemd.swap',
	\ 'sdScopeKey': 'systemd.scope',
	\ 'sdSliceKey': 'systemd.slice',
	\ 'sdSysupdateTransferKey': 'sysupdate.transfer',
	\ 'sdSysupdateSourceKey': 'sysupdate.transfer',
	\ 'sdSysupdateTargetKey': 'sysupdate.transfer',
	\ 'sdSysupdateFeatureKey': 'sysupdate.feature',
	\ 'sdSysupdateComponentKey': 'sysupdate.component',
	\ 'sdSysupdateSuggestKey': 'sysupdate.feature',
	\ }

  function s:KeywordLookup(keyword) abort
    let group = synIDattr(synID(line('.'), col('.'), 1), 'name')
    let page = get(s:pages, group, get(s:pages, &filetype, 'systemd.directives'))
    " jump to the description of the directive, there can be several of them in a line
    let pager = 'less --pattern=''^\s{0,8}(\S+,\s+)*' .. a:keyword .. '\b'' --hilite-search'
    call term_start(['man', page], {'term_finish': 'close', 'env': {'LESS': '', 'MANPAGER': pager}})
  endfunction
endif

let &cpo = s:cpo_save
unlet s:cpo_save
