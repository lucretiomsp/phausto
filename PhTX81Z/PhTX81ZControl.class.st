"
I am a control of the panel on one value (controls.js ParameterControl): drag up or down to change it (shift for fine control), double-click to put it back to its default, scroll to nudge it; hovering shows it on the LCD.

I only talk to my listener (the panel, a Mediator), with:
- `control:changedTo:` the user moved me to a new value;
- `controlStarted:` / `controlEnded:` a gesture began / ended;
- `control:hovered:` the mouse went over me or left.

`setValue:` shows a value that comes from the synth and tells nobody. `changeValue:` is the user's: constrained by my spec, and reported only if it differs from what I show.
"
Class {
	#name : 'PhTX81ZControl',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'spec',
		'value',
		'listener',
		'dragPosition',
		'lastDragY',
		'inGesture'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'testing' }
PhTX81ZControl class >> isAbstract [

	^ self == PhTX81ZControl
]

{ #category : 'instance creation' }
PhTX81ZControl class >> spec: aControlSpec listener: aListener [

	^ self new setSpec: aControlSpec listener: aListener
]

{ #category : 'operations' }
PhTX81ZControl >> changeValue: aNumber [
	"the user asks for aNumber"

	| constrained |
	constrained := spec constrain: aNumber.
	constrained = value ifTrue: [ ^ self ].
	value := constrained.
	self invalidate.
	listener ifNotNil: [ listener control: self changedTo: value ]
]

{ #category : 'event handling' }
PhTX81ZControl >> doubleClicked [
	"back to the default"

	self startGesture.
	self changeValue: spec defaultValue.
	self endGesture
]

{ #category : 'event handling' }
PhTX81ZControl >> dragBy: aDeltaY fine: isFine [
	"aDeltaY in my local coordinates, down is positive"

	| scale |
	inGesture ifFalse: [ ^ self ].
	scale := self dragScale * (isFine
		          ifTrue: [ 0.15 ]
		          ifFalse: [ 1 ]).
	dragPosition := (dragPosition - (aDeltaY * scale) max: 0) min: 1.
	self changeValue: (spec fromNormalised: dragPosition)
]

{ #category : 'accessing' }
PhTX81ZControl >> dragScale [
	"how much of my travel a pixel of dragging covers"

	^ self subclassResponsibility
]

{ #category : 'event handling' }
PhTX81ZControl >> endGesture [

	inGesture ifFalse: [ ^ self ].
	inGesture := false.
	listener ifNotNil: [ listener controlEnded: self ]
]

{ #category : 'event handling' }
PhTX81ZControl >> hovered: aBoolean [

	listener ifNotNil: [ listener control: self hovered: aBoolean ]
]

{ #category : 'initialization' }
PhTX81ZControl >> initialize [

	super initialize.
	inGesture := false.
	self initializeEvents
]

{ #category : 'initialization' }
PhTX81ZControl >> initializeEvents [

	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		self pressedAt: (self globalPointToLocal: event position) ].
	self addEventHandlerOn: BlDragStartEvent do: [ :event |
		event consumed: true.
		lastDragY := (self globalPointToLocal: event position) y ].
	self addEventHandlerOn: BlDragEvent do: [ :event |
		| y |
		event consumed: true.
		y := (self globalPointToLocal: event position) y.
		self dragBy: y - (lastDragY ifNil: [ y ]) fine: event modifiers isShift.
		lastDragY := y ].
	self addEventHandlerOn: BlDragEndEvent do: [ :event | self endGesture ].
	self addEventHandlerOn: BlMouseUpEvent do: [ :event | self endGesture ].
	self addEventHandlerOn: BlDoubleClickEvent do: [ :event | self doubleClicked ].
	self addEventHandlerOn: BlMouseWheelEvent do: [ :event |
		event consumed: true.
		self nudge: (event isScrollUp
				 ifTrue: [ 1 ]
				 ifFalse: [ -1 ]) fine: event modifiers isShift ].
	self addEventHandlerOn: BlMouseEnterEvent do: [ :event | self hovered: true ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :event | self hovered: false ]
]

{ #category : 'initialization' }
PhTX81ZControl >> initializeLook [
	"my size, once my spec is known"
]

{ #category : 'testing' }
PhTX81ZControl >> isInGesture [

	^ inGesture
]

{ #category : 'accessing' }
PhTX81ZControl >> normalised [
	"my position, from 0 to 1, along my travel"

	^ spec toNormalised: value
]

{ #category : 'event handling' }
PhTX81ZControl >> nudge: aDirection fine: isFine [
	"the scroll wheel: a stepped control moves by its step, the others by 1/200 of their travel"

	| amount |
	amount := aDirection * (isFine
		           ifTrue: [ 0.1 ]
		           ifFalse: [ 1 ]).
	self startGesture.
	spec isStepped
		ifTrue: [ self changeValue: value + (amount * spec step) ]
		ifFalse: [ self changeValue: (spec fromNormalised: ((self normalised + (amount / 200) max: 0) min: 1)) ].
	self endGesture
]

{ #category : 'accessing' }
PhTX81ZControl >> parameter [

	^ spec parameter
]

{ #category : 'event handling' }
PhTX81ZControl >> pressedAt: aLocalPoint [
	"a drag may follow"

	self startGesture.
	lastDragY := aLocalPoint y
]

{ #category : 'private' }
PhTX81ZControl >> setSpec: aControlSpec listener: aListener [

	spec := aControlSpec.
	listener := aListener.
	value := aControlSpec defaultValue.
	self initializeLook
]

{ #category : 'operations' }
PhTX81ZControl >> setValue: aNumber [
	"show a value that comes from the synth"

	value := aNumber.
	self invalidate
]

{ #category : 'accessing' }
PhTX81ZControl >> spec [

	^ spec
]

{ #category : 'event handling' }
PhTX81ZControl >> startGesture [

	inGesture ifTrue: [ ^ self ].
	inGesture := true.
	dragPosition := self normalised.
	listener ifNotNil: [ listener controlStarted: self ]
]

{ #category : 'accessing' }
PhTX81ZControl >> value [

	^ value
]
