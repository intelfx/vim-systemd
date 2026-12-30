" Filename:     systemdsysupdate.vim
" Purpose:      Vim syntax file
" Language:     systemd-sysupdate .transfer, .feature, and .component files, see sysupdate.d(5)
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

" The sections and directives are listed in the same order as in the manual pages.

" === 1. [Transfer], [Source], and [Target]: see sysupdate.transfer(5) ===
" Source: src/sysupdate/sysupdate-transfer.c — transfer_read_definition()

syn region sdSysupdateTransferBlock matchgroup=sdHeader start=/^\s*\[Transfer\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysupdateTransferKey,@sdLine
syn match sdSysupdateTransferKey contained /^\s*\%(MinVersion\|MaxVersion\|ProtectVersion\)\s*=\s*/ nextgroup=sdSysupdateVersion
syn match sdSysupdateTransferKey contained /^\s*Verify\s*=\s*/ nextgroup=sdBool
syn match sdSysupdateTransferKey contained /^\s*\%(ChangeLog\|AppStream\)\s*=\s*/ nextgroup=sdHttpUrl
syn match sdSysupdateTransferKey contained /^\s*\%(Features\|RequisiteFeatures\)\s*=\s*/ nextgroup=sdFeatureList

syn region sdSysupdateSourceBlock matchgroup=sdHeader start=/^\s*\[Source\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysupdateSourceKey,@sdLine
syn match sdSysupdateSourceKey contained /^\s*Type\s*=\s*/ nextgroup=sdSourceType
syn match sdSysupdateSourceKey contained /^\s*Path\s*=\s*/ nextgroup=sdSourceUrl,sdFilepathFmt
syn match sdSysupdateSourceKey contained /^\s*PathRelativeTo\s*=\s*/ nextgroup=sdPathRelativeTo
syn match sdSysupdateSourceKey contained /^\s*MatchPattern\s*=\s*/ nextgroup=sdSourcePatternList
syn match sdSysupdateSourceKey contained /^\s*ManifestFormat\s*=\s*/ nextgroup=sdManifestFormat
syn match sdSysupdateSourceKey contained /^\s*ManifestPath\s*=\s*/ nextgroup=sdSourceUrl,sdFormatted
syn match sdSysupdateSourceKey contained /^\s*MatchXAttr\s*=\s*/ nextgroup=sdBool

syn region sdSysupdateTargetBlock matchgroup=sdHeader start=/^\s*\[Target\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysupdateTargetKey,@sdLine
syn match sdSysupdateTargetKey contained /^\s*Type\s*=\s*/ nextgroup=sdTargetType
syn match sdSysupdateTargetKey contained /^\s*Path\s*=\s*/ nextgroup=sdFilepathFmt,sdTargetPathAuto
syn match sdSysupdateTargetKey contained /^\s*PathRelativeTo\s*=\s*/ nextgroup=sdPathRelativeTo
syn match sdSysupdateTargetKey contained /^\s*MatchPattern\s*=\s*/ nextgroup=sdTargetPatternList
syn match sdSysupdateTargetKey contained /^\s*MatchPartitionType\s*=\s*/ nextgroup=sdGPTType,sdUUID
syn match sdSysupdateTargetKey contained /^\s*\%(MatchXAttr\|PartitionNoAuto\|PartitionGrowFileSystem\|PartitionZeroFill\|ReadOnly\|RemoveTemporary\)\s*=\s*/ nextgroup=sdBool
syn match sdSysupdateTargetKey contained /^\s*PartitionUUID\s*=\s*/ nextgroup=sdUUID
syn match sdSysupdateTargetKey contained /^\s*PartitionFlags\s*=\s*/ nextgroup=sdPartitionFlags
syn match sdSysupdateTargetKey contained /^\s*Mode\s*=\s*/ nextgroup=sdOctal
syn match sdSysupdateTargetKey contained /^\s*\%(TriesDone\|TriesLeft\)\s*=\s*/ nextgroup=sdUInt
syn match sdSysupdateTargetKey contained /^\s*InstancesMax\s*=\s*/ nextgroup=sdUInt,sdInstancesErr
syn match sdSysupdateTargetKey contained /^\s*CurrentSymlink\s*=\s*/ nextgroup=sdSymlinkPath

" names of .feature files, without the suffix
syn match   sdFeatureName    contained /[^[:space:]\\]\S*/
syn region  sdFeatureList    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdFeatureName,@sdList
" Source: src/sysupdate/sysupdate-resource.c — resource_type_table[]
syn keyword sdSourceType     contained url-file url-tar tar regular-file directory subvolume
syn keyword sdTargetType     contained partition regular-file directory subvolume
" Source: src/sysupdate/sysupdate-resource.c — path_relative_to_table[]
syn keyword sdPathRelativeTo contained root esp xbootldr boot explicit
" Source: src/sysupdate/sysupdate-transfer.c — transfer_read_definition()
syn keyword sdManifestFormat contained sha256sums uapi16
syn keyword sdTargetPathAuto contained auto
" Source: src/basic/web-util.c — file_url_is_valid(), provider_url_is_valid()
syn match   sdSourceUrl      contained /\%(https\=:\/\/\|file:\/\)[!-~]\+\S\@!/ contains=@sdFormat
syn match   sdSourceUrl      contained /provider:\[\/[^][:cntrl:]]\+\]\/[^/?#[:cntrl:]][^?#[:cntrl:]]*$/ contains=@sdFormat
" Source: src/basic/parse-util.c — safe_atoux64()
syn match   sdPartitionFlags contained /+\=\%(0[xX]\)\=0*\x\{1,16}\S\@!/
" at least two instances are kept
" Source: src/sysupdate/sysupdate-transfer.c — transfer_set_instances_max()
syn match   sdInstancesErr   contained /+\=\%(0[xXbB]\)\=0*[01]\S\@!/
" relative or absolute
syn region  sdSymlinkPath    contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdFormat,sdDotDotErr,@sdCont

" A pattern consists of literal characters and wildcards, one of them has to be
" '@v'. There must be a literal character between two wildcards.
" Source: src/sysupdate/sysupdate-pattern.c — pattern_split()
let s:pattern = '\%(\%([^@[:space:]]\|@[^v[:space:]]\)*@v\)\@=\%(\%([^@$*?[\]!\\|[:space:]]\|@@\|\\\S\)\|@[vuftmsdlargh]\%(@[^@]\)\@!\)\+\%(\S\@!\|\\\n\)\@='
exe 'syn match sdSourcePattern  contained /\%(\*\*\/\)\=' .. s:pattern .. '/ contains=@sdFormat,sdPatternField,sdPatternGlob'
exe 'syn match sdTargetPattern  contained /' .. s:pattern .. '/ contains=@sdFormat,sdPatternField'
syn match   sdPatternField   contained /@[@vuftmsdlargh]/
syn match   sdPatternGlob    contained /\*\*\//
syn region  sdSourcePatternList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdSourcePattern,@sdList
syn region  sdTargetPatternList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdTargetPattern,@sdList

" === 2. [Feature]: see sysupdate.feature(5) ===
" Source: src/sysupdate/sysupdate-feature.c — feature_read_definition()

syn region sdSysupdateFeatureBlock matchgroup=sdHeader start=/^\s*\[Feature\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysupdateFeatureKey,sdSysupdateSuggestKey,@sdLine
syn match sdSysupdateFeatureKey contained /^\s*Description\s*=\s*/ nextgroup=sdDescription
syn match sdSysupdateFeatureKey contained /^\s*\%(Documentation\|AppStream\)\s*=\s*/ nextgroup=sdHttpUrl
syn match sdSysupdateFeatureKey contained /^\s*Enabled\s*=\s*/ nextgroup=sdBool

" === 3. [Component]: see sysupdate.component(5) ===
" Source: src/sysupdate/sysupdate-component.c — component_read_definition()

syn region sdSysupdateComponentBlock matchgroup=sdHeader start=/^\s*\[Component\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdSysupdateComponentKey,sdSysupdateSuggestKey,@sdLine
syn match sdSysupdateComponentKey contained /^\s*Description\s*=\s*/ nextgroup=sdDescription
syn match sdSysupdateComponentKey contained /^\s*Documentation\s*=\s*/ nextgroup=sdHttpUrl
syn match sdSysupdateComponentKey contained /^\s*Enabled\s*=\s*/ nextgroup=sdBool
syn match sdSysupdateComponentKey contained /^\s*SuccessAction\s*=\s*/ nextgroup=sdSuccessAction
syn match sdSysupdateComponentKey contained /^\s*FailureAction\s*=\s*/ nextgroup=sdFailureAction
syn match sdSysupdateComponentKey contained /^\s*\%(MinVersion\|MaxVersion\|ProtectVersion\)\s*=\s*/ nextgroup=sdSysupdateVersion

" Source: src/sysupdate/sysupdate-component.c — component_success_action_table[], component_failure_action_table[]
syn keyword sdSuccessAction contained continue restart
syn keyword sdFailureAction contained continue fail

" === 4. Definitions used by more than one section ===

" --- Conditions: see systemd.unit(5) ---
syn match sdSysupdateSuggestKey contained /^\s*Suggest\s*=\s*/ nextgroup=sdBool
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnArchitecture\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdArch,sdArchNative,sdSpecifiers
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnFirmware\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFirmware,sdFirmwareArg,sdSpecifiers
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnVirtualization\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdVirtType,sdVirtClass,sdBool,sdSpecifiers
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnFraction\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondFractionTag,sdPermyriad,sdSpecifiers
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnVersion\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=@sdVersion
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnCredential\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCredentialName
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnSecurity\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdSecurityType,sdSpecifiers
syn match sdSysupdateSuggestKey contained /^\s*SuggestOnOSRelease\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdCondOSRelease
syn match sdSysupdateSuggestKey contained /^\s*\%(SuggestOnHost\|SuggestOnKernelCommandLine\|SuggestOnMachineTag\)\s*=\s*|\=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdFormatted

" --- Value types ---
syn region  sdDescription      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=@sdCont,@Spell
" Source: src/shared/version-util.c — version_is_valid()
syn match   sdSysupdateVersion contained /\%([A-Za-z0-9.~^_+-]\|%\a\)\+\S\@!/ contains=@sdFormat
" Source: src/basic/web-util.c — http_url_is_valid()
syn match   sdHttpUrl          contained /https\=:\/\/[!-~]\+\S\@!/ contains=@sdFormat

" === 5. Highlight definitions ===

" --- Key links ---
hi def link sdSysupdateTransferKey  sdKey
hi def link sdSysupdateSourceKey    sdKey
hi def link sdSysupdateTargetKey    sdKey
hi def link sdSysupdateFeatureKey   sdKey
hi def link sdSysupdateComponentKey sdKey
hi def link sdSysupdateSuggestKey   sdKey

" --- Value links ---
hi def link sdSourceType       sdValue
hi def link sdTargetType       sdValue
hi def link sdPathRelativeTo   sdValue
hi def link sdManifestFormat   sdValue
hi def link sdTargetPathAuto   sdValue
hi def link sdSourceUrl        sdValue
hi def link sdPartitionFlags   sdValue
hi def link sdSuccessAction    sdValue
hi def link sdFailureAction    sdValue
hi def link sdSysupdateVersion sdValue
hi def link sdHttpUrl          sdValue

hi def link sdInstancesErr Error

" --- Symbol links ---
hi def link sdPatternField sdSymbol
hi def link sdPatternGlob  sdSymbol

let b:current_syntax = "systemdsysupdate"

let &cpo = s:cpo_save
unlet s:cpo_save
