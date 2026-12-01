"
Tests of the parameter catalogue: the 51 parameters of the Cmajor patch (50 patch values and Volume), plus the pitch wheel, with their names, ranges and defaults.
"
Class {
	#name : 'PhTX81ZParameterTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'tests' }
PhTX81ZParameterTest >> testCatalogueIsShared [

	self assert: PhTX81ZParameter all identicalTo: PhTX81ZParameter all.
	self assert: (PhTX81ZParameter named: 'Algorithm') identicalTo: PhTX81ZParameter algorithm
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testClampKeepsTheRange [

	| level |
	level := PhTX81ZParameter operator: 1 named: 'Level'.
	self
		assert: (level clamp: 120) equals: 99;
		assert: (level clamp: -3) equals: 0;
		assert: (level clamp: 50) equals: 50
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testCounts [

	self
		assert: PhTX81ZParameter all size equals: 52;
		assert: PhTX81ZParameter patchParameters size equals: 50;
		assert: (PhTX81ZParameter operatorParameters: 3) size equals: 12
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testDefaultsAreTheCmajorInitAnnotations [

	self
		assert: PhTX81ZParameter algorithm defaultValue equals: 2;
		assert: PhTX81ZParameter pitchOffset defaultValue equals: -12;
		assert: PhTX81ZParameter volume defaultValue equals: -6;
		assert: (PhTX81ZParameter operator: 3 named: 'Waveshape') defaultValue equals: 5;
		assert: (PhTX81ZParameter operator: 4 named: 'Feedback') defaultValue equals: 7;
		assert: (PhTX81ZParameter operator: 2 named: 'Freq Multiplier') defaultValue equals: 0.5
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testEveryDefaultIsInItsRange [

	PhTX81ZParameter all do: [ :each | self assert: (each includes: each defaultValue) ]
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testFaustPathReplacesSpaces [

	self assert: (PhTX81ZParameter operator: 1 named: 'Decay Rate 1') faustPath equals: 'Osc_1_Decay_Rate_1'
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testLabelsAreUnique [

	self assert: (PhTX81ZParameter all collect: [ :each | each label ]) asSet size equals: PhTX81ZParameter all size
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testOnlyThePitchWheelIsHidden [

	self assert: (PhTX81ZParameter all select: [ :each | each isHidden ]) asArray equals: { PhTX81ZParameter pitchBend }
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testPerformanceControlsAreNotPatchParameters [

	self
		deny: PhTX81ZParameter volume isPatchParameter;
		deny: PhTX81ZParameter pitchBend isPatchParameter;
		assert: PhTX81ZParameter algorithm isPatchParameter
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testPresetKeysAreTheCmajorEndpoints [

	self
		assert: PhTX81ZParameter algorithm presetKey equals: 'algorithmIn';
		assert: (PhTX81ZParameter operator: 2 named: 'Freq Multiplier') presetKey equals: 'osc2FreqMultiplierIn';
		assert: (PhTX81ZParameter operator: 4 named: 'Fixed Freq') presetKey equals: 'osc4FixedIn'
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testStringsConvertToParameters [

	self
		assert: 'Osc 2 KVS' asTX81ZParameter identicalTo: (PhTX81ZParameter operator: 2 named: 'KVS');
		assert: PhTX81ZParameter volume asTX81ZParameter identicalTo: PhTX81ZParameter volume
]

{ #category : 'tests' }
PhTX81ZParameterTest >> testUnknownLabelIsNotFound [

	self should: [ PhTX81ZParameter named: 'Osc 5 Level' ] raise: NotFound
]
