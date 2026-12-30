" Vim filetype detection for udev configuration files

au BufNewFile,BufRead */udev/udev.conf{,.d/*.conf} set filetype=udevconf
au BufNewFile,BufRead */udev/iocost.conf{,.d/*.conf} set filetype=iocostconf
au BufNewFile,BufRead *.hwdb set filetype=udevhwdb

au BufNewFile,BufRead *.rules           set filetype=udev
