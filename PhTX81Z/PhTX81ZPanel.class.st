"
I am the panel of a `PhTX81Z`, the web panel of faust-tx81z (the Cmajor TX81Z view, index.js) rebuilt in Bloc on its 1430 x 768 design canvas: the name plate, the MASTER section (volume, transpose, MIDI light, PROGRAM keys, pitch and modulation wheels), the VOICE section (the LCD, which a click turns into the voice list and a double-click into the name editor) with the ALGORITHM chart, the four operator strips, and the keyboard.

I am the Mediator between my widgets and the synth:
- a control reports to me (`control:changedTo:` ...) and I set the synth;
- the synth announces the change (Observer) and I show it: the control, what depends on it (chart, carrier tags, envelope sketches) and the LCD, which goes back to the voice after 1.8 s.
While I show the synth's values I ignore my controls' reports (`showing:`).

The computer keyboard plays as on the web: A W S E D F T G Y H U J K O L P ; ' from C4, Z and X change octave.

```
| tx |
tx := PhTX81Z onPort: PhTX81ZRecordingPort new.
PhTX81ZPanel openOn: tx.
```
"
Class {
	#name : 'PhTX81ZPanel',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'synth',
		'controls',
		'strips',
		'lcd',
		'chart',
		'voiceList',
		'keyboard',
		'pitchWheel',
		'modulationWheel',
		'previousButton',
		'nextButton',
		'isShowing',
		'isShowingParameter',
		'hovered',
		'activeGestures',
		'idleTask',
		'voiceListTask',
		'midiLit',
		'midiTask',
		'keyboardOctave',
		'heldComputerKeys',
		'nameEditor'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'layout' }
PhTX81ZPanel class >> computerKeyNames [
	"the keys of the computer keyboard that play, from C, as on the web panel: a w s e d f t g y h u j k o l p ; '"

	^ #( 'A' 'W' 'S' 'E' 'D' 'F' 'T' 'G' 'Y' 'H' 'U' 'J' 'K' 'O' 'L' 'P' 'SEMICOLON' 'APOSTROPHE' )
]

{ #category : 'layout' }
PhTX81ZPanel class >> designExtent [

	^ 1430 @ 768
]

{ #category : 'layout' }
PhTX81ZPanel class >> idleDelay [
	"how long a parameter stays on the LCD"

	^ 1800 milliSeconds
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

{ #category : 'layout' }
PhTX81ZPanel class >> wordmarkPolygons [
	"PHAUSTO, in the block letters of the FAUST wordmark of faust-tx81z (web/gui/faust-wordmark.js): 18 unit strokes, 60 unit letters 20 apart, on a 100 unit high grid. Holes (P, A, O) turn the other way round, so the fill leaves them empty"

	^ #( #( 0 0 60 0 60 59 18 59 18 100 0 100 ) #( 18 18 18 41 42 41 42 18 )
	     #( 80 0 98 0 98 41 122 41 122 0 140 0 140 100 122 100 122 59 98 59 98 100 80 100 )
	     #( 160 100 160 0 220 0 220 100 202 100 202 62 178 62 178 100 ) #( 178 18 178 44 202 44 202 18 )
	     #( 240 0 258 0 258 82 282 82 282 0 300 0 300 100 240 100 )
	     #( 320 0 380 0 380 18 338 18 338 41 380 41 380 100 320 100 320 82 362 82 362 59 320 59 )
	     #( 400 0 460 0 460 18 439 18 439 100 421 100 421 18 400 18 )
	     #( 480 0 540 0 540 100 480 100 ) #( 498 18 498 82 522 82 522 18 ) )
]

{ #category : 'layout' }
PhTX81ZPanel class >> wordmarkWidth [
	"in grid units: the wordmark is drawn 34 pixels high, as the CSS .maker"

	^ 540
]

{ #category : 'building' }
PhTX81ZPanel >> add: anElement at: aPoint [

	anElement position: aPoint.
	self addChild: anElement.
	^ anElement
]

{ #category : 'building' }
PhTX81ZPanel >> addControl: aControl at: aPoint [

	controls at: aControl parameter label put: aControl.
	^ self add: aControl at: aPoint
]

{ #category : 'lcd' }
PhTX81ZPanel >> barGraphFor: aSpec value: aNumber cells: aCount [
	"characters drawing a bar graph, 5 columns of dots per cell, each new pattern a custom glyph"

	| columns proportion lit patterns |
	columns := aCount * 5.
	proportion := aSpec toNormalised: aNumber.
	lit := Array new: columns withAll: false.
	aSpec isBipolar
		ifTrue: [
			| centre end |
			centre := columns // 2.
			end := (proportion * (columns - 1)) rounded.
			(centre min: end) to: (centre max: end) do: [ :i | lit at: i + 1 put: true ] ]
		ifFalse: [ 1 to: (proportion * columns) rounded do: [ :i | lit at: i put: true ] ].
	patterns := OrderedDictionary new.
	^ String streamContents: [ :stream |
		  0 to: aCount - 1 do: [ :cell |
			  | bits |
			  bits := 0.
			  1 to: 5 do: [ :i | bits := (bits bitShift: 1) bitOr: ((lit at: cell * 5 + i) ifTrue: [ 1 ] ifFalse: [ 0 ]) ].
			  bits = 0
				  ifTrue: [ stream nextPut: $_ ]
				  ifFalse: [
					  | index |
					  index := patterns at: bits ifAbsentPut: [
						           | new |
						           new := patterns size.
						           lcd setCustomGlyph: new rows: { 0. bits. bits. bits. bits. bits. 2r11111. 0 }.
						           new ].
					  stream nextPut: (Character value: index) ] ] ]
]

{ #category : 'accessing' }
PhTX81ZPanel >> chart [

	^ chart
]

{ #category : 'voice list' }
PhTX81ZPanel >> closeVoiceList [

	voiceListTask ifNotNil: [ voiceListTask stop. voiceListTask := nil ].
	voiceList hasParent ifTrue: [ voiceList removeFromParent ]
]

{ #category : 'computer keyboard' }
PhTX81ZPanel >> computerKeyDown: aKeyName [
	"Z and X change octave; the playing keys play once, however long they repeat"

	| index note |
	(aKeyName = 'Z' or: [ aKeyName = 'X' ]) ifTrue: [
		keyboardOctave := (keyboardOctave + (aKeyName = 'Z' ifTrue: [ -1 ] ifFalse: [ 1 ]) max: -3) min: 3.
		lcd setText: 'Keyboard Octave' line2: 'C' , (4 + keyboardOctave) printString.
		^ self scheduleIdleDisplay ].
	index := self class computerKeyNames indexOf: aKeyName.
	(index = 0 or: [ heldComputerKeys includesKey: aKeyName ]) ifTrue: [ ^ self ].
	note := 60 + (12 * keyboardOctave) + index - 1.
	heldComputerKeys at: aKeyName put: note.
	keyboard pressNote: note velocity: 100 source: #computer
]

{ #category : 'computer keyboard' }
PhTX81ZPanel >> computerKeyUp: aKeyName [

	heldComputerKeys
		at: aKeyName
		ifPresent: [ :note |
			heldComputerKeys removeKey: aKeyName.
			keyboard releaseNote: note source: #computer ]
]

{ #category : 'controls' }
PhTX81ZPanel >> control: aControl changedTo: aNumber [

	isShowing ifTrue: [ ^ self ].
	synth at: aControl parameter put: aNumber
]

{ #category : 'controls' }
PhTX81ZPanel >> control: aControl hovered: aBoolean [

	hovered := aBoolean ifTrue: [ aControl ] ifFalse: [ nil ].
	aBoolean
		ifTrue: [ self showParameter: aControl spec value: aControl value revert: true ]
		ifFalse: [ self scheduleIdleDisplay ]
]

{ #category : 'controls' }
PhTX81ZPanel >> controlEnded: aControl [

	activeGestures := activeGestures - 1 max: 0.
	self scheduleIdleDisplay
]

{ #category : 'controls' }
PhTX81ZPanel >> controlStarted: aControl [

	activeGestures := activeGestures + 1.
	self showParameter: aControl spec value: aControl value revert: false
]

{ #category : 'accessing' }
PhTX81ZPanel >> controls [
	"parameter label -> control"

	^ controls
]

{ #category : 'lcd' }
PhTX81ZPanel >> defineWaveGlyphs: aWaveshape [
	"one cycle of the waveform over the 8 custom glyphs, 40 x 7 dots, each column joined to the last"

	| width height rows previous |
	width := 40.
	height := 7.
	rows := (1 to: height) collect: [ :each | Array new: width withAll: false ].
	previous := nil.
	0 to: width - 1 do: [ :x |
		| row from |
		row := (1 - (PhTX81ZWaveshape level: aWaveshape phase: x / width)) / 2 * (height - 1).
		row := row rounded.
		from := previous ifNil: [ row ].
		(from min: row) to: (from max: row) do: [ :y | (rows at: y + 1) at: x + 1 put: true ].
		previous := row ].
	0 to: 7 do: [ :cell |
		lcd setCustomGlyph: cell rows: (rows collect: [ :row |
				 | bits |
				 bits := 0.
				 1 to: 5 do: [ :i | bits := (bits bitShift: 1) bitOr: ((row at: cell * 5 + i) ifTrue: [ 1 ] ifFalse: [ 0 ]) ].
				 bits ]) , #( 0 ) ]
]

{ #category : 'lifecycle' }
PhTX81ZPanel >> detach [
	"stop following the synth"

	synth unsubscribe: self.
	idleTask ifNotNil: [ idleTask stop ].
	midiTask ifNotNil: [ midiTask stop ]
]

{ #category : 'name editing' }
PhTX81ZPanel >> editNameWithKey: aKeyName [
	"the keys that move or end the edit; characters come as text input"

	nameEditor ifNil: [ ^ self ].
	(#( 'RETURN' 'ENTER' 'KP_ENTER' ) includes: aKeyName) ifTrue: [ ^ self finishNameEdit: true ].
	aKeyName = 'ESCAPE' ifTrue: [ ^ self finishNameEdit: false ].
	(#( 'LEFT' 'LEFT_ARROW' ) includes: aKeyName) ifTrue: [ nameEditor left ].
	(#( 'RIGHT' 'RIGHT_ARROW' ) includes: aKeyName) ifTrue: [ nameEditor right ].
	aKeyName = 'BACKSPACE' ifTrue: [ nameEditor backspace ].
	aKeyName = 'DELETE' ifTrue: [ nameEditor delete ].
	self showNameEditor
]

{ #category : 'name editing' }
PhTX81ZPanel >> finishNameEdit: keepChanges [

	| name |
	nameEditor ifNil: [ ^ self ].
	name := keepChanges
		        ifTrue: [ nameEditor name ]
		        ifFalse: [ nameEditor original ].
	nameEditor := nil.
	lcd cursor: nil.
	synth patchName: name.
	self showIdleDisplay
]

{ #category : 'midi light' }
PhTX81ZPanel >> flashMidiLight [

	midiLit := true.
	self invalidate.
	self isAttachedToSceneGraph ifFalse: [ ^ self ].
	midiTask ifNotNil: [ midiTask stop ].
	midiTask := BlDelayedTaskAction new
		            delay: 120 milliSeconds;
		            action: [
			            midiLit := false.
			            self invalidate ];
		            yourself.
	self enqueueTask: midiTask
]

{ #category : 'lcd' }
PhTX81ZPanel >> idleTimeout [
	"the LCD goes back to the voice, or to the control under the mouse"

	activeGestures > 0 ifTrue: [ ^ self ].
	hovered
		ifNil: [ self showIdleDisplay ]
		ifNotNil: [ self showParameter: hovered spec value: hovered value revert: false ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeCentre [

	lcd := self add: PhTX81ZLcd new at: self lcdOrigin.
	lcd addEventHandlerOn: BlClickEvent do: [ :event | self lcdClicked ].
	lcd addEventHandlerOn: BlDoubleClickEvent do: [ :event | self lcdDoubleClicked ].
	chart := self add: PhTX81ZAlgorithmChart new at: 146 @ 265.
	chart onSelect: [ :number | synth algorithm: number ].
	voiceList := PhTX81ZVoiceList on: synth bank.
	voiceList position: 142 @ (self lcdWindow bottom + 4).
	voiceList elevation: (BlRelativeElevation elevation: 10).
	voiceList onSelect: [ :program |
		self closeVoiceList.
		synth program: program ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeEvents [

	self addEventHandlerOn: BlMouseDownEvent do: [ :event | self requestFocus ].
	self addEventFilterOn: BlMouseDownEvent do: [ :event | self mouseDownOn: event target ].
	self addEventHandlerOn: BlKeyDownEvent do: [ :event |
		nameEditor
			ifNil: [ event key name asUppercase = 'ESCAPE' ifTrue: [ self closeVoiceList ] ifFalse: [ self computerKeyDown: event key name asUppercase ] ]
			ifNotNil: [ self editNameWithKey: event key name asUppercase ] ].
	self addEventHandlerOn: BlKeyUpEvent do: [ :event | self computerKeyUp: event key name asUppercase ].
	self addEventHandlerOn: BlTextInputEvent do: [ :event | nameEditor ifNotNil: [ self typeInName: event text ] ].
	self addEventHandlerOn: BlBlurEvent do: [ :event | self releaseComputerKeys ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeKeyboard [

	keyboard := self add: PhTX81ZKeyboard new at: 24 @ 512.
	keyboard onNoteOn: [ :note :velocity |
		synth noteOn: note velocity: velocity.
		self flashMidiLight ].
	keyboard onNoteOff: [ :note |
		synth noteOff: note.
		self flashMidiLight ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeMaster [

	self addControl: (PhTX81ZFader spec: (PhTX81ZControlSpec for: PhTX81ZParameter volume) listener: self height: 99) at: 21 @ 113.
	self addControl: (PhTX81ZKnob spec: (PhTX81ZControlSpec for: PhTX81ZParameter pitchOffset) listener: self) at: 74 @ 121.
	previousButton := self add: PhTX81ZProgramButton previous at: 32.5 @ 265.
	previousButton onPress: [ synth previousProgram ].
	nextButton := self add: PhTX81ZProgramButton next at: 75.5 @ 265.
	nextButton onPress: [ synth nextProgram ].
	pitchWheel := self add: PhTX81ZWheel pitchBend at: 33 @ 322.
	pitchWheel onChange: [ :value |
		synth pitchBend: value * 2.
		self showParameter: PhTX81ZControlSpec pitchBend value: value revert: true ].
	modulationWheel := self add: PhTX81ZWheel modulation at: 77 @ 322.
	modulationWheel onChange: [ :value | self showParameter: PhTX81ZControlSpec modulation value: (value * 127) rounded revert: true ]
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeOn: aSynth [

	self initialize.
	synth := aSynth.
	controls := Dictionary new.
	isShowing := false.
	isShowingParameter := false.
	activeGestures := 0.
	midiLit := false.
	keyboardOctave := 0.
	heldComputerKeys := Dictionary new.
	self extent: self class designExtent.
	self initializeMaster.
	self initializeCentre.
	self initializeOperators.
	self initializeKeyboard.
	self initializeEvents.
	self showSound.
	synth when: PhTX81ZParameterChanged send: #parameterChanged: to: self.
	synth when: PhTX81ZPatchLoaded send: #patchLoaded: to: self.
	synth when: PhTX81ZPatchRenamed send: #patchRenamed: to: self
]

{ #category : 'initialization' }
PhTX81ZPanel >> initializeOperators [

	strips := (1 to: PhTX81ZParameter operatorCount) collect: [ :operator |
		          | strip |
		          strip := PhTX81ZOperatorStrip operator: operator listener: self.
		          controls addAll: strip controls.
		          self add: strip at: 504 + (operator - 1 * 228) @ 84 ].
	strips := strips asArray
]

{ #category : 'testing' }
PhTX81ZPanel >> isEditingName [

	^ nameEditor notNil
]

{ #category : 'testing' }
PhTX81ZPanel >> isMidiLit [

	^ midiLit
]

{ #category : 'testing' }
PhTX81ZPanel >> isVoiceListOpen [

	^ voiceList hasParent
]

{ #category : 'accessing' }
PhTX81ZPanel >> keyboard [

	^ keyboard
]

{ #category : 'accessing' }
PhTX81ZPanel >> keyboardOctave [

	^ keyboardOctave
]

{ #category : 'accessing' }
PhTX81ZPanel >> lcd [

	^ lcd
]

{ #category : 'voice list' }
PhTX81ZPanel >> lcdClicked [
	"the voice list opens after a moment, in case this is the first half of a double-click"

	nameEditor ifNotNil: [ ^ self ].
	self isVoiceListOpen ifTrue: [ ^ self closeVoiceList ].
	self isAttachedToSceneGraph ifFalse: [ ^ self openVoiceList ].
	voiceListTask ifNotNil: [ voiceListTask stop ].
	voiceListTask := BlDelayedTaskAction new
		                 delay: 250 milliSeconds;
		                 action: [ self openVoiceList ];
		                 yourself.
	self enqueueTask: voiceListTask
]

{ #category : 'name editing' }
PhTX81ZPanel >> lcdDoubleClicked [

	voiceListTask ifNotNil: [ voiceListTask stop. voiceListTask := nil ].
	self closeVoiceList.
	self startNameEdit
]

{ #category : 'layout' }
PhTX81ZPanel >> lcdOrigin [

	^ self lcdWindow origin + 9
]

{ #category : 'layout' }
PhTX81ZPanel >> lcdWindow [
	"the black bezel round the LCD, centred in the 344 pixel VOICE section"

	| extent |
	extent := PhTX81ZLcd extent + 18.
	^ 142 + (344 - extent x / 2) @ 113 extent: extent
]

{ #category : 'accessing' }
PhTX81ZPanel >> modulationWheel [

	^ modulationWheel
]

{ #category : 'events' }
PhTX81ZPanel >> mouseDownOn: aTarget [
	"a click elsewhere closes the voice list and keeps an edited name"

	| inside |
	inside := [ :element | aTarget notNil and: [ aTarget == element or: [ aTarget hasParent: element ] ] ].
	(self isVoiceListOpen and: [ ((inside value: voiceList) or: [ inside value: lcd ]) not ]) ifTrue: [ self closeVoiceList ].
	(nameEditor notNil and: [ (inside value: lcd) not ]) ifTrue: [ self finishNameEdit: true ]
]

{ #category : 'accessing' }
PhTX81ZPanel >> nameEditor [

	^ nameEditor
]

{ #category : 'accessing' }
PhTX81ZPanel >> nextButton [

	^ nextButton
]

{ #category : 'lifecycle' }
PhTX81ZPanel >> open [
	"a window fitted to the screen: the panel keeps its proportions, scaled as a whole, as the web view does; closing the window detaches me from the synth"

	| space scale extent host |
	scale := self scaleToFit: self screenExtent - (40 @ 80).
	"computed, not read back: an element's extent is 0 until it is laid out"
	extent := (self class designExtent * scale) rounded.
	host := BlElement new
		        background: PhTX81ZTheme background;
		        layout: BlBasicLayout new;
		        extent: extent;
		        yourself.
	self transformDo: [ :t |
		t topLeftOrigin.
		t scaleBy: scale ].
	host addChild: self.
	space := BlSpace new.
	space title: 'TX81Z'.
	space extent: extent.
	space root
		background: PhTX81ZTheme background;
		layout: BlBasicLayout new;
		addChild: host.
	space addEventHandlerOn: BlSpaceClosedEvent do: [ :event | self detach ].
	space show.
	self requestFocus.
	^ space
]

{ #category : 'voice list' }
PhTX81ZPanel >> openVoiceList [

	voiceListTask := nil.
	(nameEditor notNil or: [ self isVoiceListOpen ]) ifTrue: [ ^ self ].
	voiceList currentProgram: synth programIndex.
	synth programIndex ifNotNil: [ :program | voiceList showBank: program - 1 // PhTX81ZVoiceList voicesPerBank + 1 ].
	self addChild: voiceList
]

{ #category : 'accessing' }
PhTX81ZPanel >> operatorStrip: anOperator [

	^ strips at: anOperator
]

{ #category : 'painting' }
PhTX81ZPanel >> paintBody: aPainter [

	| bounds |
	bounds := 0 @ 0 extent: self class designExtent.
	aPainter
		fillRoundedRect: bounds
		radius: 10
		linear: {
				(0 -> (PhTX81ZTheme hex: '383330')).
				(0.06 -> PhTX81ZTheme panel).
				(1 -> (PhTX81ZTheme hex: '27231f')) }
		from: 0 @ 0
		to: 0 @ bounds height.
	aPainter strokeLine: 10 @ 0.5 to: bounds width - 10 @ 0.5 color: (PhTX81ZTheme hex: '4d4642') width: 1.
	aPainter strokeLine: 10 @ (bounds height - 1) to: bounds width - 10 @ (bounds height - 1) color: (PhTX81ZTheme hex: '120f0d') width: 2
]

{ #category : 'painting' }
PhTX81ZPanel >> paintCentre: aPainter [

	| window |
	self paintSectionTitle: 'VOICE' at: 142 @ 84 width: 344 on: aPainter.
	window := self lcdWindow.
	aPainter fillRoundedRect: (window translateBy: 0 @ 1) radius: 4 color: PhTX81ZTheme edge.
	aPainter
		fillRoundedRect: window
		radius: 4
		linear: {
				(0 -> (PhTX81ZTheme hex: '0c0b0a')).
				(1 -> (PhTX81ZTheme hex: '1d1a18')) }
		from: window topLeft
		to: window bottomLeft.
	aPainter innerShadowIn: window radius: 4 depth: 4 alpha: 1.
	aPainter
		text: 'CLICK DISPLAY: VOICE LIST ' , (String with: (Character value: 183)) , ' DOUBLE-CLICK: NAME'
		centeredAt: 142 + 172
		baseline: window bottom + 14
		size: 9
		spacing: 2
		color: PhTX81ZTheme printDim.
	self paintSectionTitle: 'ALGORITHM' at: 142 @ 236 width: 344 on: aPainter
]

{ #category : 'painting' }
PhTX81ZPanel >> paintHeader: aPainter [
	"the name plate: the striped logo, the tagline, the badge and the PHAUSTO wordmark; then the maroon and teal stripes"

	| logoFace logoWidth taglineX badgeWidth badgeRight wordmarkLeft |
	logoFace := aPainter faceFamily: PhTX81ZTheme logoFamily weight: AeFontWeight extraBold slant: AeFontSlant italic stretch: AeFontStretch normal.
	logoWidth := aPainter text: 'TX81Z' at: 24 @ 46 font: logoFace size: 40 spacing: 3 color: PhTX81ZTheme print.
	"lettering cut by thin lines, like the nameplates of 80s FM synths: 4 pixels solid, 2 cut"
	0 to: 6 do: [ :i |
		| y |
		y := 12 + 4 + (i * 6).
		aPainter fillRect: (20 @ y extent: logoWidth + 12 @ 2) color: (self panelColourAt: y + 1) ].
	taglineX := 24 + logoWidth + 22.
	aPainter text: 'FM DIGITAL TONE GENERATOR' at: taglineX @ 29 size: 12 spacing: 2.5 color: PhTX81ZTheme print.
	aPainter
		text: '4 OPERATOR ' , (String with: (Character value: 183)) , ' 8 ALGORITHMS ' , (String with: (Character value: 183)) , ' 8 WAVEFORMS'
		at: taglineX @ 44
		size: 11
		spacing: 2.5
		color: PhTX81ZTheme printDim.
	wordmarkLeft := self class designExtent x - 24 - (self class wordmarkWidth * 0.34).
	self paintWordmarkAt: wordmarkLeft @ 15 scale: 0.34 on: aPainter.
	badgeRight := wordmarkLeft - 14.
	badgeWidth := (aPainter widthOf: '8 VOICE POLY' size: 11 spacing: 2) + 18.
	aPainter strokeRoundedRect: (badgeRight - badgeWidth + 0.5 @ 21.5 corner: badgeRight - 0.5 @ 42.5) radius: 2 color: PhTX81ZTheme printDim width: 1.
	aPainter text: '8 VOICE POLY' at: badgeRight - badgeWidth + 9 @ 36 size: 11 spacing: 2 color: PhTX81ZTheme printDim.
	aPainter fillRect: (0 @ 64 extent: self class designExtent x @ 3) color: PhTX81ZTheme maroon.
	aPainter fillRect: (0 @ 68 extent: self class designExtent x @ 3) color: PhTX81ZTheme teal
]

{ #category : 'painting' }
PhTX81ZPanel >> paintKeybed: aPainter [

	| bed |
	bed := 24 @ 506 extent: 1382 @ 244.
	aPainter
		fillRoundedRect: bed
		radius: 3
		linear: {
				(0 -> (PhTX81ZTheme hex: '0b0a09')).
				(1 -> (PhTX81ZTheme hex: '1a1715')) }
		from: bed topLeft
		to: bed bottomLeft.
	aPainter innerShadowIn: bed radius: 3 depth: 6 alpha: 1
]

{ #category : 'painting' }
PhTX81ZPanel >> paintMaster: aPainter [

	| light bezel |
	self paintSectionTitle: 'MASTER' at: 24 @ 84 width: 100 on: aPainter.
	"the MIDI light, lit for a moment by each note"
	light := 99 @ 204.5.
	midiLit
		ifTrue: [
			aPainter fillCircle: light radius: 8 color: ((PhTX81ZTheme hex: 'ff4628') alpha: 0.3).
			aPainter fillCircle: light radius: 4.5 color: (PhTX81ZTheme hex: 'ff3b24') ]
		ifFalse: [ aPainter fillCircle: light radius: 4.5 color: (PhTX81ZTheme hex: '4a1410') ].
	self paintLabel: 'MIDI' centeredAt: 99 baseline: 223 on: aPainter.
	self paintSectionTitle: 'PROGRAM' at: 24 @ 236 width: 100 on: aPainter.
	bezel := 29.5 @ 262 extent: 89 @ 40.
	aPainter fillRoundedRect: (bezel translateBy: 0 @ 1) radius: 2 color: (Color white alpha: 0.07).
	aPainter fillRoundedRect: bezel radius: 2 color: (PhTX81ZTheme hex: '0b0b0b').
	aPainter innerShadowIn: bezel radius: 2 depth: 2 alpha: 0.9.
	aPainter fillRect: (24 @ 309 extent: 100 @ 1) color: PhTX81ZTheme edge
]

{ #category : 'painting' }
PhTX81ZPanel >> paintOn: aPainter [

	self paintBody: aPainter.
	self paintHeader: aPainter.
	self paintMaster: aPainter.
	self paintCentre: aPainter.
	self paintKeybed: aPainter
]

{ #category : 'painting' }
PhTX81ZPanel >> paintSectionTitle: aString at: aPoint width: aWidth on: aPainter [
	"index.js .section-title: a teal bar, 11px capitals spaced by 2"

	aPainter fillRoundedRect: (aPoint extent: aWidth @ 19) radius: 2 color: PhTX81ZTheme teal.
	aPainter text: aString at: aPoint + (8 @ 13.5) size: 11 spacing: 2 color: PhTX81ZTheme print
]

{ #category : 'painting' }
PhTX81ZPanel >> paintWordmarkAt: anOrigin scale: aScale on: aPainter [

	aPainter
		fill: [ :cairo |
			self class wordmarkPolygons do: [ :coordinates |
				| points |
				points := (1 to: coordinates size by: 2) collect: [ :i | anOrigin + ((coordinates at: i) @ (coordinates at: i + 1) * aScale) ].
				aPainter polygon: points on: cairo ] ]
		color: PhTX81ZTheme print
]

{ #category : 'painting' }
PhTX81ZPanel >> panelColourAt: aY [
	"the panel's gradient: #383330 at the top, #2d2925 at 6%, #27231f at the bottom"

	| proportion |
	proportion := aY / self class designExtent y.
	^ proportion < 0.06
		  ifTrue: [ (PhTX81ZTheme hex: '383330') interpolateTo: PhTX81ZTheme panel at: proportion / 0.06 ]
		  ifFalse: [ PhTX81ZTheme panel interpolateTo: (PhTX81ZTheme hex: '27231f') at: proportion - 0.06 / 0.94 ]
]

{ #category : 'events' }
PhTX81ZPanel >> parameterChanged: anAnnouncement [

	| parameter |
	parameter := anAnnouncement parameter.
	self showing: [ controls at: parameter label ifPresent: [ :control | control setValue: anAnnouncement value ] ].
	self updateDependentsOf: parameter.
	parameter isHidden ifTrue: [ ^ self ].
	self showParameter: (PhTX81ZControlSpec for: parameter) value: anAnnouncement value revert: true
]

{ #category : 'events' }
PhTX81ZPanel >> patchLoaded: anAnnouncement [

	self showSound
]

{ #category : 'events' }
PhTX81ZPanel >> patchRenamed: anAnnouncement [

	nameEditor ifNil: [ self showIdleDisplay ]
]

{ #category : 'accessing' }
PhTX81ZPanel >> pitchWheel [

	^ pitchWheel
]

{ #category : 'accessing' }
PhTX81ZPanel >> previousButton [

	^ previousButton
]

{ #category : 'lcd' }
PhTX81ZPanel >> programLabel [

	| label |
	label := synth patch label.
	^ label isEmpty
		  ifTrue: [ 'USR' ]
		  ifFalse: [ label ]
]

{ #category : 'computer keyboard' }
PhTX81ZPanel >> releaseComputerKeys [

	heldComputerKeys keysAndValuesDo: [ :key :note | keyboard releaseNote: note source: #computer ].
	heldComputerKeys removeAll
]

{ #category : 'lifecycle' }
PhTX81ZPanel >> scaleToFit: anExtent [

	^ ((anExtent x / self class designExtent x) min: anExtent y / self class designExtent y) min: 1
]

{ #category : 'lcd' }
PhTX81ZPanel >> scheduleIdleDisplay [

	idleTask ifNotNil: [ idleTask stop ].
	self isAttachedToSceneGraph ifFalse: [ ^ self ].
	idleTask := BlDelayedTaskAction new
		            delay: self class idleDelay;
		            action: [ self idleTimeout ];
		            yourself.
	self enqueueTask: idleTask
]

{ #category : 'lifecycle' }
PhTX81ZPanel >> screenExtent [

	"the Morphic world fills the screen the image runs on"

	^ (Smalltalk globals at: #World ifAbsent: [ nil ])
		  ifNil: [ self class designExtent ]
		  ifNotNil: [ :world | world extent ]
]

{ #category : 'lcd' }
PhTX81ZPanel >> showIdleDisplay [
	"the program and the voice name, then the algorithm and the volume"

	| algorithm volume |
	isShowingParameter := false.
	nameEditor ifNotNil: [ ^ self ].
	algorithm := synth algorithm rounded printString.
	volume := 'VOL' , synth volume rounded printString , 'dB'.
	lcd
		setText: self programLabel , '  ' , synth patch name
		line2: (('ALG ' , algorithm) padRightTo: 8) , (volume padLeftTo: 8)
]

{ #category : 'name editing' }
PhTX81ZPanel >> showNameEditor [

	lcd setText: 'Voice Name' line2: nameEditor text.
	lcd cursor: 1 @ nameEditor cursor
]

{ #category : 'lcd' }
PhTX81ZPanel >> showParameter: aSpec value: aNumber revert: aBoolean [
	"the title on the top line; the value and a bar graph, or for a waveform its picture, on the bottom one"

	| valueText bottom |
	nameEditor ifNotNil: [ ^ self ].
	isShowingParameter := true.
	valueText := aSpec format: aNumber.
	aSpec isWave
		ifTrue: [
			self defineWaveGlyphs: aNumber rounded.
			bottom := (valueText padRightTo: PhTX81ZLcd columns - 8) , (String withAll: ((0 to: 7) collect: [ :each | Character value: each ])) ]
		ifFalse: [ bottom := (self barGraphFor: aSpec value: aNumber cells: PhTX81ZLcd columns - 7) , ' ' , (valueText padLeftTo: 6) ].
	lcd setText: aSpec lcdTitle line2: bottom.
	aBoolean ifTrue: [ self scheduleIdleDisplay ]
]

{ #category : 'events' }
PhTX81ZPanel >> showSound [
	"every value of the synth, without sending any back"

	self showing: [ controls keysAndValuesDo: [ :label :control | control setValue: (synth at: label) ] ].
	PhTX81ZParameter all do: [ :each | self updateDependentsOf: each ].
	self showIdleDisplay
]

{ #category : 'private' }
PhTX81ZPanel >> showing: aBlock [
	"show the synth's state without sending it back"

	| wasShowing |
	wasShowing := isShowing.
	isShowing := true.
	aBlock ensure: [ isShowing := wasShowing ]
]

{ #category : 'name editing' }
PhTX81ZPanel >> startNameEdit [

	nameEditor ifNotNil: [ ^ self ].
	idleTask ifNotNil: [ idleTask stop ].
	nameEditor := PhTX81ZNameEditor on: synth patch name.
	self requestFocus.
	self showNameEditor
]

{ #category : 'accessing' }
PhTX81ZPanel >> synth [

	^ synth
]

{ #category : 'name editing' }
PhTX81ZPanel >> typeInName: aString [

	aString do: [ :each | (PhTX81ZLcd isDisplayable: each) ifTrue: [ nameEditor type: each ] ].
	self showNameEditor
]

{ #category : 'events' }
PhTX81ZPanel >> updateDependentsOf: aParameter [
	"the parts of the panel that show a parameter without being its control"

	aParameter = PhTX81ZParameter algorithm ifTrue: [
		| algorithm |
		algorithm := PhTX81ZAlgorithm number: (synth at: aParameter) rounded.
		chart selected: algorithm number.
		strips do: [ :each | each isCarrier: (algorithm isCarrier: each operator) ] ].
	aParameter isOperatorParameter ifFalse: [ ^ self ].
	aParameter shortLabel = 'Feedback' ifTrue: [ chart feedback: aParameter operator amount: (synth at: aParameter) ].
	self updateEnvelopeOf: aParameter operator
]

{ #category : 'events' }
PhTX81ZPanel >> updateEnvelopeOf: anOperator [

	(strips at: anOperator) envelope
		attackRate: (synth operator: anOperator at: 'Attack Rate')
		decayRate1: (synth operator: anOperator at: 'Decay Rate 1')
		decayLevel: (synth operator: anOperator at: 'Decay Level')
		decayRate2: (synth operator: anOperator at: 'Decay Rate 2')
		releaseRate: (synth operator: anOperator at: 'Release Rate')
]

{ #category : 'accessing' }
PhTX81ZPanel >> voiceList [

	^ voiceList
]
