"
Tests of the panel on a synth with a recording port: widgets and synth follow each other without echo, the LCD and the chart follow the sound, the keyboard plays the synth and leaves CoypuIDE's global keyboard callbacks as they were.
"
Class {
	#name : 'PhTX81ZPanelTest',
	#superclass : 'TestCase',
	#instVars : [
		'port',
		'synth',
		'panel',
		'callbacks',
		'spaces'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZPanelTest >> setUp [

	super setUp.
	callbacks := ICPianoNoteElement callbackDown -> ICPianoNoteElement callbackUp.
	spaces := OrderedCollection new.
	port := PhTX81ZRecordingPort new.
	synth := PhTX81Z onPort: port voices: 4.
	panel := PhTX81ZPanel on: synth
]

{ #category : 'running' }
PhTX81ZPanelTest >> tearDown [

	spaces do: [ :each | each close ].
	panel detach.
	ICPianoNoteElement
		callbackDown: callbacks key;
		callbackUp: callbacks value.
	super tearDown
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testAKnobPerParameter [

	self assert: panel knobs size equals: PhTX81ZParameter all size
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testAlgorithmChangeRedrawsTheChart [

	synth algorithm: 6.
	self assert: panel chart algorithm number equals: 6.
	self assert: panel lcd line2 equals: 'Algorithm      6'
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testBuildingSendsNothing [

	self assert: port sent isEmpty
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testComputerKeysPlayOncePerPress [

	panel computerKeyDown: 'Q'.
	panel computerKeyDown: 'Q'.
	self assert: (port labelsSent select: [ :each | each = 'Voice 1 Gate' ]) size equals: 1.
	self assert: (port lastValueOf: 'Voice 1 Key') equals: 60.
	panel computerKeyUp: 'Q'.
	self assert: (port lastValueOf: 'Voice 1 Gate') equals: 0
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testDetachStopsFollowingTheSynth [

	panel detach.
	synth program: 'A01'.
	self assert: panel lcd line1 equals: 'C15 LatelyBass  '
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testFitsALaptopScreen [
	"1280 x 800, less the menu bar"

	panel forceLayout.
	self assert: panel extent <= (1280 @ 760)
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testKeyboardLeavesTheGlobalCallbacks [

	self assert: ICPianoNoteElement callbackDown identicalTo: callbacks key.
	self assert: ICPianoNoteElement callbackUp identicalTo: callbacks value
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testKnobsShowTheSound [

	PhTX81ZParameter all do: [ :each |
		self assert: (((panel knobs at: each label) currentValue) closeTo: (synth at: each) precision: each step) ]
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testLcdShowsTheProgram [

	self assert: panel lcd line1 equals: 'C15 LatelyBass  '.
	self assert: panel lcd line2 trimRight equals: 'ALG ' , synth algorithm printString
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testLcdValueFormats [

	| lcd |
	lcd := PhTX81ZLcd new.
	lcd showParameter: (PhTX81ZParameter operator: 2 named: 'Freq Multiplier') value: 0.7071067811865476.
	self assert: lcd line2 equals: 'Osc 2 Fre 0.7071'.
	lcd showParameter: PhTX81ZParameter volume value: -6.0.
	self assert: lcd line2 equals: 'Volume        -6'
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testOpensInAWindow [

	| space deadline |
	space := panel open.
	spaces add: space.
	"the host window opens on the UI process"
	deadline := Time millisecondClockValue + 3000.
	[ space isOpened or: [ Time millisecondClockValue > deadline ] ] whileFalse: [ 20 milliSeconds wait ].
	self assert: space isOpened.
	self assert: panel space identicalTo: space
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testProgramChangeShowsEverythingWithoutEcho [
	"the knobs round to their step, but nothing goes back to the synth: the patch stays the bank's, value for value"

	synth program: 'A01'.
	self assert: port sent size equals: 50.
	self assert: synth patch equals: (synth bank labelled: 'A01').
	self assert: panel lcd line1 equals: 'A01 GrandPiano  '.
	self assert: panel chart algorithm number equals: 3.
	self assert: (panel knobs at: 'Osc 2 Freq Multiplier') currentValue equals: 4
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testSynthChangeMovesTheKnobWithoutEcho [

	synth operator: 1 at: 'Level' put: 42.
	self assert: (panel knobs at: 'Osc 1 Level') currentValue equals: 42.
	self assert: panel lcd line2 equals: 'Osc 1 Level   42'.
	self assert: port sent asArray equals: { 'Osc 1 Level' -> 42 }
]

{ #category : 'tests' }
PhTX81ZPanelTest >> testTurningAKnobSetsTheSynth [

	(panel knobs at: 'Osc 2 Level') setValue: 50.
	self assert: (synth operator: 2 at: 'Level') equals: 50.
	self assert: (port lastValueOf: 'Osc 2 Level') equals: 50
]
