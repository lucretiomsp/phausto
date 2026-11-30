"
Cross a single signal and a bus of N signals: (_, si.bus(N)) -> (si.bus(N), _).

Faust: `ro.cross1n` (N+1 in / N+1 out)

## Parameters
**busSize:** the number of signals in the second bus (Integer constant)

## Example
```language=Pharo
(PhCross1n new busSize: 3) faustExpression. ""'ro.cross1n(3)'""
```
"
Class {
	#name : 'PhCross1n',
	#superclass : 'PhRoute',
	#instVars : [
		'busSize'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCross1n class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#busSize -> 'the number of signals in the second bus (Integer constant)') }
]

{ #category : 'faust' }
PhCross1n class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #busSize )
]

{ #category : 'faust' }
PhCross1n class >> faustName [

	^ 'cross1n'
]

{ #category : 'accessing' }
PhCross1n >> busSize [

	^ busSize
]

{ #category : 'accessing' }
PhCross1n >> busSize: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhCross1n >> initializeArguments [

	busSize := 3
]

{ #category : 'validating' }
PhCross1n >> validateArguments [

	self validate: busSize named: 'busSize' atLeast: 1
]
