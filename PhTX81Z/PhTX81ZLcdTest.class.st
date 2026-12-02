"
Tests of the dot-matrix LCD as a device: lines, font, custom glyphs, cursor.
"
Class {
	#name : 'PhTX81ZLcdTest',
	#superclass : 'TestCase',
	#instVars : [
		'lcd'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZLcdTest >> setUp [

	super setUp.
	lcd := PhTX81ZLcd new
]

{ #category : 'tests' }
PhTX81ZLcdTest >> testCursorUnderlinesItsCell [

	lcd setText: 'AB' line2: ''.
	lcd cursor: 0 @ 1.
	self assert: ((lcd dotsAtRow: 0 column: 1) at: 8) equals: 2r11111.
	self assert: ((lcd dotsAtRow: 0 column: 0) at: 8) equals: 0.
	lcd cursor: nil.
	self assert: ((lcd dotsAtRow: 0 column: 1) at: 8) equals: 0
]

{ #category : 'tests' }
PhTX81ZLcdTest >> testCustomGlyphs [

	lcd setCustomGlyph: 3 rows: #( 1 2 3 4 5 6 7 ).
	lcd setText: (String with: (Character value: 3)) line2: ''.
	self assert: (lcd dotsAtRow: 0 column: 0) equals: #( 1 2 3 4 5 6 7 0 )
]

{ #category : 'tests' }
PhTX81ZLcdTest >> testExtentIsTheWebCanvas [
	"dot pitch 3.1: 16 columns of 5 dots, gaps of one dot, margins of 3"

	self assert: (PhTX81ZLcd extent x closeTo: 313.1).
	self assert: (PhTX81ZLcd extent y closeTo: 74.4)
]

{ #category : 'tests' }
PhTX81ZLcdTest >> testFont [

	self assert: (lcd glyphFor: $A) equals: #( 2r01110 2r10001 2r10001 2r10001 2r11111 2r10001 2r10001 0 ).
	self assert: ((lcd glyphFor: $_) last: 2) equals: #( 2r11111 0 ).
	"an unknown character shows as ?"
	self assert: (lcd glyphFor: (Character value: 233)) equals: (lcd glyphFor: $?).
	self assert: (PhTX81ZLcd isDisplayable: $z).
	self deny: (PhTX81ZLcd isDisplayable: Character tab)
]

{ #category : 'tests' }
PhTX81ZLcdTest >> testLinesArePaddedAndCut [

	lcd setText: 'C15  LatelyBass' line2: 'a line much longer than sixteen'.
	self assert: lcd line1 equals: 'C15  LatelyBass '.
	self assert: lcd line2 equals: 'a line much long'
]
