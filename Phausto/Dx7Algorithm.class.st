"
# DX7 algorithm (dx.algorithm)

A whole 6-operator DX7 voice for one of the 32 algorithms, chosen when the code is compiled. It comes with its full Faust UI (feedback, transpose, pitch envelope, LFO, then per operator: tone, amplitude envelope, level, keyboard scaling). It is MIDI-compatible: freq, gain and gate are hidden controls.

```language=Pharo
dx := Dx7Algorithm algorithm: 5.
dsp := dx asDspMIDI.
dsp start.
```

Changing the algorithm means compiling a new DSP. One algorithm compiles in a few seconds. The Faust function `dx.algorithms`, all 32 in one DSP switchable live, is not wrapped: it takes several minutes to compile.

The controls are reached by address, for instance `/DX7/Global/Main/Feedback`, `/DX7/Global/LFO/Speed`, `/DX7/Operator_1/Level/Level`, `/DX7/Operator_6/Tone/Coarse`, `/DX7/freq`, `/DX7/gate`.

"
Class {
	#name : 'Dx7Algorithm',
	#superclass : 'UnitGenerator',
	#instVars : [
		'algorithm'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'instance creation' }
Dx7Algorithm class >> algorithm: anInteger [

	^ self new algorithm: anInteger
]

{ #category : 'accessing' }
Dx7Algorithm >> algorithm [

	^ algorithm
]

{ #category : 'initialization' }
Dx7Algorithm >> algorithm: anInteger [
	"algorithm identifier (1-32), fixed at compile time"

	(anInteger isInteger and: [ anInteger between: 1 and: 32 ]) ifFalse: [
		^ self error: 'DX7 algorithm must be an integer between 1 and 32' ].
	algorithm := anInteger.
	processExpression := 'process = dx.algorithm(' , anInteger printString , ');'
]

{ #category : 'initialization' }
Dx7Algorithm >> initialize [

	super initialize.
	self algorithm: 1
]
