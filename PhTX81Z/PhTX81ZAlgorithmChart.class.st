"
I draw the chart of a `PhTX81ZAlgorithm`, as printed on the TX81Z: one box per operator, modulators above what they modulate, carriers on the bottom row joined to the output. A click on me evaluates `onClick` (the panel steps to the next algorithm).

Layout: the row of an operator is its level (`PhTX81ZAlgorithm>>levelOf:`); its column is the mean of the columns of the operators it modulates, or the next free one.
"
Class {
	#name : 'PhTX81ZAlgorithmChart',
	#superclass : 'BlElement',
	#instVars : [
		'algorithm',
		'onClick',
		'columns'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZAlgorithmChart class >> boxSize [

	^ 26
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart class >> gap [

	^ 12
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> algorithm [

	^ algorithm
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> algorithm: aPhTX81ZAlgorithm [

	algorithm := aPhTX81ZAlgorithm.
	self rebuild
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> boxFor: anOperator [

	| box |
	box := BlElement new
		       extent: self class boxSize asPoint;
		       background: ((algorithm isCarrier: anOperator)
				        ifTrue: [ Color orange ]
				        ifFalse: [ Color gray: 0.75 ]);
		       geometry: (BlRoundedRectangleGeometry cornerRadius: 3);
		       layout: BlFrameLayout new;
		       position: (self originOf: anOperator);
		       yourself.
	box addChild: (BlTextElement new
			 text: (anOperator printString asRopedText
					  bold;
					  fontSize: 14;
					  foreground: Color black);
			 constraintsDo: [ :c |
				 c frame horizontal alignCenter.
				 c frame vertical alignCenter ];
			 yourself).
	^ box
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> centerOf: anOperator [

	^ (self originOf: anOperator) + (self class boxSize / 2) asPoint
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> computeColumns [
	"bottom row first, so a modulator can sit above what it modulates"

	| taken |
	columns := Dictionary new.
	taken := Dictionary new.
	(algorithm operators asSortedCollection: [ :a :b |
		 (algorithm levelOf: a) < (algorithm levelOf: b) or: [ (algorithm levelOf: a) = (algorithm levelOf: b) and: [ a <= b ] ] ])
		do: [ :operator |
			| row targets column |
			row := taken at: (algorithm levelOf: operator) ifAbsentPut: [ Set new ].
			targets := algorithm modulatedBy: operator.
			column := targets isEmpty
				          ifTrue: [ 0 ]
				          ifFalse: [ ((targets inject: 0 into: [ :sum :each | sum + (columns at: each) ]) / targets size) rounded ].
			[ row includes: column ] whileTrue: [ column := column + 1 ].
			row add: column.
			columns at: operator put: column ]
]

{ #category : 'initialization' }
PhTX81ZAlgorithmChart >> initialize [

	super initialize.
	self
		layout: BlBasicLayout new;
		extent: self class gap * 5 + (self class boxSize * 4) @ (self class gap * 6 + (self class boxSize * 4));
		background: (Color gray: 0.12);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4).
	self addEventHandlerOn: BlClickEvent do: [ :anEvent | onClick ifNotNil: [ :block | block value ] ].
	self algorithm: (PhTX81ZAlgorithm number: 1)
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> lineFrom: aPoint to: anotherPoint [
	"a horizontal or vertical segment"

	| origin corner |
	origin := aPoint min: anotherPoint.
	corner := (aPoint max: anotherPoint) + 2.
	^ BlElement new
		  background: Color white;
		  position: origin - 1;
		  extent: corner - origin;
		  yourself
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> linksFrom: aModulator to: aModulated [
	"down from the modulator, across, down into the modulated operator"

	| from to middle |
	from := (self centerOf: aModulator) x @ ((self originOf: aModulator) y + self class boxSize).
	to := (self centerOf: aModulated) x @ (self originOf: aModulated) y.
	middle := from y + (self class gap / 2).
	^ {
		  (self lineFrom: from to: from x @ middle).
		  (self lineFrom: from x @ middle to: to x @ middle).
		  (self lineFrom: to x @ middle to: to) }
]

{ #category : 'accessing' }
PhTX81ZAlgorithmChart >> onClick: aBlock [

	onClick := aBlock
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> originOf: anOperator [

	| step rows |
	step := self class boxSize + self class gap.
	rows := 4.
	^ (self class gap + ((columns at: anOperator) * step)) @ (self class gap + ((rows - 1 - (algorithm levelOf: anOperator)) * step))
]

{ #category : 'private - layout' }
PhTX81ZAlgorithmChart >> outputLinks [
	"each carrier down to one output bar"

	| bottom xs |
	bottom := self class gap + (4 * (self class boxSize + self class gap)) - (self class gap / 2).
	xs := algorithm carriers collect: [ :each | (self centerOf: each) x ].
	^ (algorithm carriers collect: [ :each |
		   self lineFrom: (self centerOf: each) x @ ((self originOf: each) y + self class boxSize) to: (self centerOf: each) x @ bottom ])
	  , { (self lineFrom: xs min @ bottom to: xs max @ bottom) }
]

{ #category : 'private' }
PhTX81ZAlgorithmChart >> rebuild [

	self computeColumns.
	self removeChildren.
	algorithm modulations do: [ :each | self addChildren: (self linksFrom: each key to: each value) ].
	self addChildren: self outputLinks.
	self addChildren: (algorithm operators collect: [ :each | self boxFor: each ])
]
