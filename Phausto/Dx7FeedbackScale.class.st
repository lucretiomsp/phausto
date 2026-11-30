"
# DX7 feedback scaling (dx.fdbkscalef, dx.fdbkscalef2)

Turns the DX7 feedback setting (0-7) into the gain of the operator feedback loop. 0 turns the feedback off. Algorithms 4, 6 and 32 use dx.fdbkscalef2, which is weaker.

```language=Pharo
Dx7FeedbackScale new feedback: 5.
(Dx7FeedbackScale forAlgorithm: 4) feedback: 5.
```

"
Class {
	#name : 'Dx7FeedbackScale',
	#superclass : 'UnitGenerator',
	#instVars : [
		'feedback',
		'algorithm'
	],
	#category : 'Phausto-Dx7',
	#package : 'Phausto',
	#tag : 'Dx7'
}

{ #category : 'instance creation' }
Dx7FeedbackScale class >> forAlgorithm: anInteger [

	^ self new algorithm: anInteger
]

{ #category : 'accessing' }
Dx7FeedbackScale >> algorithm [

	^ algorithm
]

{ #category : 'initialization' }
Dx7FeedbackScale >> algorithm: anInteger [
	"algorithms 4, 6 and 32 feed back through two operators and use the weaker dx.fdbkscalef2"

	algorithm := anInteger.
	processExpression := (#( 4 6 32 ) includes: anInteger)
		                     ifTrue: [ 'process = dx.fdbkscalef2;' ]
		                     ifFalse: [ 'process = dx.fdbkscalef;' ]
]

{ #category : 'converting' }
Dx7FeedbackScale >> asBox [

	^ self feedback asBox connectTo: self code asBox
]

{ #category : 'accessing' }
Dx7FeedbackScale >> feedback [

	^ feedback
]

{ #category : 'accessing' }
Dx7FeedbackScale >> feedback: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]

{ #category : 'initialization' }
Dx7FeedbackScale >> initialize [

	super initialize.
	feedback := PhHSlider new label: self label , 'Feedback' values: #( 0 0 7 1 ).
	self algorithm: 1
]
