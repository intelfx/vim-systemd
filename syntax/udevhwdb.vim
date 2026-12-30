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

" Source: hwdb.d/parse_hwdb.py — property_grammar()
syn match   udevhwdbKey        contained /^ \+\%(ID_\%(INPUT_3D_MOUSE\|AUTOSUSPEND\|AV_PRODUCTION_CONTROLLER\|AV_LIGHTS\|PERSIST\|PDA\|SIGNAL_ANALYZER\|MAKER_TOOL\|HARDWARE_WALLET\|SOFTWARE_RADIO\|MM_DEVICE_IGNORE\|NET_AUTO_LINK_LOCAL_ONLY\|USB3_VISION\|PRINTER\|SMARTCARD_READER\|PTP_MTP\|VIDEO\|INFRARED_CAMERA\|\%(SYS_VENDOR\|PRODUCT_NAME\|PRODUCT_VERSION\|BOARD_VERSION\|PRODUCT_SERIAL\|BOARD_SERIAL\|PRODUCT_SKU\|CHASSIS_ASSET_TAG\)_IS_RUBBISH\|NET_NAME_INCLUDE_DOMAIN\)\|IEEE1394_UNIT_FUNCTION_\%(MIDI\|AUDIO\|VIDEO\)\|TPM2_BROKEN_NVPCR\|VSOCK_ACCEPT_VMADDR_CID_ANY\)=/ nextgroup=udevhwdbBool
syn match   udevhwdbKey        contained /^ \+ID_INPUT\%(_\%(ACCELEROMETER\|JOYSTICK\|KEY\|KEYBOARD\|MOUSE\|POINTINGSTICK\|SWITCH\|TABLET\|TABLET_PAD\|TOUCHPAD\|TOUCHSCREEN\|TRACKBALL\)\)\==/ nextgroup=udevhwdbBool
syn match   udevhwdbKey        contained /^ \+\%(MOUSE_WHEEL_CLICK_\%(ANGLE\|COUNT\)\%(_HORIZONTAL\)\=\|ID_AUTOSUSPEND_DELAY_MS\|PROXIMITY_NEAR_LEVEL\)=/ nextgroup=udevhwdbNumber
syn match   udevhwdbKey        contained /^ \+POINTINGSTICK_SENSITIVITY=/ nextgroup=udevhwdbByte
syn match   udevhwdbKey        contained /^ \+ID_BLOCK_IO_TIMEOUT_MS=/ nextgroup=udevhwdbNumber,udevhwdbMax
syn match   udevhwdbKey        contained /^ \+KEYBOARD_LED_\%(NUMLOCK\|CAPSLOCK\)=/ nextgroup=udevhwdbZero
syn match   udevhwdbKey        contained /^ \+ID_TAG_MASTER_OF_SEAT=/ nextgroup=udevhwdbOne
syn match   udevhwdbKey        contained /^ \+ID_\%(INPUT_TOUCHPAD_\)\=INTEGRATION=/ nextgroup=udevhwdbIntegration
syn match   udevhwdbKey        contained /^ \+ID_CAMERA_DIRECTION=/ nextgroup=udevhwdbDirection
syn match   udevhwdbKey        contained /^ \+ACCEL_LOCATION=/ nextgroup=udevhwdbLocation
syn match   udevhwdbKey        contained /^ \+SOUND_FORM_FACTOR=/ nextgroup=udevhwdbFormFactor
syn match   udevhwdbKey        contained /^ \+ACCEL_MOUNT_MATRIX=/ nextgroup=udevhwdbMatrix
syn match   udevhwdbKey        contained /^ \+MOUSE_DPI=/ nextgroup=udevhwdbDPI
syn match   udevhwdbKey        contained /^ \+TPM2_EK_TEMPLATES=/ nextgroup=udevhwdbTPM2Template

syn match   udevhwdbBool       contained /[01]\s*\ze\%(#.*\)\=$/
syn match   udevhwdbZero       contained /0\s*\ze\%(#.*\)\=$/
syn match   udevhwdbOne        contained /1\s*\ze\%(#.*\)\=$/
syn match   udevhwdbNumber     contained /\d\+\s*\ze\%(#.*\)\=$/
syn match   udevhwdbByte       contained /0*\%(25[0-5]\|2[0-4]\d\|1\d\d\|\d\{1,2}\)\s*\ze\%(#.*\)\=$/
syn match   udevhwdbMatrix     contained /\s*\%([-+]\=\d*\.\=\d\+\s*\%([,;]\s*\|\ze\%(#.*\)\=$\)\)\{9}/
" [*]DPI[@HZ], the '*' marks the default setting
syn match   udevhwdbDPI        contained /\*\=\d\+\%(@\d\+\)\=\ze\%(\s\|#\|$\)/ nextgroup=udevhwdbDPI skipwhite
syn keyword udevhwdbMax        contained max
syn keyword udevhwdbIntegration contained internal external
syn keyword udevhwdbDirection  contained front rear
syn keyword udevhwdbLocation   contained display base
syn keyword udevhwdbFormFactor contained internal webcam speaker headphone headset handset microphone controller
syn keyword udevhwdbTPM2Template contained rsa-2048-legacy ecc-nist-p256-legacy rsa-2048 ecc-nist-p256 ecc-nist-p384 rsa-3072 nextgroup=udevhwdbTPM2Template skipwhite

" KEYBOARD_KEY_<scan code>=[!][<key code>]
" Source: src/udev/udev-builtin-keyboard.c — builtin_keyboard(), map_keycode()
syn match   udevhwdbKey        contained /^ \+KEYBOARD_KEY_[^=#]*=/ nextgroup=udevhwdbKeycode contains=udevhwdbScancodeErr
syn match   udevhwdbScancodeErr contained /KEYBOARD_KEY_\zs\%(\x\{1,8}=\)\@![^=]*/
syn match   udevhwdbKeycode    contained /\%(!\=[A-Za-z0-9_]\+\|!\)\s*\ze\%(#.*\)\=$/ contains=udevhwdbRelease
syn match   udevhwdbRelease    contained /!/

" EVDEV_ABS_<axis>=<min>:<max>:<resolution>:<fuzz>:<flat>
" Source: src/udev/udev-builtin-keyboard.c — override_abs()
syn match   udevhwdbKey        contained /^ \+EVDEV_ABS_[^=#]*=/ nextgroup=udevhwdbAbsInfo contains=udevhwdbAxisErr
syn match   udevhwdbAxisErr    contained /EVDEV_ABS_\zs\%(\x\{1,8}=\)\@![^=]*/
syn match   udevhwdbAbsInfo    contained /-\=\d*\%(:-\=\d*\)\{,4}\s*\ze\%(#.*\)\=$/ contains=udevhwdbColon
syn match   udevhwdbColon      contained /:/

" === 4. Highlight definitions ===

hi def link udevhwdbErr          Error
hi def link udevhwdbMatchErr     Error
hi def link udevhwdbKeyErr       Error
hi def link udevhwdbScancodeErr  Error
hi def link udevhwdbAxisErr      Error
hi def link udevhwdbTodo         Todo
hi def link udevhwdbComment      Comment
hi def link udevhwdbEscape       SpecialChar
hi def link udevhwdbMatch        String
hi def link udevhwdbMatchType    Type
hi def link udevhwdbWildcard     SpecialChar
hi def link udevhwdbKey          Identifier
hi def link udevhwdbBool         Boolean
hi def link udevhwdbZero         Boolean
hi def link udevhwdbOne          Boolean
hi def link udevhwdbNumber       Number
hi def link udevhwdbByte         Number
hi def link udevhwdbDPI          Number
hi def link udevhwdbMatrix       Number
hi def link udevhwdbAbsInfo      Number
hi def link udevhwdbMax          Constant
hi def link udevhwdbIntegration  Constant
hi def link udevhwdbDirection    Constant
hi def link udevhwdbLocation     Constant
hi def link udevhwdbFormFactor   Constant
hi def link udevhwdbTPM2Template Constant
hi def link udevhwdbKeycode      Constant
hi def link udevhwdbRelease      Special
hi def link udevhwdbColon        Delimiter

let b:current_syntax = "udevhwdb"

let &cpo = s:cpo_save
unlet s:cpo_save
