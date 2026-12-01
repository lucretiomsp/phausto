"
Tests of the generated Faust text, without libfaust (`PhTX81ZDspPortTest` compiles it).
"
Class {
	#name : 'PhTX81ZFaustSourceTest',
	#superclass : 'TestCase',
	#instVars : [
		'source'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZFaustSourceTest >> setUp [

	super setUp.
	source := PhTX81ZFaustSource new
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testContentsHasUnixLineEnds [

	self deny: (source contents includes: Character cr)
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testDefaultVoiceCount [

	self assert: source voiceCount equals: 8.
	self assert: (source contents includesSubstring: 'process = par(v, 8, voice(v)) :> effect;')
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testEveryParameterIsDeclared [

	| text |
	text := source contents.
	PhTX81ZParameter all do: [ :each | self assert: (text includesSubstring: each faustFunction , ' = ') | (text includesSubstring: each faustFunction , '(i) = ') ]
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testGlobalSliders [

	| text |
	text := source parameterSection.
	self
		assert: (text includesSubstring: 'algorithm = hslider("Algorithm", 2, 1, 8, 1);');
		assert: (text includesSubstring: 'volume = hslider("Volume", -6, -48, 0, 1);');
		assert: (text includesSubstring: 'bend = hslider("Pitch Bend [hide:1]", 0, -2, 2, 0.001);')
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testMatrixIsTheCmajorMatrix [
	"the sums of tx81z.dsp, term for term and in the same order (float additions do not commute bit for bit)"

	| text |
	text := source matrixSection.
	self
		assert: (text includesSubstring: 'm1 = sel(o2, o2, o4 + o2, o3 + o2, o2, o4, 0.0, 0.0);');
		assert: (text includesSubstring: 'm2 = sel(o3, o4 + o3, o3, 0.0, 0.0, o4, 0.0, 0.0);');
		assert: (text includesSubstring: 'm3 = sel(o4, 0.0, 0.0, o4, o4, o4, o4, 0.0);');
		assert: (text includesSubstring: 'out = sel(o1, o1, o1, o1, o3 + o1, o3 + o2 + o1, o3 + o2 + o1, o4 + o3 + o2 + o1);')
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testOperatorSliders [

	| text |
	text := source parameterSection.
	self
		assert: (text includesSubstring: 'waveshape(i) = hslider("Osc %n Waveshape", ba.take(i + 1, (1, 1, 5, 1)), 1, 8, 1) with { n = i + 1; };');
		assert: (text includesSubstring: 'multiplier(i) = hslider("Osc %n Freq Multiplier", ba.take(i + 1, (0.5, 0.5, 1.0, 1.0)), 0, 28, 0.0001) with { n = i + 1; };')
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testVoiceControlsMatchTheVoiceLabels [
	"PhTX81ZVoice names the controls the voice section declares"

	| text voice |
	text := source voiceSection.
	voice := PhTX81ZVoice index: 1.
	#( #keyLabel #velocityLabel #gateLabel ) do: [ :each |
		self assert: (text includesSubstring: '"' , ((voice perform: each) copyReplaceAll: ' 1 ' with: ' %n ') , ' [hide:1]"') ]
]

{ #category : 'tests' }
PhTX81ZFaustSourceTest >> testVoiceCountIsValidated [

	self
		should: [ source voiceCount: 0 ] raise: Error;
		should: [ source voiceCount: 33 ] raise: Error;
		should: [ source voiceCount: 2.5 ] raise: Error.
	self assert: ((PhTX81ZFaustSource voices: 4) contents includesSubstring: 'par(v, 4, voice(v))')
]
