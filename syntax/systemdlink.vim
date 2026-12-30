" Filename:     systemdlink.vim
" Purpose:      Vim syntax file
" Language:     systemd .link files, see systemd.link(5)
" Last Change:  systemd v263

if exists("b:current_syntax") && !exists("g:syntax_debug")
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" the line grammar, common value types, [Match], and [SR-IOV] are defined here
runtime syntax/shared/systemdnetworkcommon.vim

" The sections and directives are listed in the same order as in the manual page.
" Source: src/udev/net/link-config-gperf.gperf

" === 1. [Match] ===

syn region sdLinkMatchBlock matchgroup=sdHeader start=/^\s*\[Match\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdLinkMatchKey,sdNetMatchKey,sdNetConditionKey,@sdLine
syn match sdLinkMatchKey contained /^\s*OriginalName\s*=\s*!\=\s*/ contains=sdConditionFlag nextgroup=sdIfnameList

" === 2. [Link] ===

syn region sdLinkBlock matchgroup=sdHeader start=/^\s*\[Link\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdLinkKey,@sdLine
syn match sdLinkKey contained /^\s*Description\s*=\s*/ nextgroup=sdString
" --- Properties, names, and addresses ---
syn match sdLinkKey contained /^\s*Property\s*=\s*/ nextgroup=sdLinkPropertyList
syn match sdLinkKey contained /^\s*\%(ImportProperty\|UnsetProperty\)\s*=\s*/ nextgroup=sdLinkPropertyNames
syn match sdLinkKey contained /^\s*MACAddressPolicy\s*=\s*/ nextgroup=sdMACAddressPolicy
syn match sdLinkKey contained /^\s*MACAddress\s*=\s*/ nextgroup=sdHwAddr,@sdIPAddress
syn match sdLinkKey contained /^\s*NamePolicy\s*=\s*/ nextgroup=sdNamePolicyList
syn match sdLinkKey contained /^\s*Name\s*=\s*/ nextgroup=sdIfname
syn match sdLinkKey contained /^\s*AlternativeNamesPolicy\s*=\s*/ nextgroup=sdAltNamesPolicyList
syn match sdLinkKey contained /^\s*AlternativeName\s*=\s*/ nextgroup=sdIfnameAltList
syn match sdLinkKey contained /^\s*Alias\s*=\s*/ nextgroup=sdAsciiString
" --- Queues and sizes ---
syn match sdLinkKey contained /^\s*\%(TransmitQueues\|ReceiveQueues\)\s*=\s*/ nextgroup=sdQueueCount
syn match sdLinkKey contained /^\s*TransmitQueueLength\s*=\s*/ nextgroup=sdUInt
syn match sdLinkKey contained /^\s*MTUBytes\s*=\s*/ nextgroup=@sdMTU
syn match sdLinkKey contained /^\s*GenericSegmentOffloadMaxBytes\s*=\s*/ nextgroup=sdDatasize
syn match sdLinkKey contained /^\s*GenericSegmentOffloadMaxSegments\s*=\s*/ nextgroup=sdUInt
" --- Link settings ---
syn match sdLinkKey contained /^\s*BitsPerSecond\s*=\s*/ nextgroup=sdDatasize
syn match sdLinkKey contained /^\s*Duplex\s*=\s*/ nextgroup=sdDuplex
syn match sdLinkKey contained /^\s*AutoNegotiation\s*=\s*/ nextgroup=sdBool
syn match sdLinkKey contained /^\s*WakeOnLan\s*=\s*/ nextgroup=sdOff,sdWakeOnLanList
syn match sdLinkKey contained /^\s*WakeOnLanPassword\s*=\s*/ nextgroup=sdEtherAddr,sdFilepath
syn match sdLinkKey contained /^\s*Port\s*=\s*/ nextgroup=sdNetdevPort
syn match sdLinkKey contained /^\s*Advertise\s*=\s*/ nextgroup=sdLinkModeList
syn match sdLinkKey contained /^\s*MDI\s*=\s*/ nextgroup=sdMDI
" --- Offloads ---
syn match sdLinkKey contained /^\s*\%(ReceiveChecksumOffload\|TransmitChecksumOffload\|ScatterGather\|ScatterGatherFragmentList\|TCPSegmentationOffload\|TCPECNSegmentationOffload\|TCPMangleIdSegmentationOffload\|TCP6SegmentationOffload\|GenericSegmentationOffload\|PartialGenericSegmentationOffload\|GenericReceiveOffload\|GenericReceiveOffloadHardware\|GenericReceiveOffloadList\|GenericReceiveOffloadUDPForwarding\|LargeReceiveOffload\|ReceiveVLANCTAGHardwareAcceleration\|TransmitVLANCTAGHardwareAcceleration\|ReceiveVLANCTAGFilter\|TransmitVLANSTAGHardwareAcceleration\|NTupleFilter\|ReceiveFCS\|ReceiveAll\)\s*=\s*/ nextgroup=sdBool
" --- Channels, buffers, and flow control ---
syn match sdLinkKey contained /^\s*\%(RxChannels\|TxChannels\|OtherChannels\|CombinedChannels\|RxBufferSize\|RxMiniBufferSize\|RxJumboBufferSize\|TxBufferSize\)\s*=\s*/ nextgroup=sdUInt,sdMax,sdZeroErr
syn match sdLinkKey contained /^\s*\%(RxFlowControl\|TxFlowControl\|AutoNegotiationFlowControl\)\s*=\s*/ nextgroup=sdBool
" --- Coalescing ---
syn match sdLinkKey contained /^\s*\%(UseAdaptiveRxCoalesce\|UseAdaptiveTxCoalesce\)\s*=\s*/ nextgroup=sdBool
syn match sdLinkKey contained /^\s*\%(RxCoalesceSec\|RxCoalesceIrqSec\|RxCoalesceLowSec\|RxCoalesceHighSec\|TxCoalesceSec\|TxCoalesceIrqSec\|TxCoalesceLowSec\|TxCoalesceHighSec\|StatisticsBlockCoalesceSec\|CoalescePacketRateSampleIntervalSec\)\s*=\s*/ nextgroup=sdDuration
syn match sdLinkKey contained /^\s*RxCoalesceCQENSec\s*=\s*/ nextgroup=sdDurationNSec
syn match sdLinkKey contained /^\s*\%(RxMaxCoalescedFrames\|RxMaxCoalescedIrqFrames\|RxMaxCoalescedLowFrames\|RxMaxCoalescedHighFrames\|RxMaxCoalescedCQEFrames\|TxMaxCoalescedFrames\|TxMaxCoalescedIrqFrames\|TxMaxCoalescedLowFrames\|TxMaxCoalescedHighFrames\|CoalescePacketRateLow\|CoalescePacketRateHigh\)\s*=\s*/ nextgroup=sdUInt
" --- CPU affinity ---
syn match sdLinkKey contained /^\s*ReceivePacketSteeringCPUMask\s*=\s*/ nextgroup=sdCPUSet,sdCPUMask
syn match sdLinkKey contained /^\s*IRQAffinityPolicy\s*=\s*/ nextgroup=sdIRQAffinityPolicy
syn match sdLinkKey contained /^\s*IRQAffinity\s*=\s*/ nextgroup=sdCPUSet
syn match sdLinkKey contained /^\s*IRQAffinityNUMA\s*=\s*/ nextgroup=sdUInt,sdLocal
" --- SR-IOV ---
syn match sdLinkKey contained /^\s*SR-IOVVirtualFunctions\s*=\s*/ nextgroup=sdUInt
" --- Legacy (deprecated, accepted for compat) ---
syn match sdLinkKey contained /^\s*UDPSegmentationOffload\s*=\s*/ nextgroup=sdString

" Specifiers are only expanded in Property=, ImportProperty=, and UnsetProperty=
" Source: src/udev/net/link-config.c — link_specifier_table[]
syn match   sdLinkSpecErr        contained /%[A-Za-z0-9]/
syn match   sdLinkSpec           contained /%[%aAbBHlmMoqTvVwW]/
" Source: src/libsystemd/sd-device/device-private.c, src/shared/env-util.c — udev_property_name_is_valid()
syn match   sdLinkPropertyName   contained /\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*\S\@!/ contains=sdLinkSpecErr,sdLinkSpec
syn region  sdLinkPropertyNames  contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdLinkPropertyName,@sdList
syn match   sdLinkPropertyDef    contained /\%([A-Za-z_]\|%\a\)\%(\w\|%\a\)*=/ contains=sdLinkSpecErr,sdLinkSpec nextgroup=sdLinkPropertyValue
syn match   sdLinkPropertyValue  contained /\%([^[:space:]\\]\|\\\S\)\+/ contains=sdLinkSpecErr,sdLinkSpec,sdEscapeErr,sdEscape
syn region  sdLinkPropertyQuoted contained matchgroup=sdSymbol start=/"/ skip=/\\./ end=/"/ contains=sdLinkPropertyDef,sdLinkSpecErr,sdLinkSpec,sdEscapeErr,sdEscape,@sdCont
syn region  sdLinkPropertyList   contained start=/\ze\S/ skip=/\\$/ end=/$/ keepend contains=sdLinkPropertyDef,sdLinkPropertyQuoted,@sdList

" Source: src/udev/net/link-config.c — mac_address_policy_table[], irq_affinity_policy_table[]
syn keyword sdMACAddressPolicy   contained persistent random none
syn keyword sdIRQAffinityPolicy  contained single spread
" Source: src/shared/netif-naming-scheme.c — name_policy_table[], alternative_names_policy_table[]
syn keyword sdNamePolicy         contained kernel keep database onboard slot path mac
syn region  sdNamePolicyList     contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdNamePolicy,@sdList
syn keyword sdAltNamesPolicy     contained database onboard slot path mac
syn region  sdAltNamesPolicyList contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdAltNamesPolicy,@sdList
" Source: src/udev/net/link-config.c — config_parse_rx_tx_queues()
syn match   sdQueueCount         contained /+\=0*\%(1638[0-4]\|163[0-7]\d\|16[0-2]\d\d\|1[0-5]\d\{3}\|[1-9]\d\{,3}\)\S\@!/
syn keyword sdMax                contained max
syn keyword sdOff                contained off
syn keyword sdLocal              contained local
syn keyword sdCPUMask            contained disable all
" Source: src/shared/ethtool-util.c — duplex_table[], port_table[], wol_option_map[], config_parse_mdi()
syn keyword sdDuplex             contained full half
syn keyword sdNetdevPort         contained tp aui mii fibre bnc
syn keyword sdWakeOnLan          contained phy unicast multicast broadcast arp magic secureon
syn region  sdWakeOnLanList      contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdWakeOnLan,@sdList
syn keyword sdMDI                contained mdi straight mdi-x mdix crossover auto
"   - generated from ethtool-link-mode.inc in the build directory
syn keyword sdLinkMode           contained 10baset1brr-full 10baset1l-full 10baset1s-full 10baset1s-half 10baset1s-p2mp-half 10baset-full 10baset-half 100basefx-full 100basefx-half 100baset1-full 100baset-full 100baset-half 1000basekx-full 1000baset1-full 1000baset-full 1000baset-half 1000basex-full 2500baset-full 2500basex-full 5000baset-full 10000basecr-full 10000baseer-full 10000basekr-full 10000basekx4-full 10000baselrm-full 10000baselr-full 10000baser-fec 10000basesr-full 10000baset-full 20000basekr2-full 20000basemld2-full 25000basecr-full 25000basekr-full 25000basesr-full 40000basecr4-full 40000basekr4-full 40000baselr4-full 40000basesr4-full 50000basecr2-full 50000basecr-full 50000basedr-full 50000basekr2-full 50000basekr-full 50000baselr-er-fr-full 50000basesr2-full 50000basesr-full 56000basecr4-full 56000basekr4-full 56000baselr4-full 56000basesr4-full 100000basecr2-full 100000basecr4-full 100000basecr-full 100000basedr2-full 100000basedr-full 100000basekr2-full 100000basekr4-full 100000basekr-full 100000baselr2-er2-fr2-full 100000baselr4-er4-full 100000baselr-er-fr-full 100000basesr2-full 100000basesr4-full 100000basesr-full 200000basecr2-full 200000basecr4-full 200000basecr-full 200000basedr2-full 200000basedr4-full 200000basedr-2-full 200000basedr-full 200000basekr2-full 200000basekr4-full 200000basekr-full 200000baselr2-er2-fr2-full 200000baselr4-er4-fr4-full 200000basesr2-full 200000basesr4-full 200000basesr-full 200000basevr-full 400000basecr2-full 400000basecr4-full 400000basecr8-full 400000basedr2-2-full 400000basedr2-full 400000basedr4-full 400000basedr8-full 400000basekr2-full 400000basekr4-full 400000basekr8-full 400000baselr4-er4-fr4-full 400000baselr8-er8-fr8-full 400000basesr2-full 400000basesr4-full 400000basesr8-full 400000basevr2-full 800000basecr4-full 800000basecr8-full 800000basedr4-2-full 800000basedr4-full 800000basedr8-2-full 800000basedr8-full 800000basekr4-full 800000basekr8-full 800000basesr4-full 800000basesr8-full 800000basevr4-full 800000basevr8-full 1600000basecr8-full 1600000basedr8-2-full 1600000basedr8-full 1600000basekr8-full asym-pause aui autonegotiation backplane bnc fec-baser fec-llrs fec-none fec-rs fibre mii pause tp
syn region  sdLinkModeList       contained start=/\ze\S/ skip=/\\$/ end=/$/ contains=sdLinkMode,@sdList

" === 3. [EnergyEfficientEthernet] ===

syn region sdLinkEEEBlock matchgroup=sdHeader start=/^\s*\[EnergyEfficientEthernet\]\s*$/ end=/^\s*\[/me=s-1 fold contains=sdLinkEEEKey,@sdLine
syn match sdLinkEEEKey contained /^\s*\%(Enable\|TxLowPowerIdle\)\s*=\s*/ nextgroup=sdBool
syn match sdLinkEEEKey contained /^\s*TxLowPowerIdleSec\s*=\s*/ nextgroup=sdDuration
syn match sdLinkEEEKey contained /^\s*LinkMode\s*=\s*/ nextgroup=sdLinkModeList

" === 4. Highlight definitions ===

" --- Key links ---
hi def link sdLinkMatchKey sdKey
hi def link sdLinkKey      sdKey
hi def link sdLinkEEEKey   sdKey

" --- Value links ---
hi def link sdMACAddressPolicy  sdValue
hi def link sdIRQAffinityPolicy sdValue
hi def link sdNamePolicy        sdValue
hi def link sdAltNamesPolicy    sdValue
hi def link sdQueueCount        sdValue
hi def link sdMax               sdValue
hi def link sdOff               sdValue
hi def link sdLocal             sdValue
hi def link sdCPUMask           sdValue
hi def link sdDuplex            sdValue
hi def link sdNetdevPort        sdValue
hi def link sdWakeOnLan         sdValue
hi def link sdMDI               sdValue
hi def link sdLinkMode          sdValue

" --- Other links ---
hi def link sdLinkPropertyName sdEnvDef
hi def link sdLinkPropertyDef  sdEnvDef
hi def link sdLinkSpec         Special
hi def link sdLinkSpecErr      Error

let b:current_syntax = "systemdlink"

let &cpo = s:cpo_save
unlet s:cpo_save
