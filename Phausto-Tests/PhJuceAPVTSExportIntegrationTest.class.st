Class {
	#name : 'PhJuceAPVTSExportIntegrationTest',
	#superclass : 'TestCase',
	#instVars : [
		'dsp'
	],
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'running' }
PhJuceAPVTSExportIntegrationTest >> setUp [
super setUp.
	dsp := (SquareOsc new => Korg35LPF new => ZitaRevStereo new) stereo asDsp.
	dsp init
]

{ #category : 'running' }
PhJuceAPVTSExportIntegrationTest >> tearDown [

	dsp ifNotNil: [ dsp destroy ].
	dsp := nil.
	#( 'ApvtsSmoke' 'ApvtsMono' ) do: [ :each | (FileLocator documents / 'phausto2juce' / each) ensureDeleteAll ].
	super tearDown
]

{ #category : 'running' }
PhJuceAPVTSExportIntegrationTest >> testExportWritesEverySourceFile [ 

	| folder |
	dsp export2JuceWithName: 'ApvtsSmoke' type: PhEffectPluginType new.
	folder := FileLocator documents / 'phausto2juce' / 'ApvtsSmoke' / 'Source'.
	#( 'PhaustoParams.h' 'PluginProcessor.h' 'PluginProcessor.cpp'
	   'PluginEditor.h' 'PluginEditor.cpp' 'FaustEffect.h' )
		do: [ :each |
			self
				assert: (folder / each) exists
				description: each , ' was not written' ]
]

{ #category : 'running' }
PhJuceAPVTSExportIntegrationTest >> testMonoSynthExportWritesMatchingFaustHeader [ 
	"Catches the hardcoded type: 'Effect' in createFaustEffectHeaderFileNamed:."

	| folder |
	dsp export2JuceWithName: 'ApvtsMono' type: PhMonoSynthPluginType new.
	folder := FileLocator documents / 'phausto2juce' / 'ApvtsMono' / 'Source'.
	self assert: (folder / 'FaustMonoSynth.h') exists
]

{ #category : 'running' }
PhJuceAPVTSExportIntegrationTest >> testWrittenHeaderMatchesEmitter [ 
	"What lands on disk must be what the emitter produced."

	| folder written |
	dsp export2JuceWithName: 'ApvtsSmoke' type: PhEffectPluginType new.
	folder := FileLocator documents / 'phausto2juce' / 'ApvtsSmoke' / 'Source'.
	written := (folder / 'PhaustoParams.h') contents.
	self assert: written equals: dsp asPhaustoParamsHeader withUnixLineEndings
]
