"
I am the strip of one operator (index.js .operator), 218 x 406: a maroon header with OPERATOR n and CARRIER or MODULATOR, the WAVE / RATIO / FIXED / FEEDBACK knobs, the KVS / RATE SCL knobs and the envelope sketch, and at the bottom the OUTPUT level fader and the five ENVELOPE GENERATOR faders.

My controls report to the listener they were made with (the panel).
"
Class {
	#name : 'PhTX81ZOperatorStrip',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'operator',
		'isCarrier',
		'controls',
		'envelope'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZOperatorStrip class >> extent [

	^ 218 @ 406
]

{ #category : 'instance creation' }
PhTX81ZOperatorStrip class >> operator: anInteger listener: aListener [

	^ self new setOperator: anInteger listener: aListener
]

{ #category : 'building' }
PhTX81ZOperatorStrip >> add: aControl at: aPoint [

	aControl position: aPoint.
	controls at: aControl parameter label put: aControl.
	self addChild: aControl.
	^ aControl
]

{ #category : 'accessing' }
PhTX81ZOperatorStrip >> controls [
	"parameter label -> control"

	^ controls
]

{ #category : 'accessing' }
PhTX81ZOperatorStrip >> envelope [

	^ envelope
]

{ #category : 'building' }
PhTX81ZOperatorStrip >> fader: aShortLabel listener: aListener [

	^ PhTX81ZFader
		  spec: (PhTX81ZControlSpec for: (PhTX81ZParameter operator: operator named: aShortLabel))
		  listener: aListener
		  height: 174
]

{ #category : 'initialization' }
PhTX81ZOperatorStrip >> initialize [

	super initialize.
	isCarrier := false.
	controls := Dictionary new.
	self extent: self class extent
]

{ #category : 'accessing' }
PhTX81ZOperatorStrip >> isCarrier [

	^ isCarrier
]

{ #category : 'accessing' }
PhTX81ZOperatorStrip >> isCarrier: aBoolean [

	isCarrier := aBoolean.
	self invalidate
]

{ #category : 'building' }
PhTX81ZOperatorStrip >> knob: aShortLabel listener: aListener [

	^ PhTX81ZKnob
		  spec: (PhTX81ZControlSpec for: (PhTX81ZParameter operator: operator named: aShortLabel))
		  listener: aListener
]

{ #category : 'accessing' }
PhTX81ZOperatorStrip >> operator [

	^ operator
]

{ #category : 'painting' }
PhTX81ZOperatorStrip >> paintGroup: aTitle from: aLeft width: aWidth line: aColor on: aPainter [

	aPainter
		text: aTitle
		centeredAt: aLeft + (aWidth / 2)
		baseline: 201
		size: 9
		spacing: 1.5
		color: PhTX81ZTheme print.
	aPainter fillRect: (aLeft @ 206 extent: aWidth @ 2) color: aColor
]

{ #category : 'painting' }
PhTX81ZOperatorStrip >> paintOn: aPainter [

	| bounds |
	bounds := 0 @ 0 extent: self class extent.
	aPainter fillRoundedRect: bounds radius: 4 color: (Color black alpha: 0.12).
	aPainter strokeRoundedRect: (bounds insetBy: 0.5) radius: 4 color: (PhTX81ZTheme hex: '3d3733') width: 1.
	"the header"
	aPainter fillRoundedRect: (0 @ 0 extent: bounds width @ 23) top: 4 bottom: 0 color: PhTX81ZTheme maroon.
	aPainter text: 'OPERATOR ' , operator printString at: 8 @ 16 size: 12 spacing: 2 color: PhTX81ZTheme print.
	aPainter
		text: (isCarrier
				 ifTrue: [ 'CARRIER' ]
				 ifFalse: [ 'MODULATOR' ])
		rightAt: bounds width - 8
		baseline: 15
		size: 9
		spacing: 1.5
		color: (isCarrier
				 ifTrue: [ PhTX81ZTheme print ]
				 ifFalse: [ PhTX81ZTheme hex: 'e8b9ba' ]).
	"the fader groups: a title over a line, maroon for the output, teal for the envelope"
	self paintGroup: 'OUTPUT' from: 4 width: 34 line: PhTX81ZTheme maroonLight on: aPainter.
	self paintGroup: 'ENVELOPE GENERATOR' from: 44 width: 170 line: PhTX81ZTheme teal on: aPainter
]

{ #category : 'private' }
PhTX81ZOperatorStrip >> setOperator: anInteger listener: aListener [

	operator := anInteger.
	#( 'Waveshape' 'Freq Multiplier' 'Fixed Freq' 'Feedback' ) withIndexDo: [ :each :i |
		self add: (self knob: each listener: aListener) at: 4 + (i - 1 * (50 + (10 / 3))) @ 31 ].
	self add: (self knob: 'KVS' listener: aListener) at: 4 @ 101.
	self add: (self knob: 'Rate Scaling' listener: aListener) at: 61 @ 101.
	envelope := PhTX81ZEnvelopeDisplay new.
	envelope position: 118 @ 110.
	self addChild: envelope.
	self add: (self fader: 'Level' listener: aListener) at: 1 @ 212.
	#( 'Attack Rate' 'Decay Rate 1' 'Decay Level' 'Decay Rate 2' 'Release Rate' ) withIndexDo: [ :each :i |
		self add: (self fader: each listener: aListener) at: 41 + (i - 1 * 34) @ 212 ]
]
