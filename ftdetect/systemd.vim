" Vim filetype detection for systemd configuration files
"
" Notes:
"   - drop-ins are always named *.conf, their type is determined by the directory
"   - 'systemctl edit' and 'networkctl edit' use temporary files named .#NAME<random>
"   - 'set filetype' is used in place of 'setfiletype' to override the detection
"     in $VIMRUNTIME/filetype.vim, which uses 'systemd' for all of these files

" === Units: see systemd.unit(5) ===

au BufNewFile,BufRead *.{automount,mount,path,scope,service,slice,socket,swap,target,timer} set filetype=systemd
au BufNewFile,BufRead *.{automount,mount,path,scope,service,slice,socket,swap,target,timer}.d/*.conf set filetype=systemd
au BufNewFile,BufRead */{automount,mount,path,scope,service,slice,socket,swap,target,timer}.d/*.conf set filetype=systemd
au BufNewFile,BufRead */systemd/{system,user}{,.control,.attached}/{,*.d/}.#* set filetype=systemd

" services which are activated via D-Bus use the same extension
au BufNewFile,BufRead *.service if match(getline(1, 50), '^\[D-BUS Service\]') >= 0 | set filetype=dosini | endif

" === Network configuration ===
" see systemd.network(5), systemd.netdev(5), systemd.link(5)

au BufNewFile,BufRead *.network,*.network.d/*.conf,*/systemd/network/{.#*.network*,*.network.d/.#*} set filetype=systemdnetwork
au BufNewFile,BufRead *.netdev,*.netdev.d/*.conf,*/systemd/network/{.#*.netdev*,*.netdev.d/.#*} set filetype=systemdnetdev
au BufNewFile,BufRead *.link,*.link.d/*.conf,*/systemd/network/{.#*.link*,*.link.d/.#*} set filetype=systemdlink

" see systemd.dnssd(5), systemd.dns-delegate(5)
au BufNewFile,BufRead *.dnssd,*.dnssd.d/*.conf set filetype=systemddnssd
au BufNewFile,BufRead *.dns-delegate,*.dns-delegate.d/*.conf set filetype=systemddnsdelegate

" === Other components ===

" see systemd.nspawn(5)
au BufNewFile,BufRead *.nspawn,*.nspawn.d/*.conf set filetype=systemdnspawn
" see oomd.conf(5)
au BufNewFile,BufRead *.oomrule,*.oomrule.d/*.conf set filetype=systemdoomrule
" see repart.d(5), *.repart directories are used by mkosi(1)
au BufNewFile,BufRead */{,*.}repart.d/{,*.conf.d/}*.conf,*.repart/{,*.conf.d/}*.conf set filetype=systemdrepart
" see sysupdate.d(5), *.sysupdate directories are used by mkosi(1)
au BufNewFile,BufRead */sysupdate{,.*}.d/*.{transfer,feature},*.sysupdate/*.{transfer,feature} set filetype=systemdsysupdate
au BufNewFile,BufRead */sysupdate{,.*}.d/*.{transfer,feature}.d/*.conf set filetype=systemdsysupdate
au BufNewFile,BufRead */sysupdate.*.component{,.d/*.conf} set filetype=systemdsysupdate

" === Global configuration ===

au BufNewFile,BufRead */systemd/{system,user}.conf{,.d/*.conf} set filetype=systemdsystemconf
au BufNewFile,BufRead */systemd/coredump.conf{,.d/*.conf} set filetype=systemdcoredumpconf
au BufNewFile,BufRead */systemd/homed.conf{,.d/*.conf} set filetype=systemdhomedconf
au BufNewFile,BufRead */systemd/journal-remote.conf{,.d/*.conf} set filetype=systemdjournalremoteconf
au BufNewFile,BufRead */systemd/journal-upload.conf{,.d/*.conf} set filetype=systemdjournaluploadconf
au BufNewFile,BufRead */systemd/journald{,@*}.conf{,.d/*.conf} set filetype=systemdjournaldconf
au BufNewFile,BufRead */systemd/logind.conf{,.d/*.conf} set filetype=systemdlogindconf
au BufNewFile,BufRead */systemd/networkd.conf{,.d/*.conf} set filetype=systemdnetworkdconf
au BufNewFile,BufRead */systemd/oomd.conf{,.d/*.conf} set filetype=systemdoomdconf
au BufNewFile,BufRead */systemd/pstore.conf{,.d/*.conf} set filetype=systemdpstoreconf
au BufNewFile,BufRead */systemd/report-geoip.conf{,.d/*.conf} set filetype=systemdreportgeoipconf
au BufNewFile,BufRead */systemd/resolved.conf{,.d/*.conf} set filetype=systemdresolvedconf
au BufNewFile,BufRead */systemd/sleep.conf{,.d/*.conf} set filetype=systemdsleepconf
au BufNewFile,BufRead */systemd/{sysext,confext}.conf{,.d/*.conf} set filetype=systemdsysextconf
au BufNewFile,BufRead */systemd/timesyncd.conf{,.d/*.conf} set filetype=systemdtimesyncdconf
" see kernel-install(8), ukify(1)
au BufNewFile,BufRead */kernel/install.conf{,.d/*.conf} set filetype=kernelinstallconf
au BufNewFile,BufRead */kernel/uki.conf,ukify.conf set filetype=ukifyconf

" === Podman quadlets: see podman-systemd.unit(5) ===
" These are unit files with additional sections. Their extensions overlap with
" the ones above, so this needs to be the last item.

au BufNewFile,BufRead */containers/systemd/*.{artifact,build,container,image,kube,network,pod,volume}{,.d/*.conf} set filetype=systemd
