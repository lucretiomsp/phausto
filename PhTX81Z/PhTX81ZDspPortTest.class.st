"
Tests of the generated program compiled by libfaust (through `PhTX81ZDspResource`): every label the package sends to has its address in the DSP.
"
Class {
	#name : 'PhTX81ZDspPortTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'accessing' }
PhTX81ZDspPortTest class >> resources [

	^ { PhTX81ZDspResource }
]

{ #category : 'accessing' }
PhTX81ZDspPortTest >> dsp [

	^ self port dsp
]

{ #category : 'accessing' }
PhTX81ZDspPortTest >> port [

	^ PhTX81ZDspResource current port
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testCompiles [

	self assert: self port isCompiled.
	self deny: self port isRunning.
	self assert: self dsp numberOfOutputs equals: 2
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testEveryParameterHasAnAddress [

	PhTX81ZParameter all do: [ :each |
		self assert: (self dsp getParamIndexWithName: (self port addressOf: each label)) >= 0 ]
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testEveryVoiceControlHasAnAddress [

	| allocator |
	allocator := PhTX81ZVoiceAllocator voices: PhTX81ZFaustSource defaultVoiceCount.
	allocator voices do: [ :voice |
		{ voice keyLabel. voice velocityLabel. voice gateLabel } do: [ :label |
			self assert: (self dsp getParamIndexWithName: (self port addressOf: label)) >= 0 ] ]
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testParameterCount [
	"the 52 parameters, and key, velocity and gate for each of the 8 voices"

	self assert: self dsp getParamCount equals: 52 + (3 * 8)
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testSendReachesTheDsp [

	| address |
	address := self port addressOf: 'Osc 3 Level'.
	[
	self port send: 42 to: 'Osc 3 Level'.
	self assert: (self dsp getValueAtAddress: address) equals: 42 ] ensure: [
		"the DSP is shared by the tests: put the default back"
		self port send: 'Osc 3 Level' asTX81ZParameter defaultValue to: 'Osc 3 Level' ]
]

{ #category : 'tests' }
PhTX81ZDspPortTest >> testSlidersStartOnTheirDefaults [

	PhTX81ZParameter all do: [ :each |
		self assert: ((self dsp getValueAtAddress: (self port addressOf: each label)) closeTo: each defaultValue precision: 1.0e-4) ]
]
