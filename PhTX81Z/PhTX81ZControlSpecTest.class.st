"
Tests of how the panel presents values (params.js): labels, LCD titles, formats, skew and steps; and of the waveshape pictures.
"
Class {
	#name : 'PhTX81ZControlSpecTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'helpers' }
PhTX81ZControlSpecTest >> specFor: aLabel [

	^ PhTX81ZControlSpec for: aLabel
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testContinuousControlsAreNotStepped [

	self deny: (self specFor: 'Osc 1 Freq Multiplier') isStepped.
	self deny: (self specFor: 'Osc 1 Fixed Freq') isStepped.
	self assert: (self specFor: 'Osc 1 Level') isStepped.
	self assert: ((self specFor: 'Osc 1 Level') constrain: 41.6) equals: 42
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testEverySpecIsShared [

	self assert: (self specFor: 'Algorithm') identicalTo: (self specFor: PhTX81ZParameter algorithm)
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testFixedFrequencyFormat [

	| spec |
	spec := self specFor: 'Osc 2 Fixed Freq'.
	self
		assert: (spec format: 0) equals: 'OFF';
		assert: (spec format: 55.25) equals: '55.3Hz';
		assert: (spec format: 440) equals: '440Hz';
		assert: (spec format: 32640) equals: '32.6k'
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testFixedFrequencyIsSkewed [
	"value ~ position ^ 5: half the travel is 1/32 of the range"

	| spec |
	spec := self specFor: 'Osc 2 Fixed Freq'.
	self assert: ((spec fromNormalised: 0.5) closeTo: 32640 / 32 precision: 0.01).
	self assert: ((spec toNormalised: 32640 / 32) closeTo: 0.5 precision: 0.0001)
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testFormats [

	self
		assert: ((self specFor: 'Volume') format: -6) equals: '-6dB';
		assert: ((self specFor: 'Pitch Offset') format: 7) equals: '+7';
		assert: ((self specFor: 'Pitch Offset') format: -12) equals: '-12';
		assert: ((self specFor: 'Algorithm') format: 5) equals: 'ALG 5';
		assert: ((self specFor: 'Osc 3 Waveshape') format: 6) equals: 'W6';
		assert: ((self specFor: 'Osc 3 Freq Multiplier') format: 0.5) equals: '0.50';
		assert: (PhTX81ZControlSpec pitchBend format: 0.5) equals: '+1.00'
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testLabelsAndTitles [

	| spec |
	spec := self specFor: 'Osc 3 Decay Rate 1'.
	self assert: spec panelLabel equals: 'D1R'.
	self assert: spec lcdTitle equals: 'OP3 Decay1 Rate'.
	self assert: (self specFor: 'Pitch Offset') panelLabel equals: 'TRANSPOSE'.
	self assert: (self specFor: 'Osc 1 Rate Scaling') panelLabel equals: 'RATE SCL'
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testLcdTitlesFitTheLcd [

	PhTX81ZParameter all do: [ :each | self assert: (self specFor: each) lcdTitle size <= 16 ]
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testNormalisedRoundTrip [

	| spec |
	spec := self specFor: 'Osc 1 Level'.
	self assert: (spec toNormalised: 99) equals: 1.
	self assert: (spec fromNormalised: (spec toNormalised: 33)) equals: 33.
	self assert: (spec toNormalised: 200) equals: 1
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testWaveshapeIsAWave [

	self assert: (self specFor: 'Osc 1 Waveshape') isWave.
	self assert: (self specFor: 'Pitch Offset') isBipolar
]

{ #category : 'tests' }
PhTX81ZControlSpecTest >> testWaveshapes [

	self assert: ((PhTX81ZWaveshape level: 1 phase: 0.25) closeTo: 1).
	self assert: (PhTX81ZWaveshape level: 3 phase: 0.75) equals: 0.
	self assert: ((PhTX81ZWaveshape level: 2 phase: 0.125) closeTo: 1 + (Float pi / -4) sin).
	1 to: 8 do: [ :wave |
		0 to: 1 by: 1 / 64 do: [ :phase | self assert: ((PhTX81ZWaveshape level: wave phase: phase) between: -1.0001 and: 1.0001) ] ]
]
