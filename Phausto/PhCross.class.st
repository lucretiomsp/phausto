"
Cross N signals: (x1, x2, .., xn) -> (xn, .., x2, x1). `cross` is a standard Faust function.

Faust: `ro.cross` (N in / N out)

## Parameters
**numberOfSignals:** the number of signals (Integer constant)

## Example
```language=Pharo
(SineOsc new freq: 200) , (SineOsc new freq: 300) , (SineOsc new freq: 400) => PhCross new.
(PhCross new numberOfSignals: 5) faustExpression. ""'ro.cross(5)'""
```
"
Class {
	#name : 'PhCross',
	#superclass : 'PhRoute',
	#instVars : [
		'numberOfSignals'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCross class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#numberOfSignals -> 'the number of signals (Integer constant)') }
]

{ #category : 'faust' }
PhCross class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #numberOfSignals )
]

{ #category : 'faust' }
PhCross class >> faustName [

	^ 'cross'
]

{ #category : 'initialization' }
PhCross >> initializeArguments [

	numberOfSignals := 3
]

{ #category : 'accessing' }
PhCross >> numberOfSignals [

	^ numberOfSignals
]

{ #category : 'accessing' }
PhCross >> numberOfSignals: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhCross >> validateArguments [

	self validate: numberOfSignals named: 'numberOfSignals' atLeast: 1
]
