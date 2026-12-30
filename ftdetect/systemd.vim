" Vim filetype detection for systemd configuration files

" === Units: see systemd.unit(5) ===

au BufNewFile,BufRead *.{automount,mount,path,scope,service,slice,socket,swap,target,timer} set filetype=systemd
