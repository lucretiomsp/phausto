"
I am one of the 8 algorithms of the TX81Z: which operator modulates which, and which operators are carriers (heard). I am the single source of the routing: the Faust modulation matrix is generated from me (`PhTX81ZFaustSource>>matrixSection`) and the panel draws my chart.

My modulations are associations modulator -> modulated operator. As in the Cmajor `AlgorithmMatrix`, operator 4 is never modulated (its only input is its own feedback).

```
(PhTX81ZAlgorithm number: 5) carriers.
(PhTX81ZAlgorithm number: 5) modulatorsOf: 1.
(PhTX81ZAlgorithm number: 1) levelOf: 4.
```
"
Class {
	#name : 'PhTX81ZAlgorithm',
	#superclass : 'Object',
	#instVars : [
		'number',
		'modulations',
		'carriers'
	],
	#category : 'PhTX81Z-Model',
	#package : 'PhTX81Z',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhTX81ZAlgorithm class >> all [

	^ (1 to: self count) collect: [ :each | self number: each ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithm class >> count [

	^ self specs size
]

{ #category : 'instance creation' }
PhTX81ZAlgorithm class >> number: anInteger [

	| spec |
	(anInteger between: 1 and: self count) ifFalse: [
		^ SubscriptOutOfBounds signalFor: anInteger lowerBound: 1 upperBound: self count in: self ].
	spec := self specs at: anInteger.
	^ self new
		  setNumber: anInteger
		  modulations: (spec first collect: [ :pair | pair first -> pair second ])
		  carriers: spec second
]

{ #category : 'specs' }
PhTX81ZAlgorithm class >> specs [
	"for each algorithm: the pairs (modulator modulated), then the carriers; TX81Z::AlgorithmMatrix of the Cmajor patch"

	^ #( #( #( #( 2 1 ) #( 3 2 ) #( 4 3 ) ) #( 1 ) )
	     #( #( #( 2 1 ) #( 3 2 ) #( 4 2 ) ) #( 1 ) )
	     #( #( #( 2 1 ) #( 4 1 ) #( 3 2 ) ) #( 1 ) )
	     #( #( #( 2 1 ) #( 3 1 ) #( 4 3 ) ) #( 1 ) )
	     #( #( #( 2 1 ) #( 4 3 ) ) #( 1 3 ) )
	     #( #( #( 4 1 ) #( 4 2 ) #( 4 3 ) ) #( 1 2 3 ) )
	     #( #( #( 4 3 ) ) #( 1 2 3 ) )
	     #( #( ) #( 1 2 3 4 ) ) )
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> carriers [
	"the operators summed into the output"

	^ carriers
]

{ #category : 'testing' }
PhTX81ZAlgorithm >> isCarrier: anOperator [

	^ carriers includes: anOperator
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> levelOf: anOperator [
	"0 for a carrier, 1 for an operator modulating a carrier, and so on: the row of the chart, counted from the bottom"

	(self isCarrier: anOperator) ifTrue: [ ^ 0 ].
	^ 1 + ((self modulatedBy: anOperator) inject: 0 into: [ :deepest :each | deepest max: (self levelOf: each) ])
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> modulatedBy: anOperator [
	"the operators anOperator modulates"

	^ (modulations select: [ :each | each key = anOperator ]) collect: [ :each | each value ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> modulations [
	"associations modulator -> modulated operator"

	^ modulations
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> modulatorsOf: anOperator [
	"the operators feeding anOperator's phase, in descending order (the order the Faust matrix sums them in)"

	^ ((modulations select: [ :each | each value = anOperator ]) collect: [ :each | each key ]) asSortedCollection: [ :a :b | a > b ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> number [

	^ number
]

{ #category : 'accessing' }
PhTX81ZAlgorithm >> operators [

	^ 1 to: PhTX81ZParameter operatorCount
]

{ #category : 'printing' }
PhTX81ZAlgorithm >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; print: number; nextPut: $)
]

{ #category : 'private' }
PhTX81ZAlgorithm >> setNumber: anInteger modulations: aCollectionOfAssociations carriers: anArray [

	number := anInteger.
	modulations := aCollectionOfAssociations asArray.
	carriers := anArray asArray
]
