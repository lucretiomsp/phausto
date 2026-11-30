"
# DX7 LFO (dx.lfo)

The DX7 LFO, after Dexed. It has two outputs, both between 0 and 1: the LFO value and the delay ramp (0 while the LFO delay runs, then up to 1). The operator multiplies its modulation depth by the second one.

## Parameters
**wave**: 0 = triangle, 1 = saw down, 2 = saw up, 3 = square, 4 = sine, 5 = sample & hold
**delay**: LFO delay (0-99)
**sync**: 1 = restart on every note
**speed**: LFO speed (0-99)
**gate**: note on

"
Class {
	#name : 'Dx7Lfo',
	#superclass : 'UnitGenerator',
	#instVars : [
		'wave',
		'delay',
		'sync',
		'speed',
		'gate'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'converting' }
Dx7Lfo >> asBox [

	^ self wave asBox , self delay asBox , self sync asBox , self speed asBox , self gate asBox connectTo: self code asBox
]

{ #category : 'accessing' }
Dx7Lfo >> delay [

	^ delay
]

{ #category : 'accessing' }
Dx7Lfo >> delay: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Lfo >> gate [

	^ gate
]

{ #category : 'accessing' }
Dx7Lfo >> gate: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'initialization' }
Dx7Lfo >> initialize [

	super initialize.
	numberOfOutputs := 2.
	processExpression := 'process = dx.lfo;'.
	"wave: 0 = triangle, 1 = saw down, 2 = saw up, 3 = square, 4 = sine, 5 = sample & hold"
	wave := PhNumEntry new label: self label , 'Wave' values: #( 0 0 5 1 ).
	delay := PhHSlider new label: self label , 'Delay' values: #( 0 0 99 1 ).
	sync := PhNumEntry new label: self label , 'Sync' values: #( 1 0 1 1 ).
	speed := PhHSlider new label: self label , 'Speed' values: #( 35 0 99 1 ).
	gate := PhButton new label: self label , 'Gate'
]

{ #category : 'accessing' }
Dx7Lfo >> speed [

	^ speed
]

{ #category : 'accessing' }
Dx7Lfo >> speed: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Lfo >> sync [

	^ sync
]

{ #category : 'accessing' }
Dx7Lfo >> sync: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7Lfo >> wave [

	^ wave
]

{ #category : 'accessing' }
Dx7Lfo >> wave: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]
