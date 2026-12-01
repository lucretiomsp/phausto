"
I am the 2 x 16 character display of the TX81Z: the program on the first line, the last edited parameter on the second.

```
| lcd |
lcd := PhTX81ZLcd new.
lcd showPatch: (PhTX81ZBank factory at: 1).
lcd showParameter: PhTX81ZParameter algorithm value: 5.
lcd lines.
```
"
Class {
	#name : 'PhTX81ZLcd',
	#superclass : 'BlElement',
	#instVars : [
		'lines',
		'textElements'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZLcd class >> columns [

	^ 16
]

{ #category : 'private - formatting' }
PhTX81ZLcd >> fit: aString [
	"exactly one line: cut, or padded with spaces"

	| line |
	line := aString size > self class columns
		        ifTrue: [ aString first: self class columns ]
		        ifFalse: [ aString ].
	^ line , (String new: self class columns - line size withAll: $ )
]

{ #category : 'private - formatting' }
PhTX81ZLcd >> format: aNumber [

	aNumber isInteger ifTrue: [ ^ aNumber printString ].
	aNumber fractionPart = 0 ifTrue: [ ^ aNumber asInteger printString ].
	^ (aNumber printShowingDecimalPlaces: 4) trimRight: [ :each | each = $0 ]
]

{ #category : 'initialization' }
PhTX81ZLcd >> initialize [

	super initialize.
	lines := Array new: 2 withAll: (self fit: '').
	textElements := (1 to: 2) collect: [ :each | BlTextElement new ].
	self
		background: (Color r: 0.12 g: 0.2 b: 0.1);
		border: (BlBorder paint: (Color r: 0.3 g: 0.4 b: 0.25) width: 2);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		padding: (BlInsets top: 8 left: 12 bottom: 8 right: 12);
		layout: (BlLinearLayout vertical cellSpacing: 4);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		addChildren: textElements.
	self refresh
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

{ #category : 'accessing' }
PhTX81ZLcd >> lines: aCollectionOfTwoStrings [

	lines := aCollectionOfTwoStrings asArray collect: [ :each | self fit: each ].
	self refresh
]

{ #category : 'private' }
PhTX81ZLcd >> refresh [

	textElements with: lines do: [ :element :line |
		element text: (line asRopedText
				 fontName: StandardFonts codeFont familyName;
				 fontSize: 20;
				 foreground: (Color r: 0.6 g: 1.0 b: 0.45)) ]
]

{ #category : 'showing' }
PhTX81ZLcd >> showParameter: aParameter value: aNumber [
	"the label on the left, the value on the right of the second line"

	| value name |
	value := self format: aNumber.
	name := aParameter label.
	name size + value size >= self class columns ifTrue: [
		name := name first: (self class columns - value size - 1 max: 0) ].
	self lines: {
			self line1.
			(name , (String new: self class columns - name size - value size withAll: $ ) , value) }
]

{ #category : 'showing' }
PhTX81ZLcd >> showPatch: aPatch [

	self lines: {
			aPatch displayName.
			('ALG ' , (self format: (aPatch at: PhTX81ZParameter algorithm))) }
]
