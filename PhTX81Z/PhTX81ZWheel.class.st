"
I am a pitch-bend or modulation wheel (controls.js Wheel): a ridged wheel in a black housing, seen from the front. A pitch wheel runs from -1 to 1 and springs back to the centre when let go; a modulation wheel runs from 0 to 1 and stays put. `onChange` receives each new value.

I am 38 x 168: the 30 x 140 wheel in its housing, then my label.
"
Class {
	#name : 'PhTX81ZWheel',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'label',
		'isPitchBend',
		'value',
		'onChange',
		'lastDragY',
		'spring'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'instance creation' }
PhTX81ZWheel class >> modulation [

	^ self new setLabel: 'MOD' pitchBend: false
]

{ #category : 'instance creation' }
PhTX81ZWheel class >> pitchBend [

	^ self new setLabel: 'PITCH' pitchBend: true
]

{ #category : 'event handling' }
PhTX81ZWheel >> dragBy: aDeltaY [
	"a drag over 80% of the housing covers the whole range"

	| range |
	range := isPitchBend
		         ifTrue: [ 2 ]
		         ifFalse: [ 1 ].
	self setValue: value - (aDeltaY * range / (150 * 0.8)) notify: true
]

{ #category : 'initialization' }
PhTX81ZWheel >> initialize [

	super initialize.
	value := 0.
	self extent: 38 @ 168.
	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		spring ifNotNil: [ spring stop ].
		lastDragY := (self globalPointToLocal: event position) y ].
	self addEventHandlerOn: BlDragStartEvent do: [ :event | event consumed: true ].
	self addEventHandlerOn: BlDragEvent do: [ :event |
		| y |
		y := (self globalPointToLocal: event position) y.
		self dragBy: y - (lastDragY ifNil: [ y ]).
		lastDragY := y ].
	self addEventHandlerOn: BlDragEndEvent do: [ :event | self released ].
	self addEventHandlerOn: BlMouseUpEvent do: [ :event | self released ]
]

{ #category : 'testing' }
PhTX81ZWheel >> isPitchBend [

	^ isPitchBend
]

{ #category : 'accessing' }
PhTX81ZWheel >> label [

	^ label
]

{ #category : 'accessing' }
PhTX81ZWheel >> onChange: aBlock [

	onChange := aBlock
]

{ #category : 'painting' }
PhTX81ZWheel >> paintOn: aPainter [

	| wheel |
	aPainter fillRoundedRect: (0 @ 1 extent: 38 @ 150) radius: 4 color: PhTX81ZTheme edge.
	aPainter fillRoundedRect: (0 @ 0 extent: 38 @ 150) radius: 4 color: (PhTX81ZTheme hex: '0b0a09').
	aPainter innerShadowIn: (0 @ 0 extent: 38 @ 150) radius: 4 depth: 5 alpha: 1.
	wheel := 4 @ 5 extent: 30 @ 140.
	aPainter
		fillRoundedRect: wheel
		radius: 3
		linear: {
				(0 -> (PhTX81ZTheme hex: '080707')).
				(0.3 -> (PhTX81ZTheme hex: '2e2b28')).
				(0.5 -> (PhTX81ZTheme hex: '3b3734')).
				(0.7 -> (PhTX81ZTheme hex: '2e2b28')).
				(1 -> (PhTX81ZTheme hex: '080707')) }
		from: wheel topLeft
		to: wheel bottomLeft.
	self paintRidgesIn: wheel on: aPainter.
	self paintLabel: label centeredAt: 19 baseline: 165 on: aPainter
]

{ #category : 'painting' }
PhTX81ZWheel >> paintRidgesIn: aRectangle on: aPainter [
	"each ridge is a line at a fixed angle round the wheel, projected onto the visible half"

	| radius centreY rotation |
	radius := aRectangle height / 2 - 1.
	centreY := aRectangle top + (aRectangle height / 2).
	rotation := (isPitchBend
		             ifTrue: [ value ]
		             ifFalse: [ value - 0.5 * 2 ]) * 0.9.
	-20 to: 20 do: [ :i |
		| angle y facing isMarker |
		angle := i * 0.13 - rotation.
		angle abs < (Float pi / 2 - 0.05) ifTrue: [
			y := centreY + (radius * angle sin).
			facing := angle cos.
			isMarker := i = 0.
			aPainter
				strokeLine: aRectangle left + 2 @ y
				to: aRectangle right - 2 @ y
				color: ((isMarker
						  ifTrue: [ PhTX81ZTheme print ]
						  ifFalse: [ PhTX81ZTheme hex: '0b0a09' ]) alpha: 0.25 + (0.75 * facing))
				width: (isMarker
						 ifTrue: [ 3.2 ]
						 ifFalse: [ 1.4 ]) * facing ] ]
]

{ #category : 'event handling' }
PhTX81ZWheel >> released [

	isPitchBend ifTrue: [ self springBack ]
]

{ #category : 'private' }
PhTX81ZWheel >> setLabel: aString pitchBend: aBoolean [

	label := aString.
	isPitchBend := aBoolean
]

{ #category : 'accessing' }
PhTX81ZWheel >> setValue: aNumber notify: aBoolean [

	| newValue |
	newValue := (aNumber max: (isPitchBend
			              ifTrue: [ -1 ]
			              ifFalse: [ 0 ])) min: 1.
	newValue = value ifTrue: [ ^ self ].
	value := newValue.
	self invalidate.
	(aBoolean and: [ onChange notNil ]) ifTrue: [ onChange value: value ]
]

{ #category : 'event handling' }
PhTX81ZWheel >> springBack [
	"back to the centre, 40% of the way each frame; at once when not on screen"

	self isAttachedToSceneGraph ifFalse: [ ^ self setValue: 0 notify: true ].
	spring ifNotNil: [ spring stop ].
	spring := BlRepeatedTaskAction new
		          delay: 16 milliSeconds;
		          action: [
			          self setValue: (value abs < 0.02
						           ifTrue: [ 0 ]
						           ifFalse: [ value * 0.6 ]) notify: true.
			          value = 0 ifTrue: [ spring stop ] ];
		          yourself.
	self enqueueTask: spring
]

{ #category : 'accessing' }
PhTX81ZWheel >> value [

	^ value
]
