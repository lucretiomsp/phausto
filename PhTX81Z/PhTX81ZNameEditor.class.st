"
I edit a voice name on the LCD, as the hardware does (index.js handleNameEditKey): 10 characters, typing overwrites the character under the cursor, the cursor can go one place past the end so that Backspace can delete the last character. `name` answers the result without trailing spaces; `original` the name before the edit.
"
Class {
	#name : 'PhTX81ZNameEditor',
	#superclass : 'Object',
	#instVars : [
		'text',
		'cursor',
		'original'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'accessing' }
PhTX81ZNameEditor class >> length [

	^ 10
]

{ #category : 'instance creation' }
PhTX81ZNameEditor class >> on: aName [

	^ self new setOriginal: aName
]

{ #category : 'editing' }
PhTX81ZNameEditor >> backspace [

	cursor := cursor - 1 max: 0.
	text at: cursor + 1 put: Character space
]

{ #category : 'accessing' }
PhTX81ZNameEditor >> cursor [
	"0 to 10"

	^ cursor
]

{ #category : 'editing' }
PhTX81ZNameEditor >> delete [

	cursor < self class length ifTrue: [
		text := (text first: cursor) , (text allButFirst: cursor + 1) , ' ' ]
]

{ #category : 'editing' }
PhTX81ZNameEditor >> left [

	cursor := cursor - 1 max: 0
]

{ #category : 'accessing' }
PhTX81ZNameEditor >> name [

	^ text trimRight
]

{ #category : 'accessing' }
PhTX81ZNameEditor >> original [

	^ original
]

{ #category : 'editing' }
PhTX81ZNameEditor >> right [

	cursor := cursor + 1 min: self class length
]

{ #category : 'private' }
PhTX81ZNameEditor >> setOriginal: aName [

	| name |
	original := aName.
	name := aName size > self class length
		        ifTrue: [ aName first: self class length ]
		        ifFalse: [ aName ].
	text := name , (String new: self class length - name size withAll: $ ).
	cursor := 0
]

{ #category : 'accessing' }
PhTX81ZNameEditor >> text [
	"the 10 characters, spaces included"

	^ text
]

{ #category : 'editing' }
PhTX81ZNameEditor >> type: aCharacter [
	"overwrite the character under the cursor, or the last one when the cursor is past the end"

	| index |
	index := cursor min: self class length - 1.
	text at: index + 1 put: aCharacter.
	cursor := index + 1
]
