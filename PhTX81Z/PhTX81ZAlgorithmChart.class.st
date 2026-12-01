"
I am the chart of the eight algorithms (algorithms.js), in the style printed on the panels of 4-operator FM synths: 4 x 2 cells of 84 x 112, the selected one in mustard. Each diagram has the operators as boxes (carriers in maroon), the modulation wires, the output bus with its arrow, and a dashed loop on each operator with feedback. A click on a cell evaluates `onSelect` with its number.

Where each operator sits is my layout (`positions`); which operator modulates which, and which are heard, come from `PhTX81ZAlgorithm`, like the Faust matrix.
"
Class {
	#name : 'PhTX81ZAlgorithmChart',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'selected',
		'feedback',
		'hovered',
		'onSelect'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZAlgorithmChart class >> cellExtent [

	^ 84 @ 112
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart class >> columns [

	^ 4
]

{ #category : 'layout' }
PhTX81ZAlgorithmChart class >> positions [
	"algorithms.js: for each algorithm, the column and the row (from the bottom) of operators 1 to 4"

	^ #( #( #( 0 0 ) #( 0 1 ) #( 0 2 ) #( 0 3 ) )
	     #( #( 0.5 0 ) #( 0.5 1 ) #( 0 2 ) #( 1 2 ) )
	     #( #( 0.5 0 ) #( 0 1 ) #( 0 2 ) #( 1 1 ) )
	     #( #( 0.5 0 ) #( 0 1 ) #( 1 1 ) #( 1 2 ) )
	     #( #( 0 0 ) #( 0 1 ) #( 1 0 ) #( 1 1 ) )
	     #( #( 0 0 ) #( 1 0 ) #( 2 0 ) #( 1 1 ) )
	     #( #( 0 0 ) #( 1 0 ) #( 2 0 ) #( 2 1 ) )
	     #( #( 0 0 ) #( 1 0 ) #( 2 0 ) #( 3 0 ) ) )
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> cellAt: aLocalPoint [
	"the algorithm under aLocalPoint, or nil"

	| column row |
	column := (aLocalPoint x / self class cellExtent x) floor.
	row := (aLocalPoint y / self class cellExtent y) floor.
	((column between: 0 and: self class columns - 1) and: [ row between: 0 and: 1 ]) ifFalse: [ ^ nil ].
	^ row * self class columns + column + 1
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> centreOf: anOperator in: anAlgorithmNumber [
	"in the cell's coordinates"

	| positions maxColumn left position |
	positions := self class positions at: anAlgorithmNumber.
	maxColumn := (positions collect: [ :each | each first ]) max.
	left := self class cellExtent x - (maxColumn * 20) - 8 / 2.
	position := positions at: anOperator.
	^ left + (position first * 20) @ (self class cellExtent y - 16 - 18 - (position second * 21))
]

{ #category : 'event handling' }
PhTX81ZAlgorithmChart >> clickedAt: aLocalPoint [

	(self cellAt: aLocalPoint) ifNotNil: [ :number | onSelect ifNotNil: [ onSelect value: number ] ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> feedback: anOperator [

	^ feedback at: anOperator
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> feedback: anOperator amount: aNumber [

	feedback at: anOperator put: aNumber.
	self invalidate
]

{ #category : 'event handling' }
PhTX81ZAlgorithmChart >> hover: aNumberOrNil [

	hovered = aNumberOrNil ifTrue: [ ^ self ].
	hovered := aNumberOrNil.
	self invalidate
]

{ #category : 'initialization' }
PhTX81ZAlgorithmChart >> initialize [

	super initialize.
	selected := 1.
	feedback := Array new: 4 withAll: 0.
	self extent: self class cellExtent * (self class columns @ 2).
	self addEventHandlerOn: BlMouseDownEvent do: [ :event |
		event consumed: true.
		self clickedAt: (self globalPointToLocal: event position) ].
	self addEventHandlerOn: BlMouseMoveEvent do: [ :event | self hover: (self cellAt: (self globalPointToLocal: event position)) ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :event | self hover: nil ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> onSelect: aBlock [

	onSelect := aBlock
]

{ #category : 'painting' }
PhTX81ZAlgorithmChart >> paint: anAlgorithm at: anOrigin on: aPainter [

	| number isSelected wire box busY carrierXs at outputX |
	number := anAlgorithm number.
	isSelected := number = selected.
	wire := isSelected
		        ifTrue: [ PhTX81ZTheme print ]
		        ifFalse: [ PhTX81ZTheme printDim ].
	box := 15.
	busY := self class cellExtent y - 16.
	at := [ :operator | anOrigin + (self centreOf: operator in: number) ].
	"background"
	isSelected
		ifTrue: [ aPainter fillRoundedRect: (anOrigin + 3 extent: self class cellExtent - 6) radius: 3 color: (PhTX81ZTheme mustard alpha: 0.16) ]
		ifFalse: [ hovered = number ifTrue: [ aPainter fillRoundedRect: (anOrigin + 3 extent: self class cellExtent - 6) radius: 3 color: (PhTX81ZTheme print alpha: 0.05) ] ].
	aPainter
		strokeRoundedRect: (anOrigin + 3.5 extent: self class cellExtent - 7)
		radius: 3
		color: (isSelected
				 ifTrue: [ PhTX81ZTheme mustard ]
				 ifFalse: [ PhTX81ZTheme edge ])
		width: 1.
	aPainter
		text: number printString
		at: anOrigin + (10 @ 19)
		size: 13
		spacing: 0
		color: (isSelected
				 ifTrue: [ PhTX81ZTheme mustard ]
				 ifFalse: [ PhTX81ZTheme printDim ]).
	"modulation: from the bottom of the modulator to the top of the operator it modulates"
	anAlgorithm modulations do: [ :each |
		| a b startY endY midY |
		a := at value: each key.
		b := at value: each value.
		startY := a y + (box / 2).
		endY := b y - (box / 2).
		midY := startY + endY / 2.
		aPainter strokePolyline: { a x @ startY. a x @ midY. b x @ midY. b x @ endY } color: wire width: 1.4 ].
	"the carriers feed the output bus"
	carrierXs := anAlgorithm carriers collect: [ :each | (at value: each) x ].
	anAlgorithm carriers do: [ :each |
		| c |
		c := at value: each.
		aPainter strokeLine: c x @ (c y + (box / 2)) to: c x @ (anOrigin y + busY) color: wire width: 1.4 ].
	aPainter strokeLine: carrierXs min @ (anOrigin y + busY) to: carrierXs max @ (anOrigin y + busY) color: wire width: 1.4.
	outputX := carrierXs min + carrierXs max / 2.
	aPainter strokeLine: outputX @ (anOrigin y + busY) to: outputX @ (anOrigin y + busY + 7) color: wire width: 1.4.
	aPainter strokePolyline: { outputX - 3 @ (anOrigin y + busY + 4). outputX @ (anOrigin y + busY + 7). outputX + 3 @ (anOrigin y + busY + 4) } color: wire width: 1.4.
	"feedback loops"
	anAlgorithm operators do: [ :operator |
		(feedback at: operator) > 0 ifTrue: [
			| c x top bottom |
			c := at value: operator.
			x := c x + (box / 2).
			top := c y - (box / 2) - 3.
			bottom := c y + (box / 2) + 3.
			aPainter
				strokePolyline: { c x @ (c y + (box / 2)). c x @ bottom. x + 4 @ bottom. x + 4 @ top. c x @ top. c x @ (c y - (box / 2)) }
				color: wire
				width: 1.4
				dashes: #( 2 1.5 ) ] ].
	"the operators"
	anAlgorithm operators do: [ :operator |
		| c rect |
		c := at value: operator.
		rect := c - (box / 2) extent: box @ box.
		aPainter
			fillRect: rect
			color: ((anAlgorithm isCarrier: operator)
					 ifTrue: [ PhTX81ZTheme maroon ]
					 ifFalse: [ PhTX81ZTheme panelDark ]).
		aPainter strokeRect: rect color: wire width: 1.4.
		aPainter
			text: operator printString
			centeredAt: c x
			baseline: c y + 4
			size: 10
			spacing: 0
			color: PhTX81ZTheme print ]
]

{ #category : 'painting' }
PhTX81ZAlgorithmChart >> paintOn: aPainter [

	PhTX81ZAlgorithm all do: [ :each |
		| index |
		index := each number - 1.
		self
			paint: each
			at: self class cellExtent * ((index \\ self class columns) @ (index // self class columns))
			on: aPainter ]
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> selected [

	^ selected
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> selected: anAlgorithmNumber [

	selected := anAlgorithmNumber.
	self invalidate
]
