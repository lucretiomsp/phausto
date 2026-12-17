Class {
	#name : 'UnitGeneratorsTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
UnitGeneratorsTest >> testAbsoluteUGen [

self deny: SineOsc new absolute asDsp isNull.
]

{ #category : 'tests' }
UnitGeneratorsTest >> testDivideUGens [

	self deny: (SineOsc new / SquareOsc new) asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testEmptyUnitGeneratorAsDsp [

	self assert: UnitGenerator  new asDsp isNull equals: false
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFORandomPosAsDsp [

	self deny: LFORandomPos new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOSawAsDsp [

	self deny: LFOSaw new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOSawPosAsDsp [

	self assert: LFOSawPos  new asDsp isNull equals: false
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOSquareAsDsp [

	self deny: LFOSquare new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOSquarePosAsDsp [

	self deny: LFOSquarePos new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOTriAsDsp [

	self deny:  LFOTri  new asDsp isNull 
]

{ #category : 'tests' }
UnitGeneratorsTest >> testLFOTriPosAsDsp [

	self deny: LFOTriPos new asDsp isNull 
]

{ #category : 'tests' }
UnitGeneratorsTest >> testMergeWith [

| mergedUGens |
mergedUGens := PhLoopSpeed new mergeWith: PhBitCrusher new.
self assert: mergedUGens  class equals: PhMergeOperation  .
self assert: mergedUGens input class  equals: PhLoopSpeed.
self assert: mergedUGens output  class  equals: PhBitCrusher .

]

{ #category : 'tests' }
UnitGeneratorsTest >> testMultiplyUGens [

	self deny: (SineOsc new * SquareOsc new) asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testNoUnitGeneratorsatStartup [

	self assert: UnitGenerator instancesInDSPContext equals: 0.
	self
		assert: (UnitGenerator allSubclasses allSatisfy: [ :a | a instancesInDSPContext = 0 ])
		equals: true
]

{ #category : 'tests' }
UnitGeneratorsTest >> testNoiseAsDsp [

	self deny: Noise new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testParallelUGens [

	self deny: (SineOsc new , SquareOsc new) asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testPhClipAsDsp [

	self deny: SineOsc new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testPulseOscAsDsp [

	self deny: PulseOsc new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSetOscillatorParameters [

	| pulse |
	pulse := PulseOsc new.
	pulse uLevel: 0.5 asBox.
	pulse freq: #freq.
	pulse duty: 0.1.

	self assert: pulse uLevel class equals: PhBox.
	self assert: pulse uLevel asString trimLineSpaces equals: '0.5f'.
	self assert: pulse freq label equals: 'freq'.
	self assert: pulse duty init asString trimLineSpaces equals: '0.1'
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSparseNoiseAsDsp [

	self deny: SparseNoise new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSplitTo [

	| mergedUGens |
	mergedUGens := SineOsc new splitTo: ZitaLight new.
	self assert: mergedUGens class equals: PhSplitOperation.
	self assert: mergedUGens input class equals: SineOsc.
	self assert: mergedUGens output class equals: ZitaLight
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSquareOscAsDsp [

	self assert: SquareOsc new asDsp isNull equals: false
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSubtractUGens [

	self deny: (SineOsc new - SquareOsc new) asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testSumUGens [

self assert: (SineOsc new + SquareOsc new) asDsp isNull equals: false
]

{ #category : 'tests' }
UnitGeneratorsTest >> testTriOscAsDsp [

	self deny: TriOsc new asDsp isNull
]

{ #category : 'tests' }
UnitGeneratorsTest >> testZeroInstancesAtStartup [

"test at startup"
self assert: UnitGenerator instancesInDSPContext equals: 0
]
