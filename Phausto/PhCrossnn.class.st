"
Cross two buses of N signals: (si.bus(N), si.bus(N)) -> the second bus first.
`n` / `n:` are kept as aliases of `busSize` / `busSize:`.

Faust: `ro.crossnn` (2N in / 2N out)

## Parameters
**busSize:** the number of signals in the bus (Integer constant)

## Example
```language=Pharo
(PhCrossnn new busSize: 2) faustExpression. ""'ro.crossnn(2)'""
```
"
Class {
	#name : 'PhCrossnn',
	#superclass : 'PhRoute',
	#instVars : [
		'busSize'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCrossnn class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#busSize -> 'the number of signals in the bus (Integer constant)') }
]

{ #category : 'faust' }
PhCrossnn class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #busSize )
]

{ #category : 'faust' }
PhCrossnn class >> faustName [

	^ 'crossnn'
]

{ #category : 'accessing' }
PhCrossnn >> busSize [

	^ busSize
]

{ #category : 'accessing' }
PhCrossnn >> busSize: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhCrossnn >> initializeArguments [

	busSize := 2
]

{ #category : 'accessing' }
PhCrossnn >> n [
	"alias of busSize, the name of the first Phausto version"

	^ self busSize
]

{ #category : 'accessing' }
PhCrossnn >> n: anInteger [
	"alias of busSize:, the name of the first Phausto version"

	self busSize: anInteger
]

{ #category : 'validating' }
PhCrossnn >> validateArguments [

	self validate: busSize named: 'busSize' atLeast: 1
]
