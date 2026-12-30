" Vim filetype detection for udev configuration files

au BufNewFile,BufRead */udev/udev.conf{,.d/*.conf} set filetype=udevconf

au BufNewFile,BufRead *.rules           set filetype=udev
