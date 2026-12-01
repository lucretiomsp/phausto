"
Tests of the factory bank: 128 voices, A01 to D32, every value in range, copies handed out.
"
Class {
	#name : 'PhTX81ZBankTest',
	#superclass : 'TestCase',
	#instVars : [
		'bank'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZBankTest >> setUp [

	super setUp.
	bank := PhTX81ZBank factory
]

{ #category : 'tests' }
PhTX81ZBankTest >> testEveryValueIsInRange [

	bank do: [ :patch | patch valuesDo: [ :parameter :value | self assert: (parameter includes: value) ] ]
]

{ #category : 'tests' }
PhTX81ZBankTest >> testFactoryDataRowsAreComplete [

	PhTX81ZBank factoryData do: [ :row | self assert: row size equals: 52 ]
]

{ #category : 'tests' }
PhTX81ZBankTest >> testFirstVoiceIsGrandPiano [

	| piano |
	piano := bank at: 1.
	self
		assert: piano displayName equals: 'A01 GrandPiano';
		assert: (piano at: 'Algorithm') equals: 3;
		assert: (piano at: 'Pitch Offset') equals: -12;
		assert: (piano at: 'Osc 2 Freq Multiplier') equals: 4;
		assert: (piano at: 'Osc 4 Feedback') equals: 7;
		assert: (piano at: 'Osc 4 Decay Rate 2') equals: 12
]

{ #category : 'tests' }
PhTX81ZBankTest >> testLabelsRunFromA01ToD32 [

	| expected |
	expected := OrderedCollection new.
	#( 'A' 'B' 'C' 'D' ) do: [ :letter |
		1 to: 32 do: [ :n | expected add: letter , (n printPaddedWith: $0 to: 2) ] ].
	self assert: bank labels asArray equals: expected asArray
]

{ #category : 'tests' }
PhTX81ZBankTest >> testLookups [

	self
		assert: (bank labelled: 'C15') name equals: 'LatelyBass';
		assert: (bank named: 'LatelyBass') label equals: 'C15';
		assert: (bank indexOfLabel: 'D32') equals: 128.
	self should: [ bank labelled: 'E01' ] raise: NotFound
]

{ #category : 'tests' }
PhTX81ZBankTest >> testNavigationWraps [

	self
		assert: (bank indexAfter: 128) equals: 1;
		assert: (bank indexAfter: 5) equals: 6;
		assert: (bank indexBefore: 1) equals: 128;
		assert: (bank indexBefore: 6) equals: 5
]

{ #category : 'tests' }
PhTX81ZBankTest >> testPatchesAreCopies [

	| piano |
	piano := bank at: 1.
	piano at: 'Algorithm' put: 8.
	self assert: ((bank at: 1) at: 'Algorithm') equals: 3.
	self deny: (bank at: 1) identicalTo: (bank at: 1)
]

{ #category : 'tests' }
PhTX81ZBankTest >> testSize [

	self assert: bank size equals: 128
]
