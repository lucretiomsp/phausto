"
# DX7 volume envelope (dx.env)

The amplitude envelope of a DX7 operator, after Dexed's msfa code, with rate scaling. Its output is an amplitude between 0 and 1 (the library's Q24 value through dx.q24_to_linear, halved as dx.operator does). Dx7Env is the simpler 4-point envelope of envelopes.lib (en.dx7envelope).

```language=Pharo
env := Dx7VolumeEnv new.
(SineOsc new * env) asDsp start.
```

## Parameters
**egRate1..egRate4**: rates (0-99)
**egLevel1..egLevel4**: levels (0-99)
**outLevel**: output level (0-99), put on Dexed's scale (scaleoutlevel << 5) in the Faust code
**rateScaling**: added to every rate (0-27); the rates saturate, so large values make every segment instantaneous
**gate**: note on

"
Class {
	#name : 'Dx7VolumeEnv',
	#superclass : 'UnitGenerator',
	#instVars : [
		'egRate1',
		'egRate2',
		'egRate3',
		'egRate4',
		'egLevel1',
		'egLevel2',
		'egLevel3',
		'egLevel4',
		'outLevel',
		'rateScaling',
		'gate'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'converting' }
Dx7VolumeEnv >> asBox [

	^ self egRate1 asBox , self egRate2 asBox , self egRate3 asBox , self egRate4 asBox , self egLevel1 asBox , self egLevel2 asBox
	  , self egLevel3 asBox , self egLevel4 asBox , self outLevel asBox , self rateScaling asBox , self gate asBox connectTo:
		  self code asBox
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel1 [

	^ egLevel1
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel1: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel2 [

	^ egLevel2
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel2: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel3 [

	^ egLevel3
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel3: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel4 [

	^ egLevel4
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egLevel4: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate1 [

	^ egRate1
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate1: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate2 [

	^ egRate2
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate2: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate3 [

	^ egRate3
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate3: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate4 [

	^ egRate4
]

{ #category : 'accessing' }
Dx7VolumeEnv >> egRate4: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> gate [

	^ gate
]

{ #category : 'accessing' }
Dx7VolumeEnv >> gate: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'initialization' }
Dx7VolumeEnv >> initialize [

	super initialize.
	"outLevel arrives in 0-99 and is put on Dexed's scale here; the Q24 output goes through dx.q24_to_linear and is halved, as dx.operator does, to stay within 0-1"
	processExpression := 'process(r1, r2, r3, r4, l1, l2, l3, l4, outLevel, rateScaling, gate) = dx.env((r1, r2, r3, r4), (l1, l2, l3, l4), int(dx.scaleoutlevel(outLevel)) << 5, rateScaling, gate) : dx.q24_to_linear : *(0.5);'.
	egRate1 := PhHSlider new label: self label , 'R1' values: #( 72 0 99 1 ).
	egRate2 := PhHSlider new label: self label , 'R2' values: #( 75 0 99 1 ).
	egRate3 := PhHSlider new label: self label , 'R3' values: #( 49 0 99 1 ).
	egRate4 := PhHSlider new label: self label , 'R4' values: #( 71 0 99 1 ).
	egLevel1 := PhHSlider new label: self label , 'L1' values: #( 99 0 99 1 ).
	egLevel2 := PhHSlider new label: self label , 'L2' values: #( 88 0 99 1 ).
	egLevel3 := PhHSlider new label: self label , 'L3' values: #( 96 0 99 1 ).
	egLevel4 := PhHSlider new label: self label , 'L4' values: #( 0 0 99 1 ).
	outLevel := PhHSlider new label: self label , 'OutLevel' values: #( 99 0 99 1 ).
	rateScaling := PhHSlider new label: self label , 'RateScaling' values: #( 0 0 27 1 ).
	gate := PhButton new label: self label , 'Gate'
]

{ #category : 'accessing' }
Dx7VolumeEnv >> outLevel [

	^ outLevel
]

{ #category : 'accessing' }
Dx7VolumeEnv >> outLevel: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'accessing' }
Dx7VolumeEnv >> rateScaling [

	^ rateScaling
]

{ #category : 'accessing' }
Dx7VolumeEnv >> rateScaling: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]
