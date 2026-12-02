"
Tests of the panel on a synth with a recording port: widgets and synth follow each other without echo; the LCD shows the voice, parameters with their bar graphs, the octave and the name editor; the voice list, the program keys, the wheels and both keyboards drive the synth; a real window opens.
"
Class {
	#name : 'PhTX81ZPanelTest',
	#superclass : 'TestCase',
	#instVars : [
		'port',
		'synth',
		'panel',
		'spaces'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'helpers' }
PhTX81ZPanelTest >> control: aLabel [

	^ panel controls at: aLabel
]

{ #category : 'running' }
PhTX81ZPanelTest >> setUp [

	super setUp.
	spaces := OrderedCollection new.
	port := PhTX81ZRecordingPort new.
	synth := PhTX81Z onPort: port voices: 4.
	panel := PhTX81ZPanel on: synth
]

{ #category : 'running' }
PhTX81ZPanelTest >> tearDown [

	spaces do: [ :each | each close ].
	panel detach.
	super tearDown
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testAControlPerVisibleParameter [
	"every parameter but the pitch wheel (a wheel) and the algorithm (the chart), as on the web panel"

	self assert: panel controls size equals: PhTX81ZParameter all size - 2.
	self deny: (panel controls includesKey: 'Pitch Bend').
	self deny: (panel controls includesKey: 'Algorithm')
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testAlgorithmChangeUpdatesChartAndCarrierTags [

	synth algorithm: 5.
	self assert: panel chart selected equals: 5.
	self assert: ((1 to: 4) collect: [ :each | (panel operatorStrip: each) isCarrier ]) asArray equals: #( true false true false )
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testBuildingSendsNothing [

	self assert: port sent isEmpty
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testChartSelectsTheAlgorithm [

	panel chart clickedAt: 300 @ 200.
	self assert: synth algorithm equals: 8
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testComputerKeysChangeOctave [

	panel computerKeyDown: 'X'.
	self assert: panel lcd lines asArray equals: #( 'Keyboard Octave ' 'C5              ' ).
	panel computerKeyDown: 'SEMICOLON'.
	self assert: (port lastValueOf: 'Voice 1 Key') equals: 72 + 16
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testComputerKeysPlayOncePerPress [

	panel computerKeyDown: 'A'.
	panel computerKeyDown: 'A'.
	self assert: (port labelsSent select: [ :each | each = 'Voice 1 Gate' ]) size equals: 1.
	self assert: (port lastValueOf: 'Voice 1 Key') equals: 60.
	self assert: (panel keyboard isHeld: 60).
	panel computerKeyUp: 'A'.
	self assert: (port lastValueOf: 'Voice 1 Gate') equals: 0.
	self deny: (panel keyboard isHeld: 60)
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testEnvelopeSketchesFollowTheRates [

	| before |
	before := (panel operatorStrip: 2) envelope points.
	synth operator: 2 at: 'Attack Rate' put: 0.
	self deny: (panel operatorStrip: 2) envelope points equals: before.
	self assert: (panel operatorStrip: 2) envelope points size equals: 2
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testFeedbackLoopsFollowTheFeedback [

	synth operator: 1 at: 'Feedback' put: 3.
	self assert: (panel chart feedback: 1) equals: 3
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testIdleDisplay [

	self assert: panel lcd lines asArray equals: #( 'C15  LatelyBass ' 'ALG 2    VOL-6dB' )
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testIdleTimeoutGoesBackToTheVoice [

	synth operator: 1 at: 'Level' put: 42.
	panel idleTimeout.
	self assert: panel lcd line1 equals: 'C15  LatelyBass '
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testMidiLightFlashesWithNotes [

	self deny: panel isMidiLit.
	panel keyboard pressAt: 5 @ 200.
	self assert: panel isMidiLit.
	self assert: (port lastValueOf: 'Voice 1 Key') equals: 36.
	panel keyboard releasePointer.
	self assert: (port lastValueOf: 'Voice 1 Gate') equals: 0
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testNameEditing [

	panel startNameEdit.
	self assert: panel isEditingName.
	self assert: panel lcd lines asArray equals: #( 'Voice Name      ' 'LatelyBass      ' ).
	self assert: panel lcd cursor equals: 1 @ 0.
	panel typeInName: 'Ho'.
	panel editNameWithKey: 'RETURN'.
	self deny: panel isEditingName.
	self assert: synth patch name equals: 'HotelyBass'.
	self assert: panel lcd line1 equals: 'C15  HotelyBass '.
	panel startNameEdit.
	panel typeInName: 'XX'.
	panel editNameWithKey: 'ESCAPE'.
	self assert: synth patch name equals: 'HotelyBass'
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testOpensInAWindow [

	| space deadline |
	space := panel open.
	spaces add: space.
	deadline := Time millisecondClockValue + 3000.
	[ space isOpened or: [ Time millisecondClockValue > deadline ] ] whileFalse: [ 20 milliSeconds wait ].
	self assert: space isOpened.
	self assert: panel space identicalTo: space.
	"the whole panel, scaled to fit the screen, keeping its proportions"
	self assert: space extent <= (panel screenExtent max: PhTX81ZPanel designExtent).
	self assert: space extent x >= 600.
	self assert: ((space extent x / space extent y) asFloat closeTo: (1430 / 768) asFloat precision: 0.01)
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testParameterDisplayOfAWaveform [

	synth operator: 3 at: 'Waveshape' put: 4.
	self assert: panel lcd line1 equals: 'OP3 Waveform    '.
	self assert: (panel lcd line2 first: 8) equals: 'W4      '.
	self assert: (panel lcd line2 last: 8) asArray equals: ((0 to: 7) collect: [ :each | Character value: each ])
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testParameterDisplayWithBarGraph [

	synth operator: 1 at: 'Level' put: 50.
	synth operator: 1 at: 'Level' put: 99.
	self assert: panel lcd line1 equals: 'OP1 Out Level   '.
	"9 cells of bar graph, all full, then the value"
	self assert: (panel lcd line2 first: 9) asArray equals: ((1 to: 9) collect: [ :each | Character value: 0 ]).
	self assert: (panel lcd line2 last: 7) equals: '     99'.
	self assert: ((panel lcd dotsAtRow: 1 column: 0) at: 2) equals: 2r11111
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testPitchWheelBendsTheSynth [

	panel pitchWheel dragBy: -30.
	self assert: (port lastValueOf: 'Pitch Bend') equals: 1.
	self assert: panel lcd line1 equals: 'Pitch Bend      '.
	panel pitchWheel released.
	self assert: synth pitchBend equals: 0
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testProgramButtonsStepThroughTheBank [

	panel nextButton press.
	self assert: synth programIndex equals: 80.
	self assert: panel lcd line1 equals: 'C16  ' , synth patch name , (String new: 11 - synth patch name size withAll: $ ).
	panel previousButton press.
	panel previousButton press.
	self assert: synth programIndex equals: 78
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testProgramChangeShowsEverythingWithoutEcho [

	synth program: 'A01'.
	self assert: port sent size equals: 50.
	self assert: synth patch equals: (synth bank labelled: 'A01').
	self assert: panel lcd line1 equals: 'A01  GrandPiano '.
	self assert: panel chart selected equals: 3.
	self assert: (self control: 'Osc 2 Freq Multiplier') value equals: 4
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testSynthChangeMovesTheControlWithoutEcho [

	synth operator: 1 at: 'Level' put: 42.
	self assert: (self control: 'Osc 1 Level') value equals: 42.
	self assert: port sent asArray equals: { 'Osc 1 Level' -> 42 }
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testTurningAControlSetsTheSynth [

	(self control: 'Osc 2 Level') changeValue: 50.
	self assert: (synth operator: 2 at: 'Level') equals: 50.
	self assert: (port lastValueOf: 'Osc 2 Level') equals: 50.
	(self control: 'Volume') changeValue: -20.
	self assert: synth volume equals: -20.
	self assert: panel lcd line1 equals: 'Master Volume   '
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testVoiceList [

	panel lcdClicked.
	self assert: panel isVoiceListOpen.
	self assert: panel voiceList shownBank equals: 3.
	panel voiceList clickedAt: (panel voiceList itemRectangle: 1) center.
	self deny: panel isVoiceListOpen.
	self assert: synth programIndex equals: 65.
	panel lcdClicked.
	panel lcdClicked.
	self deny: panel isVoiceListOpen
]
