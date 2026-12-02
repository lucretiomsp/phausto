"
Tests of the other widgets of the panel: algorithm chart, envelope sketch, keyboard, wheels, program keys, voice list and name editor.
"
Class {
	#name : 'PhTX81ZWidgetTest',
	#superclass : 'TestCase',
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'tests' }
PhTX81ZWidgetTest >> testChartCells [

	| chart selected |
	chart := PhTX81ZAlgorithmChart new.
	chart forceLayout.
	self assert: chart extent equals: 336 @ 224.
	self assert: (chart cellAt: 10 @ 10) equals: 1.
	self assert: (chart cellAt: 300 @ 200) equals: 8.
	self assert: (chart cellAt: 400 @ 10) isNil.
	chart onSelect: [ :number | selected := number ].
	chart clickedAt: 100 @ 150.
	self assert: selected equals: 6
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testChartLayoutPutsModulatorsAbove [
	"in every diagram, a modulator sits higher (smaller y) than what it modulates"

	| chart |
	chart := PhTX81ZAlgorithmChart new.
	PhTX81ZAlgorithm all do: [ :algorithm |
		algorithm modulations do: [ :each |
			self assert: (chart centreOf: each key in: algorithm number) y < (chart centreOf: each value in: algorithm number) y ] ]
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testEnvelopeShapes [

	| points |
	"attack rate 0 never gets anywhere: a flat line"
	points := PhTX81ZEnvelopeDisplay pointsForAttackRate: 0 decayRate1: 9 decayLevel: 0 decayRate2: 0 releaseRate: 8.
	self assert: points equals: { 2 @ 42. 94 @ 42 }.
	"a fast attack to the top, decay, hold, release to the floor"
	points := PhTX81ZEnvelopeDisplay pointsForAttackRate: 31 decayRate1: 9 decayLevel: 0 decayRate2: 0 releaseRate: 8.
	self assert: points size equals: 5.
	self assert: (points second y) equals: 5.
	self assert: points last y equals: 42.
	self assert: (points collect: [ :each | each x ]) asArray equals: ((points collect: [ :each | each x ]) asSortedCollection asArray).
	points do: [ :each | self assert: (each x between: 0 and: 96) ]
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testKeyboardHitsAndVelocities [

	| keyboard hit |
	keyboard := PhTX81ZKeyboard new.
	self assert: keyboard highestNote equals: 96.
	"the bottom of the first white key: C2, loud"
	hit := keyboard noteAt: 5 @ 231.
	self assert: hit key equals: 36.
	self assert: hit value equals: 127.
	"the top of the first black key: C#2, soft"
	hit := keyboard noteAt: 38.4 * 0.9 @ 1.
	self assert: hit key equals: 37.
	self assert: hit value equals: 31.
	self assert: (keyboard noteAt: 2000 @ 10) isNil
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testKeyboardPlaysAndGlides [

	| keyboard played |
	keyboard := PhTX81ZKeyboard new.
	played := OrderedCollection new.
	keyboard onNoteOn: [ :note :velocity | played add: #on -> note ].
	keyboard onNoteOff: [ :note | played add: #off -> note ].
	keyboard pressAt: 5 @ 200.
	keyboard pressAt: 10 @ 200.
	keyboard pressAt: 45 @ 200.
	self assert: (keyboard isHeld: 38).
	keyboard releasePointer.
	self assert: played asArray equals: { #on -> 36. #off -> 36. #on -> 38. #off -> 38 }.
	self deny: (keyboard isHeld: 38)
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testKeysHeldBySeveralSources [

	| keyboard |
	keyboard := PhTX81ZKeyboard new.
	keyboard setNote: 60 held: true source: #computer.
	keyboard setNote: 60 held: true source: #pointer.
	keyboard setNote: 60 held: false source: #computer.
	self assert: (keyboard isHeld: 60).
	keyboard setNote: 60 held: false source: #pointer.
	self deny: (keyboard isHeld: 60)
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testModulationWheelStays [

	| wheel |
	wheel := PhTX81ZWheel modulation.
	wheel dragBy: -30.
	wheel released.
	self assert: (wheel value closeTo: 0.25).
	wheel dragBy: 200.
	self assert: wheel value equals: 0
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testNameEditor [

	| editor |
	editor := PhTX81ZNameEditor on: 'LatelyBass'.
	self assert: editor text equals: 'LatelyBass'.
	editor type: $M.
	self assert: editor text equals: 'MatelyBass'.
	10 timesRepeat: [ editor right ].
	self assert: editor cursor equals: 10.
	editor backspace.
	editor backspace.
	self assert: editor name equals: 'MatelyBa'.
	editor left; left.
	"the cursor on the B: delete pulls the rest left"
	editor delete.
	self assert: editor text equals: 'Matelya   '.
	"typing past the end overwrites the last character"
	editor := PhTX81ZNameEditor on: 'ABCDEFGHIJ'.
	12 timesRepeat: [ editor type: $x ].
	self assert: editor name equals: 'xxxxxxxxxx'.
	self assert: editor original equals: 'ABCDEFGHIJ'
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testPitchWheelSpringsBackOffScreen [

	| wheel values |
	wheel := PhTX81ZWheel pitchBend.
	values := OrderedCollection new.
	wheel onChange: [ :value | values add: value ].
	wheel dragBy: -60.
	self assert: wheel value equals: 1.
	wheel released.
	self assert: wheel value equals: 0.
	self assert: values asArray equals: #( 1 0 )
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testProgramButtonFiresOnPress [

	| button presses |
	button := PhTX81ZProgramButton next.
	presses := 0.
	button onPress: [ presses := presses + 1 ].
	button press.
	self assert: button isPressed.
	self assert: presses equals: 1.
	button release.
	self deny: button isPressed
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testVoiceList [

	| list chosen |
	list := PhTX81ZVoiceList on: PhTX81ZBank factory.
	self assert: list bankCount equals: 4.
	list onSelect: [ :program | chosen := program ].
	list clickedAt: (list tabRectangle: 3) center.
	self assert: list shownBank equals: 3.
	"C15 is the 15th of bank C: the first column"
	list clickedAt: (list itemRectangle: 15) center.
	self assert: chosen equals: 79.
	"D20 in the second column"
	list showBank: 4.
	list clickedAt: (list itemRectangle: 20) center.
	self assert: chosen equals: 116
]

{ #category : 'tests' }
PhTX81ZWidgetTest >> testWordmarkIsDrawn [
	"the Cmajor wordmark, 34 pixels high, fills its box with cream and leaves the counters of its letters empty"

	| extent canvas form inked |
	extent := (PhTX81ZPanel wordmarkBounds extent * PhTX81ZPanel wordmarkScale) rounded.
	self assert: extent y equals: 34.
	canvas := AeCanvas extent: extent.
	canvas clear: Color black.
	PhTX81ZPanel new paintWordmarkAt: 0 @ 0 on: (PhTX81ZPainter on: canvas).
	form := canvas asForm.
	inked := (0 to: extent x - 1) inject: 0 into: [ :sum :x |
		sum + ((0 to: extent y - 1) count: [ :y | (form colorAt: x @ y) luminance > 0.5 ]) ].
	self assert: inked > (extent x * extent y / 10).
	self assert: inked < (extent x * extent y * 3 / 4)
]
