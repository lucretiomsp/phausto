"
Tests of knobs and faders as controls; I am their listener and record what they report.
"
Class {
	#name : 'PhTX81ZControlTest',
	#superclass : 'TestCase',
	#instVars : [
		'reports'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'listener' }
PhTX81ZControlTest >> control: aControl changedTo: aNumber [

	reports add: #changed -> aNumber
]

{ #category : 'listener' }
PhTX81ZControlTest >> control: aControl hovered: aBoolean [

	reports add: #hovered -> aBoolean
]

{ #category : 'listener' }
PhTX81ZControlTest >> controlEnded: aControl [

	reports add: #ended -> aControl value
]

{ #category : 'listener' }
PhTX81ZControlTest >> controlStarted: aControl [

	reports add: #started -> aControl value
]

{ #category : 'helpers' }
PhTX81ZControlTest >> fader: aLabel [

	^ PhTX81ZFader spec: (PhTX81ZControlSpec for: aLabel) listener: self height: 174
]

{ #category : 'helpers' }
PhTX81ZControlTest >> knob: aLabel [

	^ PhTX81ZKnob spec: (PhTX81ZControlSpec for: aLabel) listener: self
]

{ #category : 'running' }
PhTX81ZControlTest >> setUp [

	super setUp.
	reports := OrderedCollection new
]

{ #category : 'tests' }
PhTX81ZControlTest >> testChangeValueIsConstrainedAndReportedOnce [

	| knob |
	knob := self knob: 'Osc 1 Feedback'.
	knob setValue: 3.
	knob changeValue: 9.
	knob changeValue: 7.4.
	self assert: knob value equals: 7.
	self assert: reports asArray equals: { #changed -> 7 }
]

{ #category : 'tests' }
PhTX81ZControlTest >> testDoubleClickResets [

	| knob |
	knob := self knob: 'Algorithm'.
	knob setValue: 7.
	knob doubleClicked.
	self assert: knob value equals: 2.
	self assert: reports asArray equals: { #started -> 7. #changed -> 2. #ended -> 2 }
]

{ #category : 'tests' }
PhTX81ZControlTest >> testDraggingAKnob [
	"a full turn takes 200 pixels; up is more"

	| knob |
	knob := self knob: 'Osc 1 Level'.
	knob setValue: 0.
	knob pressedAt: 25 @ 25.
	knob dragBy: -100 fine: false.
	self assert: knob value equals: 50.
	knob dragBy: 100 fine: true.
	self assert: knob value equals: 42.
	knob endGesture.
	self deny: knob isInGesture.
	self assert: reports first equals: #started -> 0.
	self assert: reports last equals: #ended -> 42
]

{ #category : 'tests' }
PhTX81ZControlTest >> testFaderJumpsToAPressOnTheSlot [

	| fader |
	fader := self fader: 'Osc 1 Attack Rate'.
	fader setValue: 0.
	"the cap's centre goes to the mouse: the middle of the travel"
	fader pressedAt: 20 @ (11 + (fader travel / 2)).
	self assert: fader value equals: 16.
	reports removeAll.
	"a press on the cap does not move it"
	fader pressedAt: fader capRectangle center.
	self assert: fader value equals: 16
]

{ #category : 'tests' }
PhTX81ZControlTest >> testKnobTicks [

	self assert: (self knob: 'Algorithm') numberOfTicks equals: 8.
	self assert: (self knob: 'Osc 1 Rate Scaling') numberOfTicks equals: 4.
	self assert: (self knob: 'Osc 1 Level') numberOfTicks equals: 11.
	self assert: (self knob: 'Osc 1 Freq Multiplier') numberOfTicks equals: 11
]

{ #category : 'tests' }
PhTX81ZControlTest >> testKnobTurnsOver270Degrees [

	| knob |
	knob := self knob: 'Osc 1 Level'.
	knob setValue: 0.
	self assert: knob angle equals: -135.
	knob setValue: 99.
	self assert: knob angle equals: 135
]

{ #category : 'tests' }
PhTX81ZControlTest >> testScrollNudges [

	| knob ratio |
	knob := self knob: 'Osc 1 Level'.
	knob setValue: 10.
	knob nudge: 1 fine: false.
	self assert: knob value equals: 11.
	ratio := self knob: 'Osc 1 Freq Multiplier'.
	ratio setValue: 0.
	ratio nudge: 1 fine: false.
	self assert: (ratio value closeTo: 28 / 200)
]

{ #category : 'tests' }
PhTX81ZControlTest >> testSetValueReportsNothing [

	(self knob: 'Osc 2 Level') setValue: 12.
	self assert: reports isEmpty
]

{ #category : 'tests' }
PhTX81ZControlTest >> testSizes [

	| knob fader |
	knob := self knob: 'Algorithm'.
	fader := self fader: 'Osc 1 Level'.
	knob forceLayout.
	fader forceLayout.
	self assert: knob extent equals: 50 @ 64.
	self assert: fader extent equals: 40 @ 188
]
