" Vim filetype plugin file
" Language:             udevrules

runtime! ftplugin/systemd.vim

" only # starts a comment
setlocal comments=:#

" - is a part of the operator in KEY-="value"
setlocal iskeyword-=-
