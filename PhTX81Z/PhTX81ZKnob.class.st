"
I am the rotary knob of the TX81Z panel (controls.js Knob and the .knob CSS of index.js): a printed scale (one tick per position for a stepped control of up to 10 steps, else 11), a knurled skirt and a pointer that turn with the value, the light on the skirt and the highlight on the cap that do not, and my label underneath. A full turn takes 200 pixels of dragging.

I am 50 x 64: a 50 x 50 area, then the label.
"
Class {
	#name : 'PhTX81ZKnob',
	#superclass : 'PhTX81ZControl',
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZKnob class >> size [

	^ 50 @ 64
]

{ #category : 'accessing' }
PhTX81ZKnob >> angle [
	"in degrees, 0 pointing up"

	^ -135 + (270 * self normalised)
]

{ #category : 'accessing' }
PhTX81ZKnob >> center [

	^ 25 @ 25
]

{ #category : 'accessing' }
PhTX81ZKnob >> dragScale [

	^ 1 / 200
]

{ #category : 'initialization' }
PhTX81ZKnob >> initializeLook [

	self extent: self class size
]

{ #category : 'accessing' }
PhTX81ZKnob >> numberOfTicks [

	| steps |
	steps := spec isStepped
		         ifTrue: [ ((spec maxValue - spec minValue) / spec step) rounded ]
		         ifFalse: [ 0 ].
	^ (steps > 0 and: [ steps <= 10 ])
		  ifTrue: [ steps + 1 ]
		  ifFalse: [ 11 ]
]

{ #category : 'painting' }
PhTX81ZKnob >> paintCapOn: aPainter [
	"radial-gradient(circle at 40% 30%, #4b4642, #24211f 55%, #161412) on the 26 pixel cap"

	| focus |
	focus := 12 + (26 * 0.4) @ (12 + (26 * 0.3)).
	aPainter
		fill: [ :cairo | cairo circleCenter: self center radius: 13 ]
		radial: {
				(0 -> (PhTX81ZTheme hex: '4b4642')).
				(0.55 -> (PhTX81ZTheme hex: '24211f')).
				(1 -> (PhTX81ZTheme hex: '161412')) }
		center: focus
		innerRadius: 0
		outerRadius: (focus distanceTo: 38 @ 38).
	aPainter
		stroke: [ :cairo |
			cairo
				arcCenter: self center
				radius: 12.5
				startAngle: 200 degreesToRadians
				endAngle: 340 degreesToRadians ]
		color: (Color white alpha: 0.12)
		width: 1
]

{ #category : 'painting' }
PhTX81ZKnob >> paintGripOn: aPainter [
	"repeating-conic-gradient(#2a2725 0 6deg, #171513 6deg 12deg), turning with the knob"

	aPainter fillCircle: self center radius: 16 color: (PhTX81ZTheme hex: '171513').
	aPainter
		fill: [ :cairo |
			0 to: 29 do: [ :sector |
				| start |
				start := (sector * 12 - 90 + self angle) degreesToRadians.
				cairo
					circleSectorCenter: self center
					from: start
					to: start + 6 degreesToRadians
					radius: 16 ] ]
		color: (PhTX81ZTheme hex: '2a2725').
	aPainter
		fill: [ :cairo | cairo circleCenter: self center radius: 16 ]
		linear: {
				(0 -> (Color white alpha: 0.1)).
				(0.45 -> (Color white alpha: 0)).
				(1 -> (Color black alpha: 0.3)) }
		from: 25 @ 9
		to: 25 @ 41
]

{ #category : 'painting' }
PhTX81ZKnob >> paintOn: aPainter [

	self paintScaleOn: aPainter.
	"box-shadow: 0 3px 4px rgba(0,0,0,0.7), 0 0 0 1px #0c0b0a"
	1 to: 4 do: [ :i | aPainter fillCircle: self center + (0 @ 3) radius: 15 + i color: (Color black alpha: 0.7 / 4) ].
	aPainter fillCircle: self center radius: 17 color: (PhTX81ZTheme hex: '0c0b0a').
	self paintGripOn: aPainter.
	self paintCapOn: aPainter.
	self paintPointerOn: aPainter.
	self paintLabel: spec panelLabel centeredAt: 25 baseline: 61 on: aPainter
]

{ #category : 'painting' }
PhTX81ZKnob >> paintPointerOn: aPainter [

	aPainter rotateBy: self angle about: self center during: [ aPainter fillRoundedRect: (24 @ 14 corner: 26 @ 23) radius: 1 color: PhTX81ZTheme print ]
]

{ #category : 'painting' }
PhTX81ZKnob >> paintScaleOn: aPainter [
	"the svg viewBox -30 -30 60 60 drawn in 50 pixels: ticks from radius 21.5 to 25, 27 at the ends"

	| ticks scale |
	ticks := self numberOfTicks.
	scale := 50 / 60.
	0 to: ticks - 1 do: [ :i |
		| angle outer |
		angle := (-135 + (270 * i / (ticks - 1))) degreesToRadians.
		outer := (i = 0 or: [ i = (ticks - 1) ])
			         ifTrue: [ 27 ]
			         ifFalse: [ 25 ].
		aPainter
			strokeLine: self center + ((angle sin @ angle cos negated) * 21.5 * scale)
			to: self center + ((angle sin @ angle cos negated) * outer * scale)
			color: PhTX81ZTheme printDim
			width: 1.3 * scale ]
]
