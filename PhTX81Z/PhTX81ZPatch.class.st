"
I am one voice of the TX81Z, in the bank's sense: a name, a bank label (A01 to D32) and the values of the 50 patch parameters (see `PhTX81ZParameter patchParameters`).

I am the memento of the synth's sound: `PhTX81Z>>patch` answers a copy of me and `PhTX81Z>>loadPatch:` takes one back. The bank hands out copies of its patches (prototypes), so editing me never changes the factory voices.

Values are clamped to their parameter's range; Volume and Pitch Bend are not mine, they belong to the synth.

```
| patch |
patch := PhTX81ZPatch new.
patch at: 'Algorithm' put: 5.
patch at: (PhTX81ZParameter operator: 2 named: 'Level') put: 80.
(PhTX81ZBank factory labelled: 'A01') at: 'Osc 1 Level'.
```
"
Class {
	#name : 'PhTX81ZPatch',
	#superclass : 'Object',
	#instVars : [
		'name',
		'label',
		'values'
	],
	#category : 'PhTX81Z-Model',
	#package : 'PhTX81Z',
	#tag : 'Model'
}

{ #category : 'instance creation' }
PhTX81ZPatch class >> fromPresetArray: anArray [
	"label, name, then the values in the order of PhTX81ZParameter patchParameters (the compact form of PhTX81ZBank)"

	| patch |
	patch := self new.
	patch label: anArray first; name: anArray second.
	PhTX81ZParameter patchParameters withIndexDo: [ :parameter :index |
		patch at: parameter put: (anArray at: index + 2) ].
	^ patch
]

{ #category : 'instance creation' }
PhTX81ZPatch class >> fromPresetDictionary: aDictionary [
	"an entry of presets/programs.json of faust-tx81z: label, name, and values keyed by Cmajor endpoint"

	| patch presetValues |
	patch := self new.
	patch
		label: (aDictionary at: 'label' ifAbsent: [ '' ]);
		name: (aDictionary at: 'name' ifAbsent: [ 'Init' ]).
	presetValues := aDictionary at: 'values'.
	PhTX81ZParameter patchParameters do: [ :parameter |
		presetValues at: parameter presetKey ifPresent: [ :value | patch at: parameter put: value ] ].
	^ patch
]

{ #category : 'comparing' }
PhTX81ZPatch >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ name = anObject name and: [ values = anObject values ] ]
]

{ #category : 'converting' }
PhTX81ZPatch >> asPresetArray [
	"the inverse of fromPresetArray:"

	^ (Array with: label with: name) , (PhTX81ZParameter patchParameters collect: [ :each | self at: each ])
]

{ #category : 'accessing' }
PhTX81ZPatch >> at: aParameterOrLabel [

	^ values at: (self patchParameter: aParameterOrLabel) label
]

{ #category : 'accessing' }
PhTX81ZPatch >> at: aParameterOrLabel put: aNumber [
	"store aNumber clamped to the parameter's range and answer the stored value"

	| parameter |
	parameter := self patchParameter: aParameterOrLabel.
	^ values at: parameter label put: (parameter clamp: aNumber)
]

{ #category : 'accessing' }
PhTX81ZPatch >> displayName [

	^ label isEmpty
		  ifTrue: [ name ]
		  ifFalse: [ label , ' ' , name ]
]

{ #category : 'comparing' }
PhTX81ZPatch >> hash [

	^ name hash bitXor: values hash
]

{ #category : 'initialization' }
PhTX81ZPatch >> initialize [

	super initialize.
	name := 'Init'.
	label := ''.
	values := Dictionary new.
	PhTX81ZParameter patchParameters do: [ :each | values at: each label put: each defaultValue ]
]

{ #category : 'accessing' }
PhTX81ZPatch >> label [
	"the bank position, A01 to D32, or empty"

	^ label
]

{ #category : 'accessing' }
PhTX81ZPatch >> label: aString [

	label := aString
]

{ #category : 'accessing' }
PhTX81ZPatch >> name [

	^ name
]

{ #category : 'accessing' }
PhTX81ZPatch >> name: aString [

	name := aString
]

{ #category : 'private' }
PhTX81ZPatch >> patchParameter: aParameterOrLabel [

	| parameter |
	parameter := aParameterOrLabel asTX81ZParameter.
	parameter isPatchParameter ifFalse: [
		^ self error: parameter label , ' is a performance control, not a patch parameter' ].
	^ parameter
]

{ #category : 'copying' }
PhTX81ZPatch >> postCopy [

	super postCopy.
	values := values copy
]

{ #category : 'printing' }
PhTX81ZPatch >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; nextPutAll: self displayName; nextPut: $)
]

{ #category : 'private' }
PhTX81ZPatch >> values [

	^ values
]

{ #category : 'enumerating' }
PhTX81ZPatch >> valuesDo: aBlock [
	"evaluate aBlock with each patch parameter and its value, in catalogue order"

	PhTX81ZParameter patchParameters do: [ :each | aBlock value: each value: (values at: each label) ]
]
