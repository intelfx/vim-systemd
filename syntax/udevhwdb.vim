" Filename:     udevhwdb.vim
" Purpose:      Vim syntax file
" Language:     udev hardware database files, see hwdb(7)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case match
syn iskeyword @,48-57,_,-
" Records are separated with empty lines. Some of these files have more than
" 100000 lines, so do not start from the beginning.
syn sync match udevhwdbSync grouphere NONE /^\s*$/
syn sync maxlines=500

" === 1. Line grammar ===
" Source: src/shared/hwdb-util.c — import_file(), insert_data(), strip_comment()

syn match   udevhwdbErr        /\S.*/
syn keyword udevhwdbTodo       contained TODO XXX FIXME NOTE
" a comment can follow any other text, unless the '#' is escaped
syn match   udevhwdbComment    /\\\@1<!#.*/ contains=udevhwdbTodo,@Spell
syn match   udevhwdbEscape     contained /\\#/

" Record: one or more matches, followed by one or more properties. Only a space
" starts a property, lines which start with a tab are matches.
syn region  udevhwdbRecord     start=/^[^[:space:]#]/ end=/^\s*$/me=s-1 keepend fold contains=udevhwdbMatchErr,udevhwdbMatch,udevhwdbProperties,udevhwdbComment
syn match   udevhwdbMatch      contained /^[^[:space:]#]\%(\\#\|[^#]\)*/ contains=udevhwdbMatchType,udevhwdbWildcard,udevhwdbEscape
syn match   udevhwdbMatchErr   contained /^\t.*/
syn region  udevhwdbProperties contained start=/^ / end=/^\s*$/me=s-1 contains=udevhwdbErr,udevhwdbKeyErr,udevhwdbKey,udevhwdbComment

" === 2. Matches ===

syn match   udevhwdbMatchType  contained /^[^:*?[]\+:/
syn match   udevhwdbWildcard   contained /[*?]/
syn match   udevhwdbWildcard   contained /\[[!^]\=\]\=[^]]*\]/

" === 3. Properties ===
" Properties which are not listed here are accepted as well.

" lines without '=' and with an empty name
syn match   udevhwdbKeyErr     contained /^ \+\zs[^=#[:space:]][^=#]*$/
syn match   udevhwdbKey        contained /^ \+[^=#[:space:]][^=#]*=/ nextgroup=udevhwdbValue
syn match   udevhwdbValue      contained /\%(\\#\|[^#]\)\+/ contains=udevhwdbEscape

" === 4. Highlight definitions ===

hi def link udevhwdbErr          Error
hi def link udevhwdbMatchErr     Error
hi def link udevhwdbKeyErr       Error
hi def link udevhwdbTodo         Todo
hi def link udevhwdbComment      Comment
hi def link udevhwdbEscape       SpecialChar
hi def link udevhwdbMatch        String
hi def link udevhwdbMatchType    Type
hi def link udevhwdbWildcard     SpecialChar
hi def link udevhwdbKey          Identifier

let b:current_syntax = "udevhwdb"

let &cpo = s:cpo_save
unlet s:cpo_save
