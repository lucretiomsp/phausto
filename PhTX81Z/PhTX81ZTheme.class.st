"
I hold the look of the TX81Z panel: the colours of the CSS custom properties of the Cmajor TX81Z view (index.js, used unchanged by the faust-tx81z web version) and its fonts, so that every widget paints with the same palette.

```
PhTX81ZTheme maroon.
PhTX81ZTheme labelFamily.
```
"
Class {
	#name : 'PhTX81ZTheme',
	#superclass : 'Object',
	#classInstVars : [
		'scannedManager'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'colours' }
PhTX81ZTheme class >> background [
	"around the panel"

	^ self hex: '141210'
]

{ #category : 'colours' }
PhTX81ZTheme class >> edge [

	^ self hex: '4a433d'
]

{ #category : 'fonts' }
PhTX81ZTheme class >> fontManager [
	"Alexandrie's font manager, with the system fonts: an image knows only its bundled fonts until the font folders are scanned, once per manager"

	| manager |
	manager := AeFontManager globalInstance.
	((manager includesFamilyName: self labelFamily) or: [ scannedManager == manager ]) ifFalse: [
		scannedManager := manager.
		manager scanDefaultDirectories ].
	^ manager
]

{ #category : 'colours' }
PhTX81ZTheme class >> hex: aString [

	^ Color fromHexString: aString
]

{ #category : 'colours' }
PhTX81ZTheme class >> hex: aString alpha: aNumber [

	^ (self hex: aString) alpha: aNumber
]

{ #category : 'fonts' }
PhTX81ZTheme class >> labelFamily [
	"index.js --label-font: a condensed bold Helvetica Neue"

	^ 'Helvetica Neue'
]

{ #category : 'colours' }
PhTX81ZTheme class >> lcdDark [

	^ self hex: '97b02a'
]

{ #category : 'colours' }
PhTX81ZTheme class >> lcdInk [

	^ self hex: '1c2a0c'
]

{ #category : 'colours' }
PhTX81ZTheme class >> lcdLight [

	^ self hex: 'c4d84a'
]

{ #category : 'fonts' }
PhTX81ZTheme class >> logoFamily [

	^ 'Helvetica Neue'
]

{ #category : 'colours' }
PhTX81ZTheme class >> maroon [

	^ self hex: '8a2a35'
]

{ #category : 'colours' }
PhTX81ZTheme class >> maroonLight [

	^ self hex: 'b2414c'
]

{ #category : 'fonts' }
PhTX81ZTheme class >> monoFamily [
	"the voice list: Menlo, as the CSS asks"

	^ 'Menlo'
]

{ #category : 'colours' }
PhTX81ZTheme class >> mustard [

	^ self hex: 'd0a440'
]

{ #category : 'colours' }
PhTX81ZTheme class >> panel [

	^ self hex: '2d2925'
]

{ #category : 'colours' }
PhTX81ZTheme class >> panelDark [

	^ self hex: '1f1c1a'
]

{ #category : 'colours' }
PhTX81ZTheme class >> print [
	"the cream lettering"

	^ self hex: 'e6dcc3'
]

{ #category : 'colours' }
PhTX81ZTheme class >> printDim [

	^ self hex: 'a99f88'
]

{ #category : 'colours' }
PhTX81ZTheme class >> screen [
	"the envelope displays"

	^ self hex: '121614'
]

{ #category : 'colours' }
PhTX81ZTheme class >> teal [

	^ self hex: '2f7d74'
]

{ #category : 'colours' }
PhTX81ZTheme class >> trace [

	^ self hex: 'a9cf3c'
]
