"
Tests of the algorithm table: the routing of the Cmajor AlgorithmMatrix, and the chart levels.
"
Class {
	#name : 'PhTX81ZAlgorithmTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testCarriers [

	self
		assert: (PhTX81ZAlgorithm number: 1) carriers equals: #( 1 );
		assert: (PhTX81ZAlgorithm number: 5) carriers equals: #( 1 3 );
		assert: (PhTX81ZAlgorithm number: 8) carriers equals: #( 1 2 3 4 )
]

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testEveryOperatorIsHeardOrModulates [

	PhTX81ZAlgorithm all do: [ :algorithm |
		algorithm operators do: [ :operator |
			self assert: ((algorithm isCarrier: operator) or: [ (algorithm modulatedBy: operator) notEmpty ]) ] ]
]

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testLevels [

	| stack |
	stack := PhTX81ZAlgorithm number: 1.
	self assert: (stack operators collect: [ :each | stack levelOf: each ]) asArray equals: #( 0 1 2 3 ).
	self assert: ((PhTX81ZAlgorithm number: 6) levelOf: 4) equals: 1
]

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testModulatorsInDescendingOrder [

	self
		assert: ((PhTX81ZAlgorithm number: 3) modulatorsOf: 1) asArray equals: #( 4 2 );
		assert: ((PhTX81ZAlgorithm number: 2) modulatorsOf: 2) asArray equals: #( 4 3 );
		assert: ((PhTX81ZAlgorithm number: 8) modulatorsOf: 1) isEmpty
]

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testNumbers [

	self assert: PhTX81ZAlgorithm count equals: 8.
	self should: [ PhTX81ZAlgorithm number: 9 ] raise: SubscriptOutOfBounds
]

{ #category : 'tests' }
PhTX81ZAlgorithmTest >> testOperatorFourIsNeverModulated [

	PhTX81ZAlgorithm all do: [ :each | self assert: (each modulatorsOf: 4) isEmpty ]
]
