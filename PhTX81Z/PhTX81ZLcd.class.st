"
I am the 16 x 2 character dot-matrix LCD of the TX81Z (lcd.js), like the backlit HD44780 display of the hardware: 5 x 8 dots per character, rows 0-6 for the glyph and row 7 for the underline cursor. Character codes 0-7 are user-definable glyphs (the HD44780's CGRAM): the panel draws its bar graphs and waveform pictures with them.

I am a device: I show what I am told (`setText:line2:`, `setCustomGlyph:rows:`, `cursor:`). What to show is the panel's business.

```
| lcd |
lcd := PhTX81ZLcd new.
lcd setText: 'C15  LatelyBass' line2: 'ALG 2    VOL-6dB'.
lcd glyphFor: $A.
```
"
Class {
	#name : 'PhTX81ZLcd',
	#superclass : 'PhTX81ZWidget',
	#instVars : [
		'lines',
		'customGlyphs',
		'cursor',
		'cursorVisible',
		'blink'
	],
	#classInstVars : [
		'font'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZLcd class >> columns [

	^ 16
]

{ #category : 'accessing' }
PhTX81ZLcd class >> dotPitch [
	"as the web panel creates it"

	^ 3.1
]

{ #category : 'accessing' }
PhTX81ZLcd class >> extent [

	| pitch |
	pitch := self dotPitch.
	^ (2 * self margin + (self columns * 5 * pitch) + (self columns - 1 * pitch))
	  @ (2 * self margin + (self rows * 8 * pitch) + (self rows - 1 * 2 * pitch))
]

{ #category : 'font' }
PhTX81ZLcd class >> font [
	"character -> its 8 rows"

	^ font ifNil: [
		  font := Dictionary new.
		  self fontData pairsDo: [ :code :rows | font at: (Character value: code) put: rows ].
		  font ]
]

{ #category : 'font' }
PhTX81ZLcd class >> fontData [
	"lcd.js: character code, then the 8 rows of the glyph (5 dots each, top row first, row 7 empty for the cursor)"

	^ #( 32 #( 0 0 0 0 0 0 0 0 )
	     33 #( 4 4 4 4 0 0 4 0 )
	     34 #( 10 10 10 0 0 0 0 0 )
	     35 #( 10 10 31 10 31 10 10 0 )
	     36 #( 4 15 20 14 5 30 4 0 )
	     37 #( 24 25 2 4 8 19 3 0 )
	     38 #( 12 18 20 8 21 18 13 0 )
	     39 #( 12 4 8 0 0 0 0 0 )
	     40 #( 2 4 8 8 8 4 2 0 )
	     41 #( 8 4 2 2 2 4 8 0 )
	     42 #( 0 4 21 14 21 4 0 0 )
	     43 #( 0 4 4 31 4 4 0 0 )
	     44 #( 0 0 0 0 12 4 8 0 )
	     45 #( 0 0 0 31 0 0 0 0 )
	     46 #( 0 0 0 0 0 12 12 0 )
	     47 #( 0 1 2 4 8 16 0 0 )
	     48 #( 14 17 19 21 25 17 14 0 )
	     49 #( 4 12 4 4 4 4 14 0 )
	     50 #( 14 17 1 2 4 8 31 0 )
	     51 #( 31 2 4 2 1 17 14 0 )
	     52 #( 2 6 10 18 31 2 2 0 )
	     53 #( 31 16 30 1 1 17 14 0 )
	     54 #( 6 8 16 30 17 17 14 0 )
	     55 #( 31 1 2 4 8 8 8 0 )
	     56 #( 14 17 17 14 17 17 14 0 )
	     57 #( 14 17 17 15 1 2 12 0 )
	     58 #( 0 12 12 0 12 12 0 0 )
	     59 #( 0 12 12 0 12 4 8 0 )
	     60 #( 2 4 8 16 8 4 2 0 )
	     61 #( 0 0 31 0 31 0 0 0 )
	     62 #( 8 4 2 1 2 4 8 0 )
	     63 #( 14 17 1 2 4 0 4 0 )
	     64 #( 14 17 1 13 21 21 14 0 )
	     65 #( 14 17 17 17 31 17 17 0 )
	     66 #( 30 17 17 30 17 17 30 0 )
	     67 #( 14 17 16 16 16 17 14 0 )
	     68 #( 28 18 17 17 17 18 28 0 )
	     69 #( 31 16 16 30 16 16 31 0 )
	     70 #( 31 16 16 30 16 16 16 0 )
	     71 #( 14 17 16 23 17 17 15 0 )
	     72 #( 17 17 17 31 17 17 17 0 )
	     73 #( 14 4 4 4 4 4 14 0 )
	     74 #( 7 2 2 2 2 18 12 0 )
	     75 #( 17 18 20 24 20 18 17 0 )
	     76 #( 16 16 16 16 16 16 31 0 )
	     77 #( 17 27 21 21 17 17 17 0 )
	     78 #( 17 17 25 21 19 17 17 0 )
	     79 #( 14 17 17 17 17 17 14 0 )
	     80 #( 30 17 17 30 16 16 16 0 )
	     81 #( 14 17 17 17 21 18 13 0 )
	     82 #( 30 17 17 30 20 18 17 0 )
	     83 #( 15 16 16 14 1 1 30 0 )
	     84 #( 31 4 4 4 4 4 4 0 )
	     85 #( 17 17 17 17 17 17 14 0 )
	     86 #( 17 17 17 17 17 10 4 0 )
	     87 #( 17 17 17 21 21 21 10 0 )
	     88 #( 17 17 10 4 10 17 17 0 )
	     89 #( 17 17 17 10 4 4 4 0 )
	     90 #( 31 1 2 4 8 16 31 0 )
	     91 #( 14 8 8 8 8 8 14 0 )
	     92 #( 0 16 8 4 2 1 0 0 )
	     93 #( 14 2 2 2 2 2 14 0 )
	     94 #( 4 10 17 0 0 0 0 0 )
	     95 #( 0 0 0 0 0 0 31 0 )
	     96 #( 8 4 2 0 0 0 0 0 )
	     97 #( 0 0 14 1 15 17 15 0 )
	     98 #( 16 16 22 25 17 17 30 0 )
	     99 #( 0 0 14 16 16 17 14 0 )
	     100 #( 1 1 13 19 17 17 15 0 )
	     101 #( 0 0 14 17 31 16 14 0 )
	     102 #( 6 9 8 28 8 8 8 0 )
	     103 #( 0 15 17 17 15 1 14 0 )
	     104 #( 16 16 22 25 17 17 17 0 )
	     105 #( 4 0 12 4 4 4 14 0 )
	     106 #( 2 0 6 2 2 18 12 0 )
	     107 #( 16 16 18 20 24 20 18 0 )
	     108 #( 12 4 4 4 4 4 14 0 )
	     109 #( 0 0 26 21 21 17 17 0 )
	     110 #( 0 0 22 25 17 17 17 0 )
	     111 #( 0 0 14 17 17 17 14 0 )
	     112 #( 0 0 30 17 30 16 16 0 )
	     113 #( 0 0 13 19 15 1 1 0 )
	     114 #( 0 0 22 25 16 16 16 0 )
	     115 #( 0 0 14 16 14 1 30 0 )
	     116 #( 8 8 28 8 8 9 6 0 )
	     117 #( 0 0 17 17 17 19 13 0 )
	     118 #( 0 0 17 17 17 10 4 0 )
	     119 #( 0 0 17 17 21 21 10 0 )
	     120 #( 0 0 17 10 4 10 17 0 )
	     121 #( 0 0 17 17 15 1 14 0 )
	     122 #( 0 0 31 2 4 8 31 0 )
	     123 #( 2 4 4 8 4 4 2 0 )
	     124 #( 4 4 4 4 4 4 4 0 )
	     125 #( 8 4 4 2 4 4 8 0 )
	     126 #( 0 0 0 13 18 0 0 0 ) )
]

{ #category : 'testing' }
PhTX81ZLcd class >> isDisplayable: aCharacter [

	^ self font includesKey: aCharacter
]

{ #category : 'accessing' }
PhTX81ZLcd class >> margin [

	^ self dotPitch * 3
]

{ #category : 'class initialization' }
PhTX81ZLcd class >> reset [

	font := nil
]

{ #category : 'accessing' }
PhTX81ZLcd class >> rows [

	^ 2
]

{ #category : 'accessing' }
PhTX81ZLcd >> cursor [
	"row @ column of the underline cursor, nil if hidden"

	^ cursor
]

{ #category : 'accessing' }
PhTX81ZLcd >> cursor: aPointOrNil [
	"show a blinking underline cursor at row @ column (from 0), or hide it with nil"

	blink ifNotNil: [ blink stop. blink := nil ].
	cursor := aPointOrNil.
	cursorVisible := cursor notNil.
	(cursor notNil and: [ self isAttachedToSceneGraph ]) ifTrue: [
		blink := BlRepeatedTaskAction new
			         delay: 450 milliSeconds;
			         action: [
				         cursorVisible := cursorVisible not.
				         self invalidate ];
			         yourself.
		self enqueueTask: blink ].
	self invalidate
]

{ #category : 'accessing' }
PhTX81ZLcd >> dotsAtRow: aRow column: aColumn [
	"the 8 rows of dots of one character cell, cursor included"

	| rows |
	rows := (self glyphFor: ((lines at: aRow + 1) at: aColumn + 1)) copy.
	(cursorVisible and: [ cursor = (aRow @ aColumn) ]) ifTrue: [ rows at: 8 put: 2r11111 ].
	^ rows
]

{ #category : 'accessing' }
PhTX81ZLcd >> glyphFor: aCharacter [

	aCharacter asInteger < 8 ifTrue: [ ^ customGlyphs at: aCharacter asInteger + 1 ].
	^ self class font at: aCharacter ifAbsent: [ self class font at: $? ]
]

{ #category : 'initialization' }
PhTX81ZLcd >> initialize [

	super initialize.
	lines := Array new: self class rows withAll: (String new: self class columns withAll: $ ).
	customGlyphs := (1 to: 8) collect: [ :each | Array new: 8 withAll: 0 ].
	cursorVisible := false.
	self extent: self class extent
]

{ #category : 'accessing' }
PhTX81ZLcd >> line1 [

	^ lines first
]

{ #category : 'accessing' }
PhTX81ZLcd >> line2 [

	^ lines second
]

{ #category : 'accessing' }
PhTX81ZLcd >> lines [

	^ lines
]

{ #category : 'painting' }
PhTX81ZLcd >> paintDots: aCollectionOfPoints size: aSize offset: anOffset color: aColor alpha: anAlpha on: aPainter [
	"one path for all of them"

	aCollectionOfPoints isEmpty ifTrue: [ ^ self ].
	aPainter
		fill: [ :cairo | aCollectionOfPoints do: [ :each | cairo rectangle: (each + anOffset extent: aSize @ aSize) ] ]
		color: (aColor alpha: anAlpha)
]

{ #category : 'painting' }
PhTX81ZLcd >> paintOn: aPainter [
	"the backlight, brightest in the middle; the unlit dots just visible; the lit ones casting a faint shadow down and to the right"

	| extent pitch size unlit lit |
	extent := self class extent.
	pitch := self class dotPitch.
	size := pitch * 0.86.
	aPainter
		fill: [ :cairo | cairo rectangle: (0 @ 0 extent: extent) ]
		radial: {
				(0 -> PhTX81ZTheme lcdLight).
				(1 -> PhTX81ZTheme lcdDark) }
		center: extent / 2
		innerRadius: 10
		outerRadius: extent x * 0.6.
	unlit := OrderedCollection new.
	lit := OrderedCollection new.
	0 to: self class rows - 1 do: [ :row |
		0 to: self class columns - 1 do: [ :column |
			| rows origin |
			rows := self dotsAtRow: row column: column.
			origin := self class margin + (column * (5 * pitch + pitch)) @ (self class margin + (row * (8 * pitch + (2 * pitch)))).
			rows withIndexDo: [ :bits :y |
				0 to: 4 do: [ :x |
					((bits bitShift: x - 4) bitAnd: 1) = 1
						ifTrue: [ lit add: origin + (x * pitch @ (y - 1 * pitch)) ]
						ifFalse: [ unlit add: origin + (x * pitch @ (y - 1 * pitch)) ] ] ] ] ].
	self paintDots: unlit size: size offset: 0 @ 0 color: (Color r: 70 g: 95 b: 10 range: 255) alpha: 0.13 on: aPainter.
	self paintDots: lit size: size offset: 0.7 @ 0.8 color: (Color r: 40 g: 60 b: 0 range: 255) alpha: 0.22 on: aPainter.
	self paintDots: lit size: size offset: 0 @ 0 color: PhTX81ZTheme lcdInk alpha: 1 on: aPainter.
	self paintVignette: extent on: aPainter
]

{ #category : 'painting' }
PhTX81ZLcd >> paintVignette: anExtent on: aPainter [
	"box-shadow: inset 0 0 8px rgba(0, 0, 0, 0.5)"

	| shade clear |
	shade := Color black alpha: 0.35.
	clear := Color black alpha: 0.
	aPainter fillRect: (0 @ 0 extent: anExtent x @ 8) linear: { 0 -> shade. 1 -> clear } from: 0 @ 0 to: 0 @ 8.
	aPainter fillRect: (0 @ (anExtent y - 8) extent: anExtent x @ 8) linear: { 0 -> clear. 1 -> shade } from: 0 @ (anExtent y - 8) to: 0 @ anExtent y.
	aPainter fillRect: (0 @ 0 extent: 8 @ anExtent y) linear: { 0 -> shade. 1 -> clear } from: 0 @ 0 to: 8 @ 0.
	aPainter fillRect: (anExtent x - 8 @ 0 extent: 8 @ anExtent y) linear: { 0 -> clear. 1 -> shade } from: anExtent x - 8 @ 0 to: anExtent x @ 0
]

{ #category : 'accessing' }
PhTX81ZLcd >> setCustomGlyph: anIndex rows: aCollectionOfRows [
	"define character code anIndex (0-7)"

	| rows |
	rows := Array new: 8 withAll: 0.
	aCollectionOfRows withIndexDo: [ :each :i | i <= 8 ifTrue: [ rows at: i put: each ] ].
	customGlyphs at: anIndex + 1 put: rows.
	self invalidate
]

{ #category : 'accessing' }
PhTX81ZLcd >> setText: aString line2: anotherString [
	"each line padded with spaces or cut to 16 characters"

	lines := { aString. anotherString } collect: [ :each |
		         | line |
		         line := each size > self class columns
			                 ifTrue: [ each first: self class columns ]
			                 ifFalse: [ each ].
		         line , (String new: self class columns - line size withAll: $ ) ].
	self invalidate
]
