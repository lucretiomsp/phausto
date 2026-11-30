"
# DX7 operator (dx.operator)

A phase-modulable sine oscillator driven by the DX7 amplitude envelope, with the DX7 LFO, pitch envelope, keyboard level/rate scaling and velocity. From the Faust dx7 library 2.0 (David Braun, after Dexed).

```language=Pharo
op := Dx7Op new.
op freqCoarse: 2; detune: 3; lfoWave: 4; lfoPMD: 30.
op asDsp start.
```

## Parameters
**mode**: 0 = ratio, 1 = fixed frequency
**freqCoarse**: coarse frequency (0-31, 0 is a ratio of 0.5)
**freqFine**: fine frequency (0-99)
**detune**: detune (-7 - 7)
**outLevel**: output level (0-99)
**egRate1..egRate4**, **egLevel1..egLevel4**: amplitude envelope rates and levels (0-99)
**keyVelSens**: key velocity sensitivity (0-7)
**ampModSens**: amplitude modulation sensitivity (0-3)
**rateScale**: envelope rate scaling (0-7)
**breakpoint**: keyboard level scaling break point (0-99)
**breakpointLDepth**, **breakpointRDepth**: scaling depths (0-99)
**breakpointLCurve**, **breakpointRCurve**: scaling curves (0 = -LIN, 1 = -EXP, 2 = +EXP, 3 = +LIN)
**lfoWave**: 0 = triangle, 1 = saw down, 2 = saw up, 3 = square, 4 = sine, 5 = sample & hold
**lfoSpeed**, **lfoDelay**, **lfoPMD**, **lfoAMD**: LFO speed, delay, pitch and amplitude modulation depths (0-99)
**lfoSync**: 1 = the LFO restarts on every note
**lfoPitchModSens**: LFO pitch modulation sensitivity (0-7)
**oscKeySync**: 1 = the oscillator phase restarts on every note
**pitchEgRate1..4**, **pitchEgLevel1..4**: pitch envelope (0-99, level 50 = no shift)
**transpose**: transpose in semitones (-24 - 24)
**phaseMod**: phase modulation input (-1 - 1), patch another operator here
**baseFreq**: frequency of the note (Hz)
**gain**: note velocity (0-1)
**gate**: note on

"
Class {
	#name : 'Dx7Op',
	#superclass : 'UnitGenerator',
	#instVars : [
		'mode',
		'freqCoarse',
		'freqFine',
		'detune',
		'outLevel',
		'egRate1',
		'egRate2',
		'egRate3',
		'egRate4',
		'egLevel1',
		'egLevel2',
		'egLevel3',
		'egLevel4',
		'keyVelSens',
		'ampModSens',
		'rateScale',
		'breakpoint',
		'breakpointLDepth',
		'breakpointRDepth',
		'breakpointLCurve',
		'breakpointRCurve',
		'lfoWave',
		'lfoSpeed',
		'lfoDelay',
		'lfoPMD',
		'lfoAMD',
		'lfoSync',
		'lfoPitchModSens',
		'oscKeySync',
		'pitchEgRate1',
		'pitchEgRate2',
		'pitchEgRate3',
		'pitchEgRate4',
		'pitchEgLevel1',
		'pitchEgLevel2',
		'pitchEgLevel3',
		'pitchEgLevel4',
		'transpose',
		'phaseMod',
		'baseFreq',
		'gain',
		'gate'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'accessing' }
Dx7Op >> ampModSens [

	^ ampModSens
]

{ #category : 'accessing' }
Dx7Op >> ampModSens: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'converting' }
Dx7Op >> asBox [

	^ self mode asBox , self freqCoarse asBox , self freqFine asBox , self detune asBox , self outLevel asBox , self egRate1 asBox
	  , self egRate2 asBox , self egRate3 asBox , self egRate4 asBox , self egLevel1 asBox , self egLevel2 asBox
	  , self egLevel3 asBox , self egLevel4 asBox , self keyVelSens asBox , self ampModSens asBox , self rateScale asBox
	  , self breakpoint asBox , self breakpointLDepth asBox , self breakpointRDepth asBox , self breakpointLCurve asBox
	  , self breakpointRCurve asBox , self lfoWave asBox , self lfoSpeed asBox , self lfoDelay asBox , self lfoPMD asBox
	  , self lfoAMD asBox , self lfoSync asBox , self lfoPitchModSens asBox , self oscKeySync asBox , self pitchEgRate1 asBox
	  , self pitchEgRate2 asBox , self pitchEgRate3 asBox , self pitchEgRate4 asBox , self pitchEgLevel1 asBox
	  , self pitchEgLevel2 asBox , self pitchEgLevel3 asBox , self pitchEgLevel4 asBox , self transpose asBox , self phaseMod asBox
	  , self baseFreq asBox , self gain asBox , self gate asBox connectTo: self code asBox
]

{ #category : 'accessing' }
Dx7Op >> baseFreq [ 

^ baseFreq
]

{ #category : 'accessing' }
Dx7Op >> baseFreq: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol 

]

{ #category : 'accessing' }
Dx7Op >> breakpoint [

	^ breakpoint
]

{ #category : 'accessing' }
Dx7Op >> breakpoint: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> breakpointLCurve [

	^ breakpointLCurve
]

{ #category : 'accessing' }
Dx7Op >> breakpointLCurve: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> breakpointLDepth [

	^ breakpointLDepth
]

{ #category : 'accessing' }
Dx7Op >> breakpointLDepth: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> breakpointRCurve [

	^ breakpointRCurve
]

{ #category : 'accessing' }
Dx7Op >> breakpointRCurve:aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> breakpointRDepth [

	^ breakpointRDepth
]

{ #category : 'accessing' }
Dx7Op >> breakpointRDepth: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> detune [

	^ detune
]

{ #category : 'accessing' }
Dx7Op >> detune: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egLevel1 [

	^ egLevel1
]

{ #category : 'accessing' }
Dx7Op >> egLevel1: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egLevel2 [

	^ egLevel2
]

{ #category : 'accessing' }
Dx7Op >> egLevel2:aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egLevel3 [

	^ egLevel3
]

{ #category : 'accessing' }
Dx7Op >> egLevel3: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egLevel4 [

	^ egLevel4
]

{ #category : 'accessing' }
Dx7Op >> egLevel4: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egRate1 [

	^ egRate1
]

{ #category : 'accessing' }
Dx7Op >> egRate1: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egRate2 [

	^ egRate2
]

{ #category : 'accessing' }
Dx7Op >> egRate2: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egRate3 [

	^ egRate3
]

{ #category : 'accessing' }
Dx7Op >> egRate3: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> egRate4 [

	^ egRate4
]

{ #category : 'accessing' }
Dx7Op >> egRate4: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> freqCoarse [

	^ freqCoarse
]

{ #category : 'accessing' }
Dx7Op >> freqCoarse: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> freqFine [

	^ freqFine
]

{ #category : 'accessing' }
Dx7Op >> freqFine: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> gain [

	^ gain
]

{ #category : 'accessing' }
Dx7Op >> gain: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> gate [

	^ gate
]

{ #category : 'accessing' }
Dx7Op >> gate: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'initialization' }
Dx7Op >> initialize [

	super initialize.
	processExpression := 'process = dx.operator;'.
	self initializeEgLevels.
	self initializeEgRates.
	self initializePitchEgLevels.
	self initializePitchEgRates.
	self initializeMiscParameters.
	self initializeBreakPoints.
	self initializeLfos.
	baseFreq := PhHSlider new label: self label , 'Freq' values: #( 440 20 4000 0.01 )
]

{ #category : 'initialization' }
Dx7Op >> initializeBreakPoints [

	breakpoint := PhHSlider new label: self label , 'Breakpoint' values: #( 0 0 99 1 ).
	breakpointLDepth := PhHSlider new label: self label , 'BreakpointLDepth' values: #( 0 0 99 1 ).
	breakpointRDepth := PhHSlider new label: self label , 'BreakpointRDepth' values: #( 0 0 99 1 ).
	"curves: 0 = -LIN, 1 = -EXP, 2 = +EXP, 3 = +LIN"
	breakpointLCurve := PhNumEntry new label: self label , 'BreakpointLCurve' values: #( 0 0 3 1 ).
	breakpointRCurve := PhNumEntry new label: self label , 'BreakpointRCurve' values: #( 0 0 3 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializeControlParameters [

	| g |
	super initializeControlParameters.

	g := #gate -> (PhControlParameter new
		      label: #gate;
		      description: 'Gate trigger';
		      min: 0;
		      max: 1;
		      value: self gate;
		      widgetType: #button).
		
	self controlParameters add: g
]

{ #category : 'initialization' }
Dx7Op >> initializeEgLevels [

	outLevel := PhHSlider new
		            label: self label , 'OutLevel'
		            values: #( 90 0 99 1 ).
	egLevel1 := PhHSlider new
		            label: self label , 'L1'
		            values: #(99 0 99 1 ).
	egLevel2 := PhHSlider new
		            label: self label , 'L2'
		            values: #( 88 0 99 1 ).
	egLevel3 := PhHSlider new
		            label: self label , 'L3'
		            values: #( 96 0 99 1 ).
	egLevel4 := PhHSlider new
		            label: self label , 'L4'
		            values: #( 0 0 99 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializeEgRates [

	rateScale := PhHSlider new label: self label , 'RateScale' values: #( 0 0 7 1 ).
	egRate1 := PhHSlider new label: self label , 'R1' values: #( 72 0 99 1 ).
	egRate2 := PhHSlider new label: self label , 'R2' values: #( 75 0 99 1 ).
	egRate3 := PhHSlider new label: self label , 'R3' values: #( 49 0 99 1 ).
	egRate4 := PhHSlider new label: self label , 'R4' values: #( 71 0 99 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializeLfos [
	"wave: 0 = triangle, 1 = saw down, 2 = saw up, 3 = square, 4 = sine, 5 = sample & hold"

	lfoWave := PhNumEntry new label: self label , 'LfoWave' values: #( 0 0 5 1 ).
	lfoSpeed := PhHSlider new label: self label , 'LfoSpeed' values: #( 35 0 99 1 ).
	lfoDelay := PhHSlider new label: self label , 'LfoDelay' values: #( 0 0 99 1 ).
	lfoPMD := PhHSlider new label: self label , 'LfoPMD' values: #( 0 0 99 1 ).
	lfoAMD := PhHSlider new label: self label , 'LfoAMD' values: #( 0 0 99 1 ).
	lfoSync := PhNumEntry new label: self label , 'LfoSync' values: #( 1 0 1 1 ).
	lfoPitchModSens := PhHSlider new label: self label , 'LfoPitchModSens' values: #( 3 0 7 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializeMiscParameters [
	"mode: 0 = ratio, 1 = fixed frequency"

	mode := PhNumEntry new label: self label , 'Mode' values: #( 0 0 1 1 ).
	oscKeySync := PhNumEntry new label: self label , 'OscKeySync' values: #( 1 0 1 1 ).
	gate := PhButton new label: self label , 'Gate'.
	"gain works as the note velocity (0-1)"
	gain := PhHSlider new label: self label , 'Gain' values: #( 0.8 0 1 0.001 ).
	keyVelSens := PhHSlider new label: self label , 'KeyVelSens' values: #( 0 0 7 1 ).
	ampModSens := PhNumEntry new label: self label , 'AmpModSens' values: #( 0 0 3 1 ).
	phaseMod := 0 asBox.
	"coarse 0 is a ratio of 0.5, 1 a ratio of 1"
	freqCoarse := PhHSlider new label: self label , 'FreqCoarse' values: #( 1 0 31 1 ).
	freqFine := PhHSlider new label: self label , 'FreqFine' values: #( 0 0 99 1 ).
	detune := PhHSlider new label: self label , 'Detune' values: #( 0 -7 7 1 ).
	transpose := PhHSlider new label: self label , 'Transpose' values: #( 0 -24 24 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializePitchEgLevels [
	"level 50 is the unshifted pitch"

	pitchEgLevel1 := PhHSlider new label: self label , 'PitchEgL1' values: #( 50 0 99 1 ).
	pitchEgLevel2 := PhHSlider new label: self label , 'PitchEgL2' values: #( 50 0 99 1 ).
	pitchEgLevel3 := PhHSlider new label: self label , 'PitchEgL3' values: #( 50 0 99 1 ).
	pitchEgLevel4 := PhHSlider new label: self label , 'PitchEgL4' values: #( 50 0 99 1 )
]

{ #category : 'initialization' }
Dx7Op >> initializePitchEgRates [

	pitchEgRate1 := PhHSlider new label: self label , 'PitchEgR1' values: #( 99 0 99 1 ).
	pitchEgRate2 := PhHSlider new label: self label , 'PitchEgR2' values: #( 99 0 99 1 ).
	pitchEgRate3 := PhHSlider new label: self label , 'PitchEgR3' values: #( 99 0 99 1 ).
	pitchEgRate4 := PhHSlider new label: self label , 'PitchEgR4' values: #( 99 0 99 1 )
]

{ #category : 'accessing' }
Dx7Op >> keyVelSens [

	^ keyVelSens
]

{ #category : 'accessing' }
Dx7Op >> keyVelSens: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoAMD [

	^ lfoAMD
]

{ #category : 'accessing' }
Dx7Op >> lfoAMD: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoDelay [

	^ lfoDelay
]

{ #category : 'accessing' }
Dx7Op >> lfoDelay: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoPMD [

	^ lfoPMD
]

{ #category : 'accessing' }
Dx7Op >> lfoPMD: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoPitchModSens [

	^ lfoPitchModSens
]

{ #category : 'accessing' }
Dx7Op >> lfoPitchModSens: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoSpeed [

	^ lfoSpeed
]

{ #category : 'accessing' }
Dx7Op >> lfoSpeed: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoSync [

	^ lfoSync
]

{ #category : 'accessing' }
Dx7Op >> lfoSync: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> lfoWave [

	^ lfoWave
]

{ #category : 'accessing' }
Dx7Op >> lfoWave: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> mode [

	^ mode
]

{ #category : 'accessing' }
Dx7Op >> mode: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> oscKeySync [

	^ oscKeySync
]

{ #category : 'accessing' }
Dx7Op >> oscKeySync: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> outLevel [

	^ outLevel
]

{ #category : 'accessing' }
Dx7Op >> outLevel: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> phaseMod [

	^ phaseMod
]

{ #category : 'accessing' }
Dx7Op >> phaseMod: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel1 [

	^ pitchEgLevel1
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel1: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel2 [

	^ pitchEgLevel2
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel2: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel3 [

	^ pitchEgLevel3
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel3: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel4 [

	^ pitchEgLevel4
]

{ #category : 'accessing' }
Dx7Op >> pitchEgLevel4: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate1 [

	^ pitchEgRate1
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate1: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate2 [

	^ pitchEgRate2
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate2: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate3 [

	^ pitchEgRate3
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate3: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate4 [

	^ pitchEgRate4
]

{ #category : 'accessing' }
Dx7Op >> pitchEgRate4: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> rateScale [

	^ rateScale
]

{ #category : 'accessing' }
Dx7Op >> rateScale: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Op >> transpose [

	^ transpose
]

{ #category : 'accessing' }
Dx7Op >> transpose: aNumberOrABoxOrASymbol [

<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]
