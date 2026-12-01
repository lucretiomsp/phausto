"
I am the panel of a `PhTX81Z`, built from CoypuIDE widgets: master section (LCD, program buttons, algorithm, transpose, volume, pitch wheel, algorithm chart), one strip of knobs per operator, and a keyboard (mouse, or the computer keys of CoypuIDE's keyboard: Z S X D C... and Q 2 W 3 E...).

I am the Mediator between my widgets and the synth: a knob sets the synth; the synth announces the change (Observer) and I show it on the LCD and the other widgets. While I show a value I ignore my widgets' callbacks (`showing:`), since CoypuIDE knobs call back when set.

```
| tx |
tx := PhTX81Z onPort: PhTX81ZRecordingPort new.
PhTX81ZPanel openOn: tx.
```
"
Class {
	#name : 'PhTX81ZPanel',
	#superclass : 'BlElement',
	#instVars : [
		'synth',
		'knobs',
		'lcd',
		'chart',
		'isShowing',
		'heldKeys'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZPanel class >> knobDiameter [
	"80 pixel tiles"

	^ 30
]

{ #category : 'instance creation' }
PhTX81ZPanel class >> on: aSynth [

	^ self basicNew initializeOn: aSynth
]

{ #category : 'instance creation' }
PhTX81ZPanel class >> openOn: aSynth [
	"open a window on aSynth and answer its space"

	^ (self on: aSynth) open
]

{ #category : 'building' }
PhTX81ZPanel >> button: aLabel do: aBlock [
	"a momentary CoypuIDE button: aBlock runs on press"

	| button |
	button := ICSimpleButton label: aLabel.
	button isToggleable: false.
	button fitsContent: false.
	button widgetSize: 80 @ 36.
	button callback: [ :value | value = 1 ifTrue: [ aBlock value ] ].
	^ button
]

{ #category : 'accessing' }
PhTX81ZPanel >> chart [

	^ chart
]

{ #category : 'building' }
PhTX81ZPanel >> column: aCollectionOfElements [

	^ BlElement new
		  layout: (BlLinearLayout vertical cellSpacing: 8);
		  constraintsDo: [ :c |
			  c horizontal fitContent.
			  c vertical fitContent ];
		  addChildren: aCollectionOfElements;
		  yourself
]

{ #category : 'keyboard' }
PhTX81ZPanel >> computerKeyDown: aKeyName [
	"a key of the computer keyboard plays its note once, however long the key repeats"

	| note |
	note := ICPianoKeyboardElement computerKeysToMIDINN at: aKeyName ifAbsent: [ ^ self ].
	(heldKeys includes: aKeyName) ifTrue: [ ^ self ].
	heldKeys add: aKeyName.
	synth noteOn: note velocity: self keyboardVelocity
]

{ #category : 'keyboard' }
PhTX81ZPanel >> computerKeyUp: aKeyName [

	| note |
	note := ICPianoKeyboardElement computerKeysToMIDINN at: aKeyName ifAbsent: [ ^ self ].
	heldKeys remove: aKeyName ifAbsent: [ ^ self ].
	synth noteOff: note
]

{ #category : 'initialization' }
PhTX81ZPanel >> detach [
	"stop following the synth"

	synth unsubscribe: self
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeKeyEvents [

	self addEventHandlerOn: BlKeyDownEvent do: [ :anEvent | self computerKeyDown: anEvent key name ].
	self addEventHandlerOn: BlKeyUpEvent do: [ :anEvent | self computerKeyUp: anEvent key name ].
	self addEventHandlerOn: BlMouseDownEvent do: [ :anEvent | self requestFocus ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeOn: aSynth [

	self initialize.
	synth := aSynth.
	knobs := Dictionary new.
	heldKeys := Set new.
	isShowing := false.
	self
		background: Color black;
		padding: (BlInsets all: 16);
		layout: (BlLinearLayout vertical cellSpacing: 12);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ].
	self addChild: self masterSection.
	1 to: PhTX81ZParameter operatorCount do: [ :each | self addChild: (self operatorStrip: each) ].
	self addChild: self keyboard.
	self initializeKeyEvents.
	self showPatch: synth patch.
	synth when: PhTX81ZParameterChanged send: #parameterChanged: to: self.
	synth when: PhTX81ZPatchLoaded send: #patchLoaded: to: self
]

{ #category : 'building' }
PhTX81ZPanel >> keyboard [
	"CoypuIDE's piano keyboard on my synth. Its keys read the class-side callbacks of ICPianoNoteElement when they are created, so I set those just for that and put the previous ones back"

	| down up keyboard |
	down := ICPianoNoteElement callbackDown.
	up := ICPianoNoteElement callbackUp.
	[
	ICPianoNoteElement
		callbackDown: [ :note | synth noteOn: note velocity: self keyboardVelocity ];
		callbackUp: [ :note | synth noteOff: note ].
		keyboard := ICPianoKeyboardElement new ] ensure: [
		ICPianoNoteElement
			callbackDown: down;
			callbackUp: up ].
	"cut the black band the keyboard leaves below its keys (measured now, while in no space)"
	keyboard forceLayout.
	^ BlElement new
		  extent: keyboard extent x @ keyboard keyHeight;
		  clipChildren: true;
		  addChild: keyboard;
		  yourself
]

{ #category : 'keyboard' }
PhTX81ZPanel >> keyboardVelocity [

	^ 100
]

{ #category : 'building' }
PhTX81ZPanel >> knobFor: aParameter [
	"a CoypuIDE knob on aParameter; its callback goes in last, so placing it sends nothing"

	| knob |
	knob := ICSimpleKnob label: aParameter shortLabel minValue: aParameter minValue maxValue: aParameter maxValue.
	knob diameter: self class knobDiameter.
	knob stepValue: aParameter step.
	knob setValue: (synth at: aParameter).
	knob callBack: [ :value | self knobOf: aParameter changedTo: value ].
	knobs at: aParameter label put: knob.
	^ knob
]

{ #category : 'events' }
PhTX81ZPanel >> knobOf: aParameter changedTo: aNumber [

	isShowing ifTrue: [ ^ self ].
	synth at: aParameter put: aNumber
]

{ #category : 'accessing' }
PhTX81ZPanel >> knobs [
	"label -> knob"

	^ knobs
]

{ #category : 'accessing' }
PhTX81ZPanel >> lcd [

	^ lcd
]

{ #category : 'building' }
PhTX81ZPanel >> masterSection [

	lcd := PhTX81ZLcd new.
	chart := PhTX81ZAlgorithmChart new.
	chart onClick: [ synth algorithm: synth algorithm \\ PhTX81ZAlgorithm count + 1 ].
	^ self row: {
			  (self column: {
					   (self title: 'TX81Z').
					   lcd.
					   (self row: {
							    (self button: 'PREV' do: [ synth previousProgram ]).
							    (self button: 'NEXT' do: [ synth nextProgram ]).
							    (self button: 'PANIC' do: [ synth allNotesOff ]) }) }).
			  (self knobFor: PhTX81ZParameter algorithm).
			  (self knobFor: PhTX81ZParameter pitchOffset).
			  (self knobFor: PhTX81ZParameter volume).
			  (self knobFor: PhTX81ZParameter pitchBend).
			  chart }
]

{ #category : 'building' }
PhTX81ZPanel >> open [
	"a window on me, measured before I join it (forceLayout fails on an element inside a space); closing it detaches me from the synth"

	| space |
	self forceLayout.
	space := BlSpace new.
	space title: 'TX81Z'.
	space extent: self extent.
	space root
		background: Color black;
		layout: BlLinearLayout horizontal alignTopLeft;
		addChild: self.
	space addEventHandlerOn: BlSpaceClosedEvent do: [ :anEvent | self detach ].
	space show.
	self requestFocus.
	^ space
]

{ #category : 'building' }
PhTX81ZPanel >> operatorStrip: anOperator [

	^ self row: { (self title: 'OP' , anOperator printString) } , ((PhTX81ZParameter operatorParameters: anOperator) collect: [ :each | self knobFor: each ])
]

{ #category : 'events' }
PhTX81ZPanel >> parameterChanged: anAnnouncement [

	self showing: [
		knobs at: anAnnouncement parameter label ifPresent: [ :knob | knob setValue: anAnnouncement value ].
		anAnnouncement parameter = PhTX81ZParameter algorithm ifTrue: [ chart algorithm: (PhTX81ZAlgorithm number: anAnnouncement value) ].
		lcd showParameter: anAnnouncement parameter value: anAnnouncement value ]
]

{ #category : 'events' }
PhTX81ZPanel >> patchLoaded: anAnnouncement [

	self showPatch: anAnnouncement patch
]

{ #category : 'building' }
PhTX81ZPanel >> row: aCollectionOfElements [

	^ BlElement new
		  layout: (BlLinearLayout horizontal cellSpacing: 8);
		  constraintsDo: [ :c |
			  c horizontal fitContent.
			  c vertical fitContent ];
		  addChildren: aCollectionOfElements;
		  yourself
]

{ #category : 'events' }
PhTX81ZPanel >> showPatch: aPatch [

	self showing: [
		aPatch valuesDo: [ :parameter :value | (knobs at: parameter label) setValue: value ].
		chart algorithm: (PhTX81ZAlgorithm number: (aPatch at: PhTX81ZParameter algorithm)).
		lcd showPatch: aPatch ]
]

{ #category : 'private' }
PhTX81ZPanel >> showing: aBlock [
	"show the synth's state without sending it back"

	| wasShowing |
	wasShowing := isShowing.
	isShowing := true.
	aBlock ensure: [ isShowing := wasShowing ]
]

{ #category : 'accessing' }
PhTX81ZPanel >> synth [

	^ synth
]

{ #category : 'building' }
PhTX81ZPanel >> title: aString [

	^ BlTextElement new
		  text: (aString asRopedText
				   bold;
				   fontSize: 18;
				   foreground: Color white);
		  yourself
]
