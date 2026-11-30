"
Cross a bus of N signals and a bus of M signals: (si.bus(N), si.bus(M)) -> (si.bus(M), si.bus(N)).

Faust: `ro.crossNM` (N+M in / N+M out)

## Parameters
**firstBusSize:** N, the number of signals in the first bus (Integer constant)
**secondBusSize:** M, the number of signals in the second bus (Integer constant)

## Example
```language=Pharo
(PhCrossNM new firstBusSize: 2; secondBusSize: 3) faustExpression. ""'ro.crossNM(2, 3)'""
```
"
Class {
	#name : 'PhCrossNM',
	#superclass : 'PhRoute',
	#instVars : [
		'firstBusSize',
		'secondBusSize'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCrossNM class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#firstBusSize -> 'N, the number of signals in the first bus (Integer constant)').
		  (#secondBusSize -> 'M, the number of signals in the second bus (Integer constant)') }
]

{ #category : 'faust' }
PhCrossNM class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #firstBusSize #secondBusSize )
]

{ #category : 'faust' }
PhCrossNM class >> faustName [

	^ 'crossNM'
]

{ #category : 'accessing' }
PhCrossNM >> firstBusSize [

	^ firstBusSize
]

{ #category : 'accessing' }
PhCrossNM >> firstBusSize: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhCrossNM >> initializeArguments [

	firstBusSize := 2.
	secondBusSize := 3
]

{ #category : 'accessing' }
PhCrossNM >> secondBusSize [

	^ secondBusSize
]

{ #category : 'accessing' }
PhCrossNM >> secondBusSize: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhCrossNM >> validateArguments [

	self validate: firstBusSize named: 'firstBusSize' atLeast: 1.
	self validate: secondBusSize named: 'secondBusSize' atLeast: 1
]
