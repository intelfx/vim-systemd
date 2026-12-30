" Filename:     systemdrepart.vim
" Purpose:      Vim syntax file
" Language:     systemd-repart partition definition files, see repart.d(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar and common value types are defined here
runtime syntax/shared/systemdcommon.vim

" Source: src/shared/specifier.h — COMMON_SYSTEM_SPECIFIERS, COMMON_TMP_SPECIFIERS
syn clear sdFormatStr
syn match sdFormatStr contained /%[%aAbBHlmMoqTvVwW]/

" === 1. [Partition] ===
" The directives are listed in the same order as in the manual page.
" Source: src/repart/repart.c — partition_read_definition()

syn region sdRepartBlock matchgroup=sdHeader start=/^\s*\[Partition\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdRepartKey,@sdLine
syn match sdRepartKey contained /^\s*Type\s*=\s*/ nextgroup=sdGPTType,sdUUID
syn match sdRepartKey contained /^\s*Label\s*=\s*/ nextgroup=sdFormatted,sdGPTLabelErr
syn match sdRepartKey contained /^\s*VolumeLabel\s*=\s*/ nextgroup=sdFormatted
syn match sdRepartKey contained /^\s*UUID\s*=\s*/ nextgroup=sdUUID,sdNullUUID
syn match sdRepartKey contained /^\s*Priority\s*=\s*/ nextgroup=sdInt
syn match sdRepartKey contained /^\s*\%(Weight\|PaddingWeight\)\s*=\s*/ nextgroup=sdPartWeight
syn match sdRepartKey contained /^\s*\%(SizeMinBytes\|SizeMaxBytes\|PaddingMinBytes\|PaddingMaxBytes\)\s*=\s*/ nextgroup=sdDatasize
syn match sdRepartKey contained /^\s*FixedOffsetBytes\s*=\s*/ nextgroup=sdDatasize,sdZeroErr
syn match sdRepartKey contained /^\s*CopyBlocks\s*=\s*/ nextgroup=sdCopyBlocksAuto,sdFilepathFmt
syn match sdRepartKey contained /^\s*Format\s*=\s*/ nextgroup=sdFilename
syn match sdRepartKey contained /^\s*CopyFiles\s*=\s*/ nextgroup=sdCopyFiles
syn match sdRepartKey contained /^\s*\%(ExcludeFiles\|ExcludeFilesTarget\|MakeDirectories\|MakeMountNodes\)\s*=\s*/ nextgroup=sdFileList
syn match sdRepartKey contained /^\s*MakeSymlinks\s*=\s*/ nextgroup=sdMakeSymlinkList
syn match sdRepartKey contained /^\s*Subvolumes\s*=\s*/ nextgroup=sdSubvolumeList
syn match sdRepartKey contained /^\s*DefaultSubvolume\s*=\s*/ nextgroup=sdFilepathFmt
syn match sdRepartKey contained /^\s*BlockDeviceReplace\s*=\s*/ nextgroup=sdFilepath
syn match sdRepartKey contained /^\s*VolumeName\s*=\s*/ nextgroup=sdSafeString
syn match sdRepartKey contained /^\s*Encrypt\s*=\s*/ nextgroup=sdBool,sdPartEncrypt
syn match sdRepartKey contained /^\s*Discard\s*=\s*/ nextgroup=sdBool
syn match sdRepartKey contained /^\s*EncryptKDF\s*=\s*/ nextgroup=sdPartKDF
syn match sdRepartKey contained /^\s*EncryptAddToken\s*=\s*/ nextgroup=sdLuksToken,sdLuksTokenErr
syn match sdRepartKey contained /^\s*Verity\s*=\s*/ nextgroup=sdPartVerity
syn match sdRepartKey contained /^\s*VerityMatchKey\s*=\s*/ nextgroup=sdString
syn match sdRepartKey contained /^\s*\%(VerityDataBlockSizeBytes\|VerityHashBlockSizeBytes\)\s*=\s*/ nextgroup=sdVerityBlockSize
syn match sdRepartKey contained /^\s*\%(FactoryReset\|NoAuto\|ReadOnly\|GrowFileSystem\)\s*=\s*/ nextgroup=sdBool
syn match sdRepartKey contained /^\s*Flags\s*=\s*/ nextgroup=sdUInt
syn match sdRepartKey contained /^\s*\%(SplitName\|ManifestName\)\s*=\s*/ nextgroup=sdSplitName
syn match sdRepartKey contained /^\s*Minimize\s*=\s*/ nextgroup=sdBool,sdPartMinimize
syn match sdRepartKey contained /^\s*MountPoint\s*=\s*/ nextgroup=sdPartMountPoint
syn match sdRepartKey contained /^\s*EncryptedVolume\s*=\s*/ nextgroup=sdPartVolume
syn match sdRepartKey contained /^\s*TPM2PCRs\s*=\s*/ nextgroup=sdPCRSet
syn match sdRepartKey contained /^\s*TPM2PublicKeyPolicyRef\s*=\s*/ nextgroup=sdSafeString
syn match sdRepartKey contained /^\s*KeyFile\s*=\s*/ nextgroup=sdFilepath
syn match sdRepartKey contained /^\s*Integrity\s*=\s*/ nextgroup=sdBool,sdPartIntegrity
syn match sdRepartKey contained /^\s*IntegrityAlgorithm\s*=\s*/ nextgroup=sdPartIntegrityAlg
syn match sdRepartKey contained /^\s*\%(Compression\|CompressionLevel\)\s*=\s*/ nextgroup=sdSafeAscii
syn match sdRepartKey contained /^\s*SupplementFor\s*=\s*/ nextgroup=sdString
syn match sdRepartKey contained /^\s*AddValidateFS\s*=\s*/ nextgroup=sdBool
syn match sdRepartKey contained /^\s*FileSystemSectorSize\s*=\s*/ nextgroup=sdPartSectorSize

" === 2. Value types ===

" up to 36 characters
" Source: src/shared/gpt.c — gpt_label_is_valid()
syn match   sdGPTLabelErr    contained /[^%]\{36}[^%]*[^%[:space:]]\s*$/
syn keyword sdNullUUID       contained null
" 0..1000000
" Source: src/repart/repart.c — config_parse_weight()
syn match   sdPartWeight     contained /+\=0*\%(1000000\|\d\{1,6}\)\S\@!/
" 512..4096, a power of two
" Source: src/repart/repart.c — config_parse_block_size()
syn match   sdVerityBlockSize contained /+\=0*\%(\%(512\|1024\|2048\|4096\)B\=\|[124]K\)\S\@!/

" a power of two
" Source: src/repart/repart.c — config_parse_fs_sector_size()
syn match   sdPartSectorSize contained /+\=0*\%(\%([1248]\|16\|32\|64\|128\|256\|512\)[BKMG]\=\|\%(1024\|2048\|4096\|8192\|16384\|32768\|65536\)B\=\)\S\@!/

" Source: src/repart/repart.c — encrypt_mode_table[]
syn match   sdPartEncrypt    contained /\%(key-file\%(+tpm2\)\=\|tpm2\)\S\@!/
" Source: src/repart/repart.c — encrypt_kdf_table[], verity_mode_table[], minimize_mode_table[]
syn keyword sdPartKDF        contained argon2id pbkdf2 minimal
syn keyword sdPartVerity     contained off data hash signature
syn keyword sdPartMinimize   contained best guess
" Source: src/repart/repart.c — integrity_mode_table[], integrity_alg_table[]
syn keyword sdPartIntegrity  contained inline
syn keyword sdPartIntegrityAlg contained hmac-sha1 hmac-sha256 hmac-sha512

syn keyword sdCopyBlocksAuto contained auto
" The parts of the values below are separated with ':', which cannot be escaped.
" SOURCE[:TARGET[:OPTIONS]]
" Source: src/repart/repart.c — config_parse_copy_files()
syn match   sdCopyFiles      contained /\%(\/\|%[TV]\)\%([^:\\]\|\\[^:]\)*\%(:\%(\/\|%[TV]\)\%([^:\\]\|\\[^:]\)*\%(:\%(,\|fsverity=\%(copy\|off\)[,[:space:]]\@=\|fsverity=\%(copy\|off\)$\)*\)\=\)\=$/ contains=sdEscapeErr,sdEscape,@sdFormat,sdColon,sdDotDotErr,sdCopyFilesOpt
syn match   sdCopyFilesOpt   contained /[:,]\@1<=fsverity=\%(copy\|off\)\%([,[:space:]]\|$\)\@=/
" SOURCE:TARGET, the target of a symlink can be relative
" Source: src/repart/repart.c — config_parse_make_symlinks()
syn match   sdMakeSymlink    contained /["']\=\%(\/\|%[TV]\)\%([^:[:space:]\\]\|\\\S\)*:\%([^:[:space:]\\]\|\\\S\)\+\S\@!/ contains=@sdFormat,sdColon
syn region  sdMakeSymlinkList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdMakeSymlink,@sdList
" PATH[:FLAGS]
" Source: src/repart/repart.c — config_parse_subvolumes(), subvolume_flags_from_string()
syn match   sdSubvolume      contained /["']\=\%(\/\|%[TV]\)\%([^:[:space:]\\]\|\\\S\)*\%(:\%(ro\|nodatacow\)\%(,\%(ro\|nodatacow\)\)*\)\=["']\=\S\@!/ contains=@sdFormat,sdColon,sdDotDotErr,sdSubvolumeFlag
syn match   sdSubvolumeFlag  contained /[:,]\@1<=\%(ro\|nodatacow\)[^[:space:],"']\@!/
syn region  sdSubvolumeList  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSubvolume,@sdList

" TYPE[:file:PATH] or TYPE[:data:BASE64]
" Source: src/repart/repart.c — config_parse_encrypt_add_token()
syn match   sdLuksToken      contained /[^:/[:space:]][^:/]*\S\@!/
syn match   sdLuksToken      contained /[^:/[:space:]][^:/]*:file:\ze\S/ contains=sdLuksTokenSource nextgroup=sdFilepath
syn match   sdLuksToken      contained /[^:/[:space:]][^:/]*:data:\ze\S/ contains=sdLuksTokenSource nextgroup=sdBase64
syn match   sdLuksTokenSource contained /:\%(file\|data\):/
syn match   sdLuksTokenErr   contained /systemd-\%(tpm2\|fido2\|pkcs11\|recovery\)\%(:\|\S\@!\)/

" the specifiers are different from the ones in the other directives
" Source: src/repart/repart.c — split_name_printf()
syn region  sdSplitName      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdFormatErr,sdSplitNameFmt,@sdCont
syn match   sdSplitNameFmt   contained /%[%aAbBHlmMoqvwWtTUn]/

" WHERE[:OPTIONS]
" Source: src/repart/repart.c — config_parse_mountpoint()
syn match   sdPartMountPoint contained /["']\=\/\%([^:\\]\|\\[^:]\)*\%(:\%([^:\\]\|\\[^:]\)*\)\=$/ contains=sdEscapeErr,sdEscape,sdColon,sdDotDotErr
" [NAME][:KEYFILE[:OPTIONS[:EXTRA-OPTIONS]]]
" Source: src/repart/repart.c — config_parse_encrypted_volume()
syn match   sdPartVolume     contained /[^:/]*\%(:\%([^:\\]\|\\[^:]\)*\%(:\%([^:\\]\|\\[^:]\)*\%(:[,]*\%(fixate-volume-key[,]*\)*\)\=\)\=\)\=$/ contains=sdEscapeErr,sdEscape,sdColon,sdPartVolumeOpt
syn match   sdPartVolumeOpt  contained /[:,]\@1<=fixate-volume-key\%([,[:space:]]\|$\)\@=/

" PCR[:HASH[=DIGEST]], separated with '+' or ','
" Source: src/shared/tpm2-util.c — tpm2_pcr_values_from_string(), tpm2_pcr_index_table[]
let s:pcr = '\%(+\=0*\%(2[0-3]\|1\=\d\)\|platform-code\|platform-config\|external-code\|external-config\|boot-loader-code\|boot-loader-config\|host-platform\|secure-boot-policy\|kernel-initrd\|ima\|kernel-boot\|kernel-config\|sysexts\|shim-policy\|system-identity\|debug\|application-support\)'
let s:pcr ..= '\%(:[sS][hH][aA]\%(1\|256\|384\|512\)\%(=\%(\%(0[xX]\)\=\%(\x\x\)\+\)\=\)\=\)\='
exe 'syn match sdPCRSet         contained /[+,]*' .. s:pcr .. '\%([+,]\+' .. s:pcr .. '\)*[+,]*\S\@!/ contains=sdPCRSep'
syn match   sdPCRSep         contained /[+,]/

" === 3. Highlight definitions ===

" --- Key links ---
hi def link sdRepartKey sdKey

" --- Value links ---
hi def link sdNullUUID         sdValue
hi def link sdPartWeight       sdValue
hi def link sdVerityBlockSize  sdValue
hi def link sdPartSectorSize   sdValue
hi def link sdPartEncrypt      sdValue
hi def link sdPartKDF          sdValue
hi def link sdPartVerity       sdValue
hi def link sdPartMinimize     sdValue
hi def link sdPartIntegrity    sdValue
hi def link sdPartIntegrityAlg sdValue
hi def link sdCopyBlocksAuto   sdValue
hi def link sdCopyFilesOpt     sdValue
hi def link sdSubvolumeFlag    sdValue
hi def link sdPartVolumeOpt    sdValue
hi def link sdPCRSet           sdValue
hi def link sdGPTLabelErr  Error
hi def link sdLuksTokenErr Error

" --- Symbol links ---
hi def link sdLuksTokenSource sdSymbol
hi def link sdSplitNameFmt    sdSymbol
hi def link sdPCRSep          sdSymbol

let b:current_syntax = "systemdrepart"

let &cpo = s:cpo_save
unlet s:cpo_save
