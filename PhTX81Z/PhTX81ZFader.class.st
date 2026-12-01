"
I am the DX-style fader of the TX81Z panel (controls.js Slider and the .slider CSS of index.js): a printed 0-10 scale on both sides, a slot, a cap with a cream line, and my label underneath. Dragging moves the cap with the mouse; a press on the slot first jumps the cap there.

The web control is 34 pixels wide with its scale overhanging by 3 on each side, so I am 40 wide and draw the 34 pixel control 3 pixels in.
"
Class {
	#name : 'PhTX81ZFader',
	#superclass : 'PhTX81ZControl',
	#instVars : [
		'height'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'instance creation' }
PhTX81ZFader class >> spec: aControlSpec listener: aListener height: anInteger [

	^ self new setSpec: aControlSpec listener: aListener height: anInteger
]

{ #category : 'accessing' }
PhTX81ZFader >> capHeight [

	^ 22
]

{ #category : 'accessing' }
PhTX81ZFader >> capRectangle [

	| top |
	top := 1 - self normalised * self travel.
	^ 8 @ top extent: 24 @ self capHeight
]

{ #category : 'accessing' }
PhTX81ZFader >> dragScale [

	^ 1 / self travel
]

{ #category : 'accessing' }
PhTX81ZFader >> height [
	"the height of the travel area, without the label"

	^ height
]

{ #category : 'initialization' }
PhTX81ZFader >> initializeLook [

	height ifNil: [ height := 150 ].
	self extent: 40 @ (height + 14)
]

{ #category : 'painting' }
PhTX81ZFader >> paintCapOn: aPainter [

	| cap |
	cap := self capRectangle.
	aPainter shadowUnder: cap radius: 2 offset: 3 blur: 4 alpha: 0.7.
	aPainter
		fillRoundedRect: cap
		radius: 2
		linear: {
				(0 -> (PhTX81ZTheme hex: '45403c')).
				(0.45 -> (PhTX81ZTheme hex: '1e1c1a')).
				(0.55 -> (PhTX81ZTheme hex: '121110')).
				(1 -> (PhTX81ZTheme hex: '2c2926')) }
		from: cap topLeft
		to: cap bottomLeft.
	aPainter strokeLine: cap topLeft + (2 @ 0.5) to: cap topRight + (-2 @ 0.5) color: (Color white alpha: 0.18) width: 1.
	aPainter fillRect: (cap left + 2 @ (cap center y - 1) extent: cap width - 4 @ 2) color: PhTX81ZTheme print
]

{ #category : 'painting' }
PhTX81ZFader >> paintOn: aPainter [

	self paintScaleOn: aPainter.
	aPainter recess: (17 @ 4 corner: 23 @ (height - 4)) radius: 3 color: (PhTX81ZTheme hex: '0a0908').
	self paintCapOn: aPainter.
	self paintLabel: spec panelLabel centeredAt: 20 baseline: height + 11 on: aPainter
]

{ #category : 'painting' }
PhTX81ZFader >> paintScaleOn: aPainter [
	"a tick per tenth, longer every five, on both sides of the slot"

	0 to: 10 do: [ :i |
		| y length |
		y := self capHeight / 2 + (self travel * (1 - (i / 10))).
		length := i \\ 5 = 0
			          ifTrue: [ 7 ]
			          ifFalse: [ 4 ].
		aPainter strokeLine: 9 - length @ y to: 9 @ y color: PhTX81ZTheme printDim width: 1.
		aPainter strokeLine: 31 @ y to: 31 + length @ y color: PhTX81ZTheme printDim width: 1 ]
]

{ #category : 'event handling' }
PhTX81ZFader >> pressedAt: aLocalPoint [
	"a press off the cap first jumps the cap's centre to the mouse"

	super pressedAt: aLocalPoint.
	(self capRectangle containsPoint: aLocalPoint) ifTrue: [ ^ self ].
	self changeValue: (spec fromNormalised: 1 - ((aLocalPoint y - (self capHeight / 2)) / self travel)).
	dragPosition := self normalised
]

{ #category : 'private' }
PhTX81ZFader >> setSpec: aControlSpec listener: aListener height: anInteger [

	height := anInteger.
	self setSpec: aControlSpec listener: aListener
]

{ #category : 'accessing' }
PhTX81ZFader >> travel [

	^ height - self capHeight
]
