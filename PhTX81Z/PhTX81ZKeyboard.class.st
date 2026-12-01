"
I am the keyboard of the TX81Z panel (controls.js Keyboard): 61 keys from C2 (MIDI 36). The lower down a key you click, the louder the note (velocity 30 to 127); the note follows the mouse as it glides across the keys. Keys held by any source (the mouse, the computer keyboard, a sequencer...) are shown down.

`onNoteOn` receives the note and the velocity, `onNoteOff` the note.
"
Class {
	#name : 'PhTX81ZKeyboard',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'lowestNote',
		'numberOfKeys',
		'keys',
		'held',
		'pointerNote',
		'onNoteOn',
		'onNoteOff'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZKeyboard class >> blackKeyOffsets [
	"pitch class -> offset of a black key from the boundary of its white keys, in white key widths"

	^ Dictionary new
		  at: 1 put: -0.1;
		  at: 3 put: 0.1;
		  at: 6 put: -0.12;
		  at: 8 put: 0;
		  at: 10 put: 0.12;
		  yourself
]

{ #category : 'accessing' }
PhTX81ZKeyboard class >> extent [

	^ 1382 @ 232
]

{ #category : 'testing' }
PhTX81ZKeyboard class >> isBlack: aNote [

	^ self blackKeyOffsets includesKey: aNote \\ 12
]

{ #category : 'accessing' }
PhTX81ZKeyboard >> blackKeyHeight [

	^ self class extent y * 0.62
]

{ #category : 'private' }
PhTX81ZKeyboard >> buildKeys [
	"note -> rectangle, white keys first"

	| whiteWidth blackWidth whiteIndex offsets |
	offsets := self class blackKeyOffsets.
	whiteWidth := self class extent x / ((lowestNote to: self highestNote) reject: [ :each | self class isBlack: each ]) size.
	blackWidth := whiteWidth * 0.58.
	keys := OrderedDictionary new.
	whiteIndex := 0.
	lowestNote to: self highestNote do: [ :note |
		(self class isBlack: note)
			ifTrue: [
				| centre |
				centre := whiteIndex + (offsets at: note \\ 12) * whiteWidth.
				keys at: note put: (centre - (blackWidth / 2) @ 0 extent: blackWidth @ self blackKeyHeight) ]
			ifFalse: [
				keys at: note put: (whiteIndex * whiteWidth @ 0 extent: whiteWidth @ self class extent y).
				whiteIndex := whiteIndex + 1 ] ]
]

{ #category : 'accessing' }
PhTX81ZKeyboard >> highestNote [

	^ lowestNote + numberOfKeys - 1
]

{ #category : 'initialization' }
PhTX81ZKeyboard >> initialize [

	super initialize.
	lowestNote := 36.
	numberOfKeys := 61.
	held := Dictionary new.
	self extent: self class extent.
	self buildKeys.
	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		self pressAt: (self globalPointToLocal: event position) ].
	self addEventHandlerOn: BlDragStartEvent do: [ :event | event consumed: true ].
	self addEventHandlerOn: BlDragEvent do: [ :event | self pressAt: (self globalPointToLocal: event position) ].
	self addEventHandlerOn: BlDragEndEvent do: [ :event | self releasePointer ].
	self addEventHandlerOn: BlMouseUpEvent do: [ :event | self releasePointer ]
]

{ #category : 'testing' }
PhTX81ZKeyboard >> isHeld: aNote [

	^ (held at: aNote ifAbsent: [ #() ]) notEmpty
]

{ #category : 'accessing' }
PhTX81ZKeyboard >> noteAt: aLocalPoint [
	"note -> velocity under aLocalPoint, or nil"

	| velocity |
	(aLocalPoint x between: 0 and: self class extent x) ifFalse: [ ^ nil ].
	(aLocalPoint y between: 0 and: self class extent y) ifFalse: [ ^ nil ].
	velocity := [ :proportion | 30 + (97 * ((proportion max: 0) min: 1)) ] .
	aLocalPoint y < self blackKeyHeight ifTrue: [
		keys keysAndValuesDo: [ :note :rect |
			((self class isBlack: note) and: [ aLocalPoint x >= rect left and: [ aLocalPoint x < rect right ] ]) ifTrue: [
				^ note -> (velocity value: aLocalPoint y / self blackKeyHeight) rounded ] ] ].
	keys keysAndValuesDo: [ :note :rect |
		((self class isBlack: note) not and: [ aLocalPoint x >= rect left and: [ aLocalPoint x < rect right ] ]) ifTrue: [
			^ note -> (velocity value: aLocalPoint y / self class extent y) rounded ] ].
	^ self highestNote -> (velocity value: aLocalPoint y / self class extent y) rounded
]

{ #category : 'accessing' }
PhTX81ZKeyboard >> onNoteOff: aBlock [

	onNoteOff := aBlock
]

{ #category : 'accessing' }
PhTX81ZKeyboard >> onNoteOn: aBlock [

	onNoteOn := aBlock
]

{ #category : 'painting' }
PhTX81ZKeyboard >> paintBlack: aRectangle down: isDown on: aPainter [

	| band |
	aPainter shadowUnder: aRectangle radius: 3 offset: (isDown ifTrue: [ 1 ] ifFalse: [ 3 ]) blur: (isDown ifTrue: [ 1 ] ifFalse: [ 3 ]) alpha: 0.55.
	aPainter
		fillRoundedRect: aRectangle
		top: 0
		bottom: 3
		linear: (isDown
				 ifTrue: [
					 {
						 (0 -> (PhTX81ZTheme hex: '080707')).
						 (0.18 -> (PhTX81ZTheme hex: '1c1a18')).
						 (0.8 -> (PhTX81ZTheme hex: '151312')).
						 (1 -> (PhTX81ZTheme hex: '040404')) } ]
				 ifFalse: [
					 {
						 (0 -> (PhTX81ZTheme hex: '0a0909')).
						 (0.18 -> (PhTX81ZTheme hex: '262321')).
						 (0.8 -> (PhTX81ZTheme hex: '1b1917')).
						 (1 -> (PhTX81ZTheme hex: '050505')) } ])
		from: aRectangle topLeft
		to: aRectangle topRight.
	"inset 0 -8px 0 #2f2b28, inset 0 -9px 0 #0c0b0a: the front edge of the key"
	band := isDown
		        ifTrue: [ 3 ]
		        ifFalse: [ 8 ].
	aPainter fillRoundedRect: (aRectangle left @ (aRectangle bottom - band) corner: aRectangle bottomRight) top: 0 bottom: 3 color: (PhTX81ZTheme hex: '2f2b28').
	aPainter fillRect: (aRectangle left @ (aRectangle bottom - band - 1) extent: aRectangle width @ 1) color: (PhTX81ZTheme hex: '0c0b0a')
]

{ #category : 'painting' }
PhTX81ZKeyboard >> paintOn: aPainter [

	keys keysAndValuesDo: [ :note :rect | (self class isBlack: note) ifFalse: [ self paintWhite: rect down: (self isHeld: note) on: aPainter ] ].
	keys keysAndValuesDo: [ :note :rect | (self class isBlack: note) ifTrue: [ self paintBlack: rect down: (self isHeld: note) on: aPainter ] ]
]

{ #category : 'painting' }
PhTX81ZKeyboard >> paintWhite: aRectangle down: isDown on: aPainter [

	aPainter fillRoundedRect: aRectangle top: 0 bottom: 4 color: (PhTX81ZTheme hex: '8d887d').
	aPainter
		fillRoundedRect: (aRectangle left + 1 @ aRectangle top corner: aRectangle right - 1 @ (aRectangle bottom - 1))
		top: 0
		bottom: 3
		linear: (isDown
				 ifTrue: [
					 {
						 (0 -> (PhTX81ZTheme hex: 'c9c3b5')).
						 (0.15 -> (PhTX81ZTheme hex: 'e5e0d4')).
						 (1 -> (PhTX81ZTheme hex: 'ebe7dd')) } ]
				 ifFalse: [
					 {
						 (0 -> (PhTX81ZTheme hex: 'd8d3c6')).
						 (0.12 -> (PhTX81ZTheme hex: 'f2eee4')).
						 (0.88 -> (PhTX81ZTheme hex: 'f7f4ec')).
						 (1 -> (PhTX81ZTheme hex: 'dcd7cb')) } ])
		from: aRectangle topLeft
		to: aRectangle bottomLeft.
	"inset 0 -5px 0 #cfc9ba: the front lip"
	aPainter
		fillRoundedRect: (aRectangle left + 1 @ (aRectangle bottom - (isDown ifTrue: [ 3 ] ifFalse: [ 6 ])) corner: aRectangle right - 1 @ (aRectangle bottom - 1))
		top: 0
		bottom: 3
		color: (PhTX81ZTheme hex: (isDown ifTrue: [ 'c2bcad' ] ifFalse: [ 'cfc9ba' ])).
	isDown ifTrue: [ aPainter fillRect: (aRectangle left + 1 @ aRectangle top extent: 3 @ (aRectangle height - 4)) color: (Color black alpha: 0.08) ]
]

{ #category : 'event handling' }
PhTX81ZKeyboard >> pressAt: aLocalPoint [
	"the mouse plays the note under it; gliding to another key moves the note"

	| hit |
	hit := self noteAt: aLocalPoint.
	pointerNote = (hit ifNotNil: [ hit key ]) ifTrue: [ ^ self ].
	self releasePointer.
	hit ifNil: [ ^ self ].
	pointerNote := hit key.
	self pressNote: hit key velocity: hit value source: #pointer
]

{ #category : 'operations' }
PhTX81ZKeyboard >> pressNote: aNote velocity: aVelocity source: aSource [
	"play aNote for aSource"

	(aNote between: 0 and: 127) ifFalse: [ ^ self ].
	self setNote: aNote held: true source: aSource.
	onNoteOn ifNotNil: [ onNoteOn value: aNote value: aVelocity ]
]

{ #category : 'operations' }
PhTX81ZKeyboard >> releaseNote: aNote source: aSource [

	(aNote between: 0 and: 127) ifFalse: [ ^ self ].
	self setNote: aNote held: false source: aSource.
	onNoteOff ifNotNil: [ onNoteOff value: aNote ]
]

{ #category : 'event handling' }
PhTX81ZKeyboard >> releasePointer [

	pointerNote ifNil: [ ^ self ].
	self releaseNote: pointerNote source: #pointer.
	pointerNote := nil
]

{ #category : 'operations' }
PhTX81ZKeyboard >> setNote: aNote held: aBoolean source: aSource [
	"show aNote held or not without playing it, e.g. for notes that come from elsewhere"

	| sources |
	sources := held at: aNote ifAbsentPut: [ Set new ].
	aBoolean
		ifTrue: [ sources add: aSource ]
		ifFalse: [ sources remove: aSource ifAbsent: [  ] ].
	self invalidate
]
