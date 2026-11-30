"
# DX7 pitch envelope (dx.pitchenv)

The global pitch envelope of the DX7, after Dexed. The library's Q24 output is divided by 2^26 here, so the output is between -1 and 1, that is -4 to +4 octaves (multiply by 48 for semitones). Level 50 is the unshifted pitch.

## Parameters
**rate1..rate4**: rates (0-99)
**level1..level4**: levels (0-99, 50 = no shift)
**gate**: note on

"
Class {
	#name : 'Dx7PitchEnv',
	#superclass : 'UnitGenerator',
	#instVars : [
		'rate1',
		'rate2',
		'rate3',
		'rate4',
		'level1',
		'level2',
		'level3',
		'level4',
		'gate'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'converting' }
Dx7PitchEnv >> asBox [

	^ self rate1 asBox , self rate2 asBox , self rate3 asBox , self rate4 asBox , self level1 asBox , self level2 asBox
	  , self level3 asBox , self level4 asBox , self gate asBox connectTo: self code asBox
]

{ #category : 'accessing' }
Dx7PitchEnv >> gate [

	^ gate
]

{ #category : 'accessing' }
Dx7PitchEnv >> gate: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'initialization' }
Dx7PitchEnv >> initialize [

	super initialize.
	"the Q24 output divided by 2^26 gives -1..1, that is -4..+4 octaves"
	processExpression := 'process(r1, r2, r3, r4, l1, l2, l3, l4, gate) = dx.pitchenv((r1, r2, r3, r4), (l1, l2, l3, l4), gate) / 67108864.0;'.
	rate1 := PhHSlider new label: self label , 'R1' values: #( 99 0 99 1 ).
	rate2 := PhHSlider new label: self label , 'R2' values: #( 99 0 99 1 ).
	rate3 := PhHSlider new label: self label , 'R3' values: #( 99 0 99 1 ).
	rate4 := PhHSlider new label: self label , 'R4' values: #( 99 0 99 1 ).
	level1 := PhHSlider new label: self label , 'L1' values: #( 50 0 99 1 ).
	level2 := PhHSlider new label: self label , 'L2' values: #( 50 0 99 1 ).
	level3 := PhHSlider new label: self label , 'L3' values: #( 50 0 99 1 ).
	level4 := PhHSlider new label: self label , 'L4' values: #( 50 0 99 1 ).
	gate := PhButton new label: self label , 'Gate'
]

{ #category : 'accessing' }
Dx7PitchEnv >> level1 [

	^ level1
]

{ #category : 'accessing' }
Dx7PitchEnv >> level1: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> level2 [

	^ level2
]

{ #category : 'accessing' }
Dx7PitchEnv >> level2: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> level3 [

	^ level3
]

{ #category : 'accessing' }
Dx7PitchEnv >> level3: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> level4 [

	^ level4
]

{ #category : 'accessing' }
Dx7PitchEnv >> level4: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate1 [

	^ rate1
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate1: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate2 [

	^ rate2
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate2: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate3 [

	^ rate3
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate3: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate4 [

	^ rate4
]

{ #category : 'accessing' }
Dx7PitchEnv >> rate4: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]
