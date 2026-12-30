" Vim filetype detection for udev configuration files

au BufNewFile,BufRead */udev/udev.conf{,.d/*.conf} set filetype=udevconf
au BufNewFile,BufRead */udev/iocost.conf{,.d/*.conf} set filetype=iocostconf
au BufNewFile,BufRead *.hwdb set filetype=udevhwdb

" Other programs use the same extension, so files in other directories are
" recognized by their contents.
au BufNewFile,BufRead */udev/rules.d/*.rules set filetype=udevrules
au BufNewFile,BufRead *.rules call s:DetectRules()

function! s:DetectRules() abort
  if &filetype !=# 'udevrules' && match(getline(1, 100), '^\s*\%(ACTION\|DEVPATH\|KERNELS\=\|NAME\|SYMLINK\|SUBSYSTEMS\=\|DRIVERS\=\|TAGS\=\|LABEL\)\s*[!=]=\=\s*[ei]*"\|^\s*\%(ATTRS\=\|ENV\|SYSCTL\|IMPORT\|TEST\|CONST\){[^}]*}\s*[!=]=\=\s*[ei]*"') >= 0
    set filetype=udevrules
  endif
endfunction
