"
Sort N parallel signals in ascending order, sample by sample, with the Bubble Sort algorithm (Dario Sanfilippo). It always performs the worst-case computation, O(n^2): PhBitonicSort needs fewer comparators.

Faust: `ro.bubbleSort` (N in / N out)

## Parameters
**numberOfSignals:** the number of signals (Integer constant)

## Example
```language=Pharo
(PhBubbleSort new numberOfSignals: 3) faustExpression. ""'ro.bubbleSort(3)'""
```
"
Class {
	#name : 'PhBubbleSort',
	#superclass : 'PhRoute',
	#instVars : [
		'numberOfSignals'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhBubbleSort class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#numberOfSignals -> 'the number of signals (Integer constant)') }
]

{ #category : 'faust' }
PhBubbleSort class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #numberOfSignals )
]

{ #category : 'faust' }
PhBubbleSort class >> faustName [

	^ 'bubbleSort'
]

{ #category : 'initialization' }
PhBubbleSort >> initializeArguments [

	numberOfSignals := 4
]

{ #category : 'accessing' }
PhBubbleSort >> numberOfSignals [

	^ numberOfSignals
]

{ #category : 'accessing' }
PhBubbleSort >> numberOfSignals: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhBubbleSort >> validateArguments [

	self validate: numberOfSignals named: 'numberOfSignals' atLeast: 1
]
