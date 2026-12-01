"
I am the small screen of an operator strip (index.js updateEnvelopeDisplay): a sketch of the operator's envelope with the timings of the patch, time on a compressed scale so that fast and slow envelopes both read. Attack (linear), decay 1 to its level, decay 2 while the key is held (0.6 s), then the release.

```
PhTX81ZEnvelopeDisplay pointsForAttackRate: 31 decayRate1: 9 decayLevel: 0 decayRate2: 0 releaseRate: 8.
```
"
Class {
	#name : 'PhTX81ZEnvelopeDisplay',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'points'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'computing' }
PhTX81ZEnvelopeDisplay class >> decaySlope: aRate [
	"dB per second: 24 dB in 2 ^ (5.5 - rate / 2) seconds, none at rate 0"

	^ aRate > 0
		  ifTrue: [ 24 / (2 raisedTo: 5.5 - (aRate * 0.5)) ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
PhTX81ZEnvelopeDisplay class >> extent [

	^ 96 @ 46
]

{ #category : 'computing' }
PhTX81ZEnvelopeDisplay class >> pointsForAttackRate: anAttackRate decayRate1: aDecayRate1 decayLevel: aDecayLevel decayRate2: aDecayRate2 releaseRate: aReleaseRate [

	| floorDB top bottom timeToX dBToY attackTime decayLevelDB decay1Slope decay1Time decay2Slope releaseSlope x result sustainLevel releaseStartDB |
	floorDB := -60.
	top := 5.
	bottom := self extent y - 4.
	timeToX := [ :seconds | 30 min: 9 * (1 + (seconds * 3) log: 2) ].
	dBToY := [ :dB | top + (bottom - top * ((dB / floorDB max: 0) min: 1)) ].
	attackTime := anAttackRate > 0
		              ifTrue: [ 2 raisedTo: 3.5 - (anAttackRate * 0.5) ]
		              ifFalse: [ Float infinity ].
	decayLevelDB := aDecayLevel > 0
		                ifTrue: [ -3 * (15 - aDecayLevel) ]
		                ifFalse: [ floorDB ].
	decay1Slope := self decaySlope: aDecayRate1.
	decay1Time := decay1Slope > 0
		              ifTrue: [ decayLevelDB negated / decay1Slope ]
		              ifFalse: [ Float infinity ].
	decay2Slope := self decaySlope: aDecayRate2.
	releaseSlope := self decaySlope: 1 + (aReleaseRate * 2).
	x := 2.
	result := OrderedCollection with: x @ bottom.
	attackTime isInfinite ifTrue: [
		result add: self extent x - 2 @ bottom.
		^ result asArray ].
	x := x + (timeToX value: attackTime).
	result add: x @ top.
	sustainLevel := decay1Time isInfinite
		                ifTrue: [ 0 ]
		                ifFalse: [ decayLevelDB ].
	x := x + (timeToX value: decay1Time) min: self extent x - 32.
	result add: x @ (dBToY value: sustainLevel).
	releaseStartDB := floorDB max: sustainLevel - (decay2Slope * 0.6).
	x := self extent x - 30.
	result add: x @ (dBToY value: releaseStartDB).
	result add: x + (timeToX value: releaseStartDB - floorDB / releaseSlope) @ bottom.
	^ result asArray
]

{ #category : 'accessing' }
PhTX81ZEnvelopeDisplay >> attackRate: anAttackRate decayRate1: aDecayRate1 decayLevel: aDecayLevel decayRate2: aDecayRate2 releaseRate: aReleaseRate [

	points := self class
		          pointsForAttackRate: anAttackRate
		          decayRate1: aDecayRate1
		          decayLevel: aDecayLevel
		          decayRate2: aDecayRate2
		          releaseRate: aReleaseRate.
	self invalidate
]

{ #category : 'initialization' }
PhTX81ZEnvelopeDisplay >> initialize [

	super initialize.
	self extent: self class extent.
	points := #()
]

{ #category : 'painting' }
PhTX81ZEnvelopeDisplay >> paintOn: aPainter [

	| screen |
	screen := 0 @ 0 extent: self class extent - (0 @ 1).
	aPainter fillRoundedRect: (screen translateBy: 0 @ 1) radius: 3 color: PhTX81ZTheme edge.
	aPainter fillRoundedRect: screen radius: 3 color: PhTX81ZTheme screen.
	aPainter innerShadowIn: screen radius: 3 depth: 3 alpha: 1.
	points size > 1 ifTrue: [ aPainter strokePolyline: points color: PhTX81ZTheme trace width: 1.5 ]
]

{ #category : 'accessing' }
PhTX81ZEnvelopeDisplay >> points [

	^ points
]
