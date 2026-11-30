"
Addition (first half of the outputs) then subtraction (second half) of interleaved signals: for 2 signals (a + b, a - b), the mid/side matrix.

Faust: `ro.butterfly` (N in / N out)

## Parameters
**numberOfSignals:** N, the size of the butterfly (even Integer constant)

## Example
```language=Pharo
""mid / side of two oscillators""
(SineOsc new freq: 220) , (SineOsc new freq: 330) => (PhButterfly new numberOfSignals: 2).
```
"
Class {
	#name : 'PhButterfly',
	#superclass : 'PhRoute',
	#instVars : [
		'numberOfSignals'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhButterfly class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#numberOfSignals -> 'N, the size of the butterfly (even Integer constant)') }
]

{ #category : 'faust' }
PhButterfly class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #numberOfSignals )
]

{ #category : 'faust' }
PhButterfly class >> faustName [

	^ 'butterfly'
]

{ #category : 'initialization' }
PhButterfly >> initializeArguments [

	numberOfSignals := 4
]

{ #category : 'accessing' }
PhButterfly >> numberOfSignals [

	^ numberOfSignals
]

{ #category : 'accessing' }
PhButterfly >> numberOfSignals: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhButterfly >> validateArguments [

	self validateEven: numberOfSignals named: 'numberOfSignals'
]
