"
I am an element of the TX81Z panel that paints itself (Template Method): Bloc draws my geometry, then calls `paintOn:` with a `PhTX81ZPainter` on the same canvas, in my local coordinates. A change of state sends `invalidate`.
"
Class {
	#name : 'PhTX81ZWidget',
	#superclass : 'BlElement',
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'testing' }
PhTX81ZWidget class >> isAbstract [

	^ self == PhTX81ZWidget
]

{ #category : 'drawing' }
PhTX81ZWidget >> aeDrawGeometryOn: aeCanvas [

	super aeDrawGeometryOn: aeCanvas.
	self paintOn: (PhTX81ZPainter on: aeCanvas)
]

{ #category : 'painting' }
PhTX81ZWidget >> paintLabel: aString centeredAt: aCenterX baseline: aBaseline on: aPainter [
	"the label under a control (index.js .control-label: 10px, letter-spacing 1px)"

	aPainter
		text: aString
		centeredAt: aCenterX
		baseline: aBaseline
		size: 10
		spacing: 1
		color: PhTX81ZTheme print
]

{ #category : 'painting' }
PhTX81ZWidget >> paintOn: aPainter [
	"my look, in local coordinates"
]
