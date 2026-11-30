"
Cross a bus of N signals and a single signal: (si.bus(N), _) -> (_, si.bus(N)).

Faust: `ro.crossn1` (N+1 in / N+1 out)

## Parameters
**busSize:** the number of signals in the first bus (Integer constant)

## Example
```language=Pharo
(PhCrossn1 new busSize: 3) faustExpression. ""'ro.crossn1(3)'""
```
"
Class {
	#name : 'PhCrossn1',
	#superclass : 'PhRoute',
	#instVars : [
		'busSize'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCrossn1 class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#busSize -> 'the number of signals in the first bus (Integer constant)') }
]

{ #category : 'faust' }
PhCrossn1 class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #busSize )
]

{ #category : 'faust' }
PhCrossn1 class >> faustName [

	^ 'crossn1'
]

{ #category : 'accessing' }
PhCrossn1 >> busSize [

	^ busSize
]

{ #category : 'accessing' }
PhCrossn1 >> busSize: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhCrossn1 >> initializeArguments [

	busSize := 3
]

{ #category : 'validating' }
PhCrossn1 >> validateArguments [

	self validate: busSize named: 'busSize' atLeast: 1
]
