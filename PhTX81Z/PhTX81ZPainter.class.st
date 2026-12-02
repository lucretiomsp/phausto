"
I am a small Facade over an Alexandrie canvas (`AeCanvas`), with the few primitives the TX81Z widgets paint with: filled and stroked shapes, linear and radial gradients, rotation, and text with letter-spacing (the CSS of the web panel spaces its capitals; Bloc text cannot).

Coordinates are the local coordinates of the element being drawn. Gradient stops are associations offset -> colour.

```
painter fillRoundedRect: (0 @ 0 extent: 40 @ 34) radius: 2 linear: { 0 -> Color gray. 1 -> Color black } from: 0 @ 0 to: 0 @ 34.
painter text: 'MASTER' at: 8 @ 14 size: 11 spacing: 2 color: PhTX81ZTheme print.
```
"
Class {
	#name : 'PhTX81ZPainter',
	#superclass : 'Object',
	#instVars : [
		'canvas'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'instance creation' }
PhTX81ZPainter class >> on: anAeCanvas [

	^ self new setCanvas: anAeCanvas
]

{ #category : 'fonts' }
PhTX81ZPainter >> faceFamily: aFamilyName weight: anAeFontWeight slant: anAeFontSlant stretch: anAeFontStretch [
	"the closest face installed: the stretch asked then a normal one, the weight asked then bold then normal, the slant asked then upright; else the default face"

	| manager |
	manager := PhTX81ZTheme fontManager.
	{ anAeFontSlant. AeFontSlant normal } do: [ :slant |
		{ anAeFontWeight. AeFontWeight bold. AeFontWeight normal } do: [ :weight |
			{ anAeFontStretch. AeFontStretch normal } do: [ :stretch |
				(manager
					 detectFamilyName: aFamilyName
					 slant: slant
					 weight: weight
					 stretch: stretch
					 ifNone: [ nil ]) ifNotNil: [ :face | ^ face ] ] ] ].
	^ manager defaultFace
]

{ #category : 'filling' }
PhTX81ZPainter >> fill: aPathBlock color: aColor [

	self fill: aPathBlock source: [ canvas setSourceColor: aColor ]
]

{ #category : 'filling' }
PhTX81ZPainter >> fill: aPathBlock linear: aCollectionOfStops from: aPoint to: anotherPoint [

	self fill: aPathBlock source: [ canvas setSourceLinearPatternStops: aCollectionOfStops start: aPoint end: anotherPoint ]
]

{ #category : 'filling' }
PhTX81ZPainter >> fill: aPathBlock radial: aCollectionOfStops center: aPoint innerRadius: anInnerRadius outerRadius: anOuterRadius [

	self fill: aPathBlock source: [
		canvas
			setSourceRadialPatternStops: aCollectionOfStops
			innerCenter: aPoint
			innerRadius: anInnerRadius
			outerCenter: aPoint
			outerRadius: anOuterRadius ]
]

{ #category : 'filling' }
PhTX81ZPainter >> fill: aPathBlock source: aSourceBlock [
	"aPathBlock receives the cairo context and builds the path"

	canvas
		pathFactory: aPathBlock;
		setBackgroundWith: aSourceBlock;
		setBorderOff;
		drawFigure
]

{ #category : 'filling' }
PhTX81ZPainter >> fillCircle: aPoint radius: aNumber color: aColor [

	self fill: [ :cairo | cairo circleCenter: aPoint radius: aNumber ] color: aColor
]

{ #category : 'filling' }
PhTX81ZPainter >> fillPolygon: aCollectionOfPoints color: aColor [

	self fill: [ :cairo | self polygon: aCollectionOfPoints on: cairo ] color: aColor
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRect: aRectangle color: aColor [

	self fill: [ :cairo | cairo rectangle: aRectangle ] color: aColor
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRect: aRectangle linear: aCollectionOfStops from: aPoint to: anotherPoint [

	self fill: [ :cairo | cairo rectangle: aRectangle ] linear: aCollectionOfStops from: aPoint to: anotherPoint
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRoundedRect: aRectangle radius: aNumber color: aColor [

	self fill: [ :cairo | self roundedRect: aRectangle radius: aNumber on: cairo ] color: aColor
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRoundedRect: aRectangle radius: aNumber linear: aCollectionOfStops from: aPoint to: anotherPoint [

	self fill: [ :cairo | self roundedRect: aRectangle radius: aNumber on: cairo ] linear: aCollectionOfStops from: aPoint to: anotherPoint
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRoundedRect: aRectangle top: aTopRadius bottom: aBottomRadius color: aColor [

	self fill: [ :cairo | self roundedRect: aRectangle top: aTopRadius bottom: aBottomRadius on: cairo ] color: aColor
]

{ #category : 'filling' }
PhTX81ZPainter >> fillRoundedRect: aRectangle top: aTopRadius bottom: aBottomRadius linear: aCollectionOfStops from: aPoint to: anotherPoint [

	self
		fill: [ :cairo | self roundedRect: aRectangle top: aTopRadius bottom: aBottomRadius on: cairo ]
		linear: aCollectionOfStops
		from: aPoint
		to: anotherPoint
]

{ #category : 'filling' }
PhTX81ZPainter >> fillSvgPath: aString from: anOrigin color: aColor [
	"SVG path data (M, L, H, V, C, Q, A, Z... absolute or relative), with anOrigin of its coordinates at my origin"

	canvas restoreContextAfter: [
		canvas pathTranslate: anOrigin negated.
		self
			fill: [ :cairo | (BlSvgPathParser on: aString readStream handler: (BASvgPathDrawHandler on: cairo)) readUpToEnd ]
			color: aColor ]
]

{ #category : 'effects' }
PhTX81ZPainter >> innerShadowIn: aRectangle radius: aNumber depth: aDepth alpha: anAlpha [
	"an inset shadow from the top edge, as the CSS 'inset 0 Npx ...' shadows of the recesses"

	self
		fillRoundedRect: aRectangle
		radius: aNumber
		linear: {
				(0 -> (Color black alpha: anAlpha)).
				((aDepth / aRectangle height min: 1) -> (Color black alpha: 0)) }
		from: aRectangle topLeft
		to: aRectangle bottomLeft
]

{ #category : 'private - paths' }
PhTX81ZPainter >> polygon: aCollectionOfPoints on: aCairoContext [

	aCairoContext moveTo: aCollectionOfPoints first.
	aCollectionOfPoints allButFirstDo: [ :each | aCairoContext lineTo: each ].
	aCairoContext closePath
]

{ #category : 'private - paths' }
PhTX81ZPainter >> polyline: aCollectionOfPoints on: aCairoContext [

	aCairoContext moveTo: aCollectionOfPoints first.
	aCollectionOfPoints allButFirstDo: [ :each | aCairoContext lineTo: each ]
]

{ #category : 'effects' }
PhTX81ZPainter >> recess: aRectangle radius: aNumber color: aColor [
	"a hole in the panel: the light lower edge, the fill, and the inset shadow"

	self fillRoundedRect: (aRectangle translateBy: 0 @ 1) radius: aNumber color: PhTX81ZTheme edge.
	self fillRoundedRect: aRectangle radius: aNumber color: aColor.
	self innerShadowIn: aRectangle radius: aNumber depth: 4 alpha: 0.6
]

{ #category : 'transformations' }
PhTX81ZPainter >> rotateBy: aNumberOfDegrees about: aPoint during: aBlock [

	canvas restoreContextAfter: [
		canvas pathRotateByRadians: aNumberOfDegrees degreesToRadians about: aPoint.
		aBlock value ]
]

{ #category : 'private - paths' }
PhTX81ZPainter >> roundedRect: aRectangle radius: aNumber on: aCairoContext [

	self roundedRect: aRectangle top: aNumber bottom: aNumber on: aCairoContext
]

{ #category : 'private - paths' }
PhTX81ZPainter >> roundedRect: aRectangle top: aTopRadius bottom: aBottomRadius on: aCairoContext [

	aCairoContext
		roundedRectangleLeft: aRectangle left
		top: aRectangle top
		right: aRectangle right
		bottom: aRectangle bottom
		tl: aTopRadius
		tr: aTopRadius
		br: aBottomRadius
		bl: aBottomRadius
]

{ #category : 'private' }
PhTX81ZPainter >> setCanvas: anAeCanvas [

	canvas := anAeCanvas
]

{ #category : 'effects' }
PhTX81ZPainter >> shadowUnder: aRectangle radius: aNumber offset: anOffset blur: aBlur alpha: anAlpha [
	"a soft drop shadow: a few widening layers, the CSS 'box-shadow: 0 Npx Mpx' of the knobs, caps and keys"

	| layers |
	layers := (aBlur max: 1) ceiling.
	1 to: layers do: [ :i |
		self
			fillRoundedRect: ((aRectangle translateBy: 0 @ anOffset) expandBy: i - 1)
			radius: aNumber + i - 1
			color: (Color black alpha: anAlpha / layers) ]
]

{ #category : 'stroking' }
PhTX81ZPainter >> stroke: aPathBlock color: aColor width: aWidth [

	self stroke: aPathBlock color: aColor width: aWidth dashes: nil
]

{ #category : 'stroking' }
PhTX81ZPainter >> stroke: aPathBlock color: aColor width: aWidth dashes: anArrayOrNil [

	canvas
		pathFactory: aPathBlock;
		setBackgroundOff;
		setBorderBlock: [
			canvas
				setSourceColor: aColor;
				setBorderWidth: aWidth;
				"the dash pattern stays on the cairo context: always set it, empty for a solid line"
				setDashes: (anArrayOrNil ifNil: [ #(  ) ]) offset: 0 ];
		setOutskirtsCentered;
		drawFigure
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokeLine: aPoint to: anotherPoint color: aColor width: aWidth [

	self
		stroke: [ :cairo |
			cairo
				moveTo: aPoint;
				lineTo: anotherPoint ]
		color: aColor
		width: aWidth
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokePolygon: aCollectionOfPoints color: aColor width: aWidth [

	self stroke: [ :cairo | self polygon: aCollectionOfPoints on: cairo ] color: aColor width: aWidth
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokePolyline: aCollectionOfPoints color: aColor width: aWidth [

	self strokePolyline: aCollectionOfPoints color: aColor width: aWidth dashes: nil
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokePolyline: aCollectionOfPoints color: aColor width: aWidth dashes: anArrayOrNil [

	self stroke: [ :cairo | self polyline: aCollectionOfPoints on: cairo ] color: aColor width: aWidth dashes: anArrayOrNil
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokeRect: aRectangle color: aColor width: aWidth [

	self stroke: [ :cairo | cairo rectangle: aRectangle ] color: aColor width: aWidth
]

{ #category : 'stroking' }
PhTX81ZPainter >> strokeRoundedRect: aRectangle radius: aNumber color: aColor width: aWidth [

	self stroke: [ :cairo | self roundedRect: aRectangle radius: aNumber on: cairo ] color: aColor width: aWidth
]

{ #category : 'text' }
PhTX81ZPainter >> text: aString at: aBaselinePoint font: aFace size: aSize spacing: aSpacing color: aColor [
	"draw aString from aBaselinePoint, character by character so that aSpacing goes between them; answer its width"

	| font x |
	font := canvas scaledFontForFace: aFace size: aSize.
	x := aBaselinePoint x.
	canvas restoreContextAfter: [
		canvas setSourceColor: aColor.
		aString do: [ :each |
			| glyphs |
			glyphs := font glyphArrayForString: each asString.
			canvas restoreContextAfter: [
				canvas pathTranslate: x @ aBaselinePoint y.
				canvas drawGlyphs: glyphs font: font ].
			x := x + (font textExtentsOf: each asString) advanceX + aSpacing ] ].
	^ x - aBaselinePoint x - (aString isEmpty ifTrue: [ 0 ] ifFalse: [ aSpacing ])
]

{ #category : 'text' }
PhTX81ZPainter >> text: aString at: aBaselinePoint size: aSize spacing: aSpacing color: aColor [
	"a label in the panel's condensed bold face; answers its width"

	^ self
		  text: aString
		  at: aBaselinePoint
		  font: (self faceFamily: PhTX81ZTheme labelFamily weight: AeFontWeight bold slant: AeFontSlant normal stretch: AeFontStretch condensed)
		  size: aSize
		  spacing: aSpacing
		  color: aColor
]

{ #category : 'text' }
PhTX81ZPainter >> text: aString centeredAt: aCenterX baseline: aBaseline size: aSize spacing: aSpacing color: aColor [

	| width |
	width := self widthOf: aString size: aSize spacing: aSpacing.
	^ self text: aString at: aCenterX - (width / 2) @ aBaseline size: aSize spacing: aSpacing color: aColor
]

{ #category : 'text' }
PhTX81ZPainter >> text: aString rightAt: aRightX baseline: aBaseline size: aSize spacing: aSpacing color: aColor [

	| width |
	width := self widthOf: aString size: aSize spacing: aSpacing.
	^ self text: aString at: aRightX - width @ aBaseline size: aSize spacing: aSpacing color: aColor
]

{ #category : 'transformations' }
PhTX81ZPainter >> translateTo: aPoint scale: aNumber during: aBlock [
	"draw what aBlock draws moved to aPoint and scaled by aNumber"

	canvas restoreContextAfter: [
		canvas
			pathTranslate: aPoint;
			pathScale: aNumber asPoint.
		aBlock value ]
]

{ #category : 'text' }
PhTX81ZPainter >> widthOf: aString font: aFace size: aSize spacing: aSpacing [

	| font |
	aString isEmpty ifTrue: [ ^ 0 ].
	font := canvas scaledFontForFace: aFace size: aSize.
	^ (aString inject: 0 into: [ :sum :each | sum + (font textExtentsOf: each asString) advanceX ]) + (aSpacing * (aString size - 1))
]

{ #category : 'text' }
PhTX81ZPainter >> widthOf: aString size: aSize spacing: aSpacing [

	^ self
		  widthOf: aString
		  font: (self faceFamily: PhTX81ZTheme labelFamily weight: AeFontWeight bold slant: AeFontSlant normal stretch: AeFontStretch condensed)
		  size: aSize
		  spacing: aSpacing
]
