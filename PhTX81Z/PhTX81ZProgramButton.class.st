"
I am a PROGRAM key of the panel (index.js .program-button): a flat 40 x 34 key with nearly square corners and an outlined arrow with a stepped back edge, which sinks while held. `onPress` runs when I go down, as on the hardware.
"
Class {
	#name : 'PhTX81ZProgramButton',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'pointsLeft',
		'isPressed',
		'onPress'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'instance creation' }
PhTX81ZProgramButton class >> next [

	^ self new setPointsLeft: false
]

{ #category : 'instance creation' }
PhTX81ZProgramButton class >> previous [

	^ self new setPointsLeft: true
]

{ #category : 'accessing' }
PhTX81ZProgramButton >> arrow [
	"the svg polygon of index.js, its 20 unit viewBox drawn 26 pixels wide in the middle of the key"

	| points |
	points := pointsLeft
		          ifTrue: [ #( #( 17 5.6 ) #( 15.5 5.6 ) #( 15.5 3.2 ) #( 3 10 ) #( 15.5 16.8 ) #( 15.5 14.4 ) #( 17 14.4 ) ) ]
		          ifFalse: [ #( #( 3 5.6 ) #( 4.5 5.6 ) #( 4.5 3.2 ) #( 17 10 ) #( 4.5 16.8 ) #( 4.5 14.4 ) #( 3 14.4 ) ) ].
	^ points collect: [ :each | 7 @ 4 + ((each first @ each second) * 1.3) ]
]

{ #category : 'initialization' }
PhTX81ZProgramButton >> initialize [

	super initialize.
	isPressed := false.
	self extent: 40 @ 34.
	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		self press ].
	self addEventHandlerOn: BlMouseUpEvent do: [ :event | self release ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :event | self release ]
]

{ #category : 'testing' }
PhTX81ZProgramButton >> isPressed [

	^ isPressed
]

{ #category : 'accessing' }
PhTX81ZProgramButton >> onPress: aBlock [

	onPress := aBlock
]

{ #category : 'painting' }
PhTX81ZProgramButton >> paintOn: aPainter [

	| key stops |
	key := 0 @ (isPressed
		        ifTrue: [ 1 ]
		        ifFalse: [ 0 ]) extent: 40 @ 34.
	stops := isPressed
		         ifTrue: [
			         {
				         (0 -> (PhTX81ZTheme hex: '3b3733')).
				         (0.6 -> (PhTX81ZTheme hex: '2d2a26')).
				         (1 -> (PhTX81ZTheme hex: '252220')) } ]
		         ifFalse: [
			         {
				         (0 -> (PhTX81ZTheme hex: '4b4641')).
				         (0.6 -> (PhTX81ZTheme hex: '34302c')).
				         (1 -> (PhTX81ZTheme hex: '2a2724')) } ].
	aPainter fillRoundedRect: key radius: 1.5 linear: stops from: key topLeft to: key bottomLeft.
	isPressed
		ifTrue: [ aPainter innerShadowIn: key radius: 1.5 depth: 4 alpha: 0.5 ]
		ifFalse: [
			aPainter strokeLine: key topLeft + (1.5 @ 0.5) to: key topRight + (-1.5 @ 0.5) color: (Color white alpha: 0.14) width: 1.
			aPainter fillRect: (key left @ (key bottom - 2) corner: key bottomRight) color: (Color black alpha: 0.35) ].
	aPainter strokePolygon: (self arrow collect: [ :each | each + key topLeft ]) color: PhTX81ZTheme print width: 1.1
]

{ #category : 'event handling' }
PhTX81ZProgramButton >> press [

	isPressed := true.
	self invalidate.
	onPress ifNotNil: [ onPress value ]
]

{ #category : 'event handling' }
PhTX81ZProgramButton >> release [

	isPressed ifFalse: [ ^ self ].
	isPressed := false.
	self invalidate
]

{ #category : 'private' }
PhTX81ZProgramButton >> setPointsLeft: aBoolean [

	pointsLeft := aBoolean
]
