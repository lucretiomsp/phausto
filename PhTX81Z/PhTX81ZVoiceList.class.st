"
I am the voice list that drops down from the LCD (index.js #voice-list): a bigger LCD in the same black bezel, with a tab for each bank (A to D) and the 32 voices of the chosen bank in two columns, the current one inverted like a highlighted LCD character. A click on a voice evaluates `onSelect` with its program number.
"
Class {
	#name : 'PhTX81ZVoiceList',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'bank',
		'currentProgram',
		'shownBank',
		'hovered',
		'onSelect'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZVoiceList class >> extent [

	^ 344 @ 357
]

{ #category : 'instance creation' }
PhTX81ZVoiceList class >> on: aBank [

	^ self new setBank: aBank
]

{ #category : 'accessing' }
PhTX81ZVoiceList class >> voicesPerBank [

	^ 32
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> bankCount [

	^ bank size // self class voicesPerBank
]

{ #category : 'event handling' }
PhTX81ZVoiceList >> clickedAt: aLocalPoint [

	(self tabAt: aLocalPoint) ifNotNil: [ :index | ^ self showBank: index ].
	(self programAt: aLocalPoint) ifNotNil: [ :program | onSelect ifNotNil: [ onSelect value: program ] ]
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> currentProgram: anIndexOrNil [

	currentProgram := anIndexOrNil.
	self invalidate
]

{ #category : 'event handling' }
PhTX81ZVoiceList >> hover: anAssociationOrNil [

	hovered = anAssociationOrNil ifTrue: [ ^ self ].
	hovered := anAssociationOrNil.
	self invalidate
]

{ #category : 'initialization' }
PhTX81ZVoiceList >> initialize [

	super initialize.
	shownBank := 1.
	self extent: self class extent.
	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		self clickedAt: (self globalPointToLocal: event position) ].
	self addEventHandlerOn: BlMouseMoveEvent do: [ :event |
		| point |
		point := self globalPointToLocal: event position.
		self hover: ((self tabAt: point) ifNotNil: [ :tab | #tab -> tab ] ifNil: [ (self programAt: point) ifNotNil: [ :program | #item -> program ] ]) ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :event | self hover: nil ]
]

{ #category : 'layout' }
PhTX81ZVoiceList >> itemRectangle: aVoiceIndex [
	"1 to 32: the first column, then the second"

	| column row |
	column := aVoiceIndex - 1 // 16.
	row := aVoiceIndex - 1 \\ 16.
	^ 17 + (column * 158) @ (52 + (row * 18)) extent: 152 @ 18
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> monoFace: aPainter [

	^ aPainter
		  faceFamily: PhTX81ZTheme monoFamily
		  weight: AeFontWeight bold
		  slant: AeFontSlant normal
		  stretch: AeFontStretch normal
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> onSelect: aBlock [

	onSelect := aBlock
]

{ #category : 'painting' }
PhTX81ZVoiceList >> paintOn: aPainter [

	| inner face ink |
	face := self monoFace: aPainter.
	ink := PhTX81ZTheme lcdInk.
	aPainter fillRoundedRect: (0 @ 0 extent: self class extent) radius: 4 color: (PhTX81ZTheme hex: '12100f').
	inner := 9 @ 9 corner: self class extent - 9.
	aPainter
		fillRect: inner
		linear: {
				(0 -> PhTX81ZTheme lcdLight).
				(1 -> PhTX81ZTheme lcdDark) }
		from: inner topLeft
		to: inner bottomLeft.
	1 to: self bankCount do: [ :index |
		| tab isCurrent label |
		tab := self tabRectangle: index.
		isCurrent := index = shownBank.
		isCurrent
			ifTrue: [ aPainter fillRect: tab color: ink ]
			ifFalse: [ hovered = (#tab -> index) ifTrue: [ aPainter fillRect: tab color: (ink alpha: 0.15) ] ].
		aPainter strokeRect: (tab insetBy: 0.5) color: ink width: 1.
		label := 'BANK ' , (String with: (Character value: $A asInteger + index - 1)).
		aPainter
			text: label
			at: tab center x - ((aPainter widthOf: label font: face size: 12 spacing: 0) / 2) @ (tab top + 15)
			font: face
			size: 12
			spacing: 0
			color: (isCurrent
					 ifTrue: [ PhTX81ZTheme lcdLight ]
					 ifFalse: [ ink ]) ].
	aPainter fillRect: (17 @ 45 extent: 310 @ 1) color: (ink alpha: 0.5).
	1 to: self class voicesPerBank do: [ :voice |
		| program item isCurrent patch |
		program := shownBank - 1 * self class voicesPerBank + voice.
		program <= bank size ifTrue: [
			item := self itemRectangle: voice.
			isCurrent := program = currentProgram.
			isCurrent
				ifTrue: [ aPainter fillRoundedRect: item radius: 1 color: ink ]
				ifFalse: [ hovered = (#item -> program) ifTrue: [ aPainter fillRoundedRect: item radius: 1 color: (ink alpha: 0.15) ] ].
			patch := bank at: program.
			aPainter
				text: patch label , ' ' , patch name
				at: item left + 6 @ (item top + 13)
				font: face
				size: 13
				spacing: 0
				color: (isCurrent
						 ifTrue: [ PhTX81ZTheme lcdLight ]
						 ifFalse: [ ink ]) ] ]
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> programAt: aLocalPoint [

	1 to: self class voicesPerBank do: [ :voice |
		((self itemRectangle: voice) containsPoint: aLocalPoint) ifTrue: [
			| program |
			program := shownBank - 1 * self class voicesPerBank + voice.
			^ program <= bank size
				  ifTrue: [ program ]
				  ifFalse: [ nil ] ] ].
	^ nil
]

{ #category : 'private' }
PhTX81ZVoiceList >> setBank: aBank [

	bank := aBank
]

{ #category : 'operations' }
PhTX81ZVoiceList >> showBank: anIndex [

	shownBank := anIndex.
	self invalidate
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> shownBank [

	^ shownBank
]

{ #category : 'accessing' }
PhTX81ZVoiceList >> tabAt: aLocalPoint [

	1 to: self bankCount do: [ :index | ((self tabRectangle: index) containsPoint: aLocalPoint) ifTrue: [ ^ index ] ].
	^ nil
]

{ #category : 'layout' }
PhTX81ZVoiceList >> tabRectangle: anIndex [

	^ 17 + (anIndex - 1 * 78.5) @ 17 extent: 74.5 @ 22
]
