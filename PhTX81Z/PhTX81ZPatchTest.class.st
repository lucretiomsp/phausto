"
Tests of patches: defaults, clamping, copies, and the two preset formats.
"
Class {
	#name : 'PhTX81ZPatchTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'tests' }
PhTX81ZPatchTest >> testAtPutAnswersTheClampedValue [

	| patch |
	patch := PhTX81ZPatch new.
	self assert: (patch at: 'Algorithm' put: 12) equals: 8.
	self assert: (patch at: 'Algorithm') equals: 8
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testCopiesAreIndependent [

	| patch copy |
	patch := PhTX81ZPatch new.
	copy := patch copy.
	copy at: 'Osc 1 Level' put: 10.
	self assert: (patch at: 'Osc 1 Level') equals: 99.
	self deny: copy equals: patch
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testEquality [

	self assert: PhTX81ZPatch new equals: PhTX81ZPatch new.
	self assert: PhTX81ZPatch new hash equals: PhTX81ZPatch new hash
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testFromPresetDictionary [
	"an entry of faust-tx81z presets/programs.json; missing values keep their default"

	| patch |
	patch := PhTX81ZPatch fromPresetDictionary: (Dictionary new
			          at: 'label' put: 'A01';
			          at: 'name' put: 'GrandPiano';
			          at: 'values' put: (Dictionary new
					           at: 'algorithmIn' put: 3;
					           at: 'osc2FreqMultiplierIn' put: 4;
					           yourself);
			          yourself).
	self
		assert: patch displayName equals: 'A01 GrandPiano';
		assert: (patch at: 'Algorithm') equals: 3;
		assert: (patch at: 'Osc 2 Freq Multiplier') equals: 4;
		assert: (patch at: 'Osc 1 Level') equals: 99
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testNewHasTheDefaults [

	| patch |
	patch := PhTX81ZPatch new.
	patch valuesDo: [ :parameter :value | self assert: value equals: parameter defaultValue ]
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testPerformanceControlsAreRejected [

	self should: [ PhTX81ZPatch new at: 'Volume' put: -10 ] raise: Error.
	self should: [ PhTX81ZPatch new at: 'Pitch Bend' ] raise: Error
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testPresetArrayRoundTrip [

	| patch |
	patch := PhTX81ZPatch new.
	patch name: 'Test'; label: 'X01'.
	patch at: 'Osc 3 Decay Level' put: 9.
	self assert: (PhTX81ZPatch fromPresetArray: patch asPresetArray) equals: patch
]

{ #category : 'tests' }
PhTX81ZPatchTest >> testValuesDoFollowsTheCatalogue [

	| parameters |
	parameters := OrderedCollection new.
	PhTX81ZPatch new valuesDo: [ :parameter :value | parameters add: parameter ].
	self assert: parameters asArray equals: PhTX81ZParameter patchParameters asArray
]
