"
I describe one parameter of the TX81Z: its label (which is also its Faust label, hence its address), the Faust function that reads it, its key in the Cmajor preset bank, its range and its default.

I am a flyweight. `PhTX81ZParameter all` answers the one catalogue that patches, the synth, the Faust source and the panel share. It is built from the tables `globalSpecs` and `operatorSpecs`: a range or a default is written there and nowhere else, since the Faust slider declarations are generated from me (see `PhTX81ZFaustSource`).

Patch parameters (`isPatchParameter`) are the 50 values a voice of the bank stores. Volume and Pitch Bend are performance controls: they belong to the synth, not to the patch.

```
PhTX81ZParameter named: 'Osc 4 Feedback'.
PhTX81ZParameter operator: 4 named: 'Feedback'.
PhTX81ZParameter patchParameters size.
'Algorithm' asTX81ZParameter clamp: 12.
```
"
Class {
	#name : 'PhTX81ZParameter',
	#superclass : 'Object',
	#instVars : [
		'label',
		'shortLabel',
		'operator',
		'faustFunction',
		'presetKey',
		'minValue',
		'maxValue',
		'step',
		'defaultValue',
		'isHidden'
	],
	#classInstVars : [
		'catalogue'
	],
	#category : 'PhTX81Z-Model',
	#package : 'PhTX81Z',
	#tag : 'Model'
}

{ #category : 'accessing' }
PhTX81ZParameter class >> algorithm [

	^ self named: 'Algorithm'
]

{ #category : 'accessing' }
PhTX81ZParameter class >> all [
	"the catalogue, globals first, then the operators in order"

	^ catalogue ifNil: [ catalogue := self buildCatalogue ]
]

{ #category : 'private - building' }
PhTX81ZParameter class >> buildCatalogue [

	| list |
	list := OrderedCollection new.
	self globalSpecs do: [ :spec | list add: (self fromGlobalSpec: spec) ].
	1 to: self operatorCount do: [ :anOperator |
		self operatorSpecs do: [ :spec | list add: (self fromOperatorSpec: spec operator: anOperator) ] ].
	^ list asArray
]

{ #category : 'private - building' }
PhTX81ZParameter class >> fromGlobalSpec: aSpec [

	^ self new
		  label: aSpec first;
		  shortLabel: aSpec first;
		  faustFunction: aSpec second;
		  presetKey: aSpec third;
		  range: (aSpec copyFrom: 4 to: 6);
		  defaultValue: (aSpec at: 7);
		  isHidden: (aSpec at: 8);
		  yourself
]

{ #category : 'private - building' }
PhTX81ZParameter class >> fromOperatorSpec: aSpec operator: anInteger [

	^ self new
		  label: 'Osc ' , anInteger printString , ' ' , aSpec first;
		  shortLabel: aSpec first;
		  operator: anInteger;
		  faustFunction: aSpec second;
		  presetKey: 'osc' , anInteger printString , aSpec third , 'In';
		  range: (aSpec copyFrom: 4 to: 6);
		  defaultValue: ((aSpec at: 7) at: anInteger);
		  isHidden: false;
		  yourself
]

{ #category : 'specs' }
PhTX81ZParameter class >> globalSpecs [
	"label, Faust function, preset key (nil for a performance control), min, max, step, default, hidden"

	^ #( #( 'Pitch Offset' 'pitchOffset' 'pitchOffsetIn' -24 24 1 -12 false )
	     #( 'Algorithm' 'algorithm' 'algorithmIn' 1 8 1 2 false )
	     #( 'Volume' 'volume' nil -48 0 1 -6 false )
	     #( 'Pitch Bend' 'bend' nil -2 2 0.001 0 true ) )
]

{ #category : 'accessing' }
PhTX81ZParameter class >> named: aString [

	^ self all
		  detect: [ :each | each label = aString ]
		  ifNone: [ NotFound signalFor: aString in: self ]
]

{ #category : 'accessing' }
PhTX81ZParameter class >> operator: anInteger named: aShortLabel [

	^ self named: 'Osc ' , anInteger printString , ' ' , aShortLabel
]

{ #category : 'specs' }
PhTX81ZParameter class >> operatorCount [

	^ 4
]

{ #category : 'accessing' }
PhTX81ZParameter class >> operatorParameters: anInteger [

	^ self all select: [ :each | each operator = anInteger ]
]

{ #category : 'specs' }
PhTX81ZParameter class >> operatorSpecs [
	"short label, Faust function, preset key infix, min, max, step, defaults of operators 1 to 4 (the Cmajor init annotations)"

	^ #( #( 'Waveshape' 'waveshape' 'Waveshape' 1 8 1 #( 1 1 5 1 ) )
	     #( 'Level' 'level' 'Level' 0 99 1 #( 99 74 71 79 ) )
	     #( 'Fixed Freq' 'fixed' 'Fixed' 0 32640 0.1 #( 0 0 0 0 ) )
	     #( 'Freq Multiplier' 'multiplier' 'FreqMultiplier' 0 28 0.0001 #( 0.5 0.5 1.0 1.0 ) )
	     #( 'Feedback' 'feedback' 'Feedback' 0 7 1 #( 0 0 0 7 ) )
	     #( 'Attack Rate' 'attackRate' 'AttackRate' 0 31 1 #( 31 31 31 31 ) )
	     #( 'Decay Rate 1' 'decayRate1' 'DecayRate1' 0 31 1 #( 9 9 17 16 ) )
	     #( 'Decay Level' 'decayLevel' 'DecayLevel' 0 15 1 #( 0 0 0 3 ) )
	     #( 'Decay Rate 2' 'decayRate2' 'DecayRate2' 0 31 1 #( 0 0 0 7 ) )
	     #( 'Release Rate' 'releaseRate' 'ReleaseRate' 1 15 1 #( 8 8 8 8 ) )
	     #( 'KVS' 'kvs' 'KVS' 0 7 1 #( 0 1 1 3 ) )
	     #( 'Rate Scaling' 'rateScaling' 'RateScaling' 0 3 1 #( 1 1 1 0 ) ) )
]

{ #category : 'accessing' }
PhTX81ZParameter class >> patchParameters [
	"the 50 values a patch stores, in the order of the preset bank"

	^ self all select: [ :each | each isPatchParameter ]
]

{ #category : 'accessing' }
PhTX81ZParameter class >> pitchBend [

	^ self named: 'Pitch Bend'
]

{ #category : 'accessing' }
PhTX81ZParameter class >> pitchOffset [

	^ self named: 'Pitch Offset'
]

{ #category : 'class initialization' }
PhTX81ZParameter class >> reset [
	"forget the catalogue, after editing the spec tables"

	catalogue := nil
]

{ #category : 'accessing' }
PhTX81ZParameter class >> volume [

	^ self named: 'Volume'
]

{ #category : 'converting' }
PhTX81ZParameter >> asTX81ZParameter [

	^ self
]

{ #category : 'operations' }
PhTX81ZParameter >> clamp: aNumber [

	^ (aNumber max: minValue) min: maxValue
]

{ #category : 'accessing' }
PhTX81ZParameter >> defaultValue [

	^ defaultValue
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> defaultValue: aNumber [

	defaultValue := aNumber
]

{ #category : 'accessing' }
PhTX81ZParameter >> faustFunction [
	"the name of the Faust definition reading me"

	^ faustFunction
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> faustFunction: aString [

	faustFunction := aString
]

{ #category : 'accessing' }
PhTX81ZParameter >> faustPath [
	"my last address component: Faust replaces the spaces of a label with underscores"

	^ label copyReplaceAll: ' ' with: '_'
]

{ #category : 'testing' }
PhTX81ZParameter >> includes: aNumber [

	^ aNumber between: minValue and: maxValue
]

{ #category : 'testing' }
PhTX81ZParameter >> isHidden [

	^ isHidden
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> isHidden: aBoolean [

	isHidden := aBoolean
]

{ #category : 'testing' }
PhTX81ZParameter >> isOperatorParameter [

	^ operator notNil
]

{ #category : 'testing' }
PhTX81ZParameter >> isPatchParameter [

	^ presetKey notNil
]

{ #category : 'accessing' }
PhTX81ZParameter >> label [

	^ label
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> label: aString [

	label := aString
]

{ #category : 'accessing' }
PhTX81ZParameter >> maxValue [

	^ maxValue
]

{ #category : 'accessing' }
PhTX81ZParameter >> minValue [

	^ minValue
]

{ #category : 'accessing' }
PhTX81ZParameter >> operator [
	"1 to 4, or nil for a global parameter"

	^ operator
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> operator: anInteger [

	operator := anInteger
]

{ #category : 'accessing' }
PhTX81ZParameter >> presetKey [
	"the endpoint name of the Cmajor patch, the key of the preset bank; nil for a performance control"

	^ presetKey
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> presetKey: aStringOrNil [

	presetKey := aStringOrNil
]

{ #category : 'printing' }
PhTX81ZParameter >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; nextPutAll: label; nextPut: $)
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> range: anArray [
	"min, max, step"

	minValue := anArray first.
	maxValue := anArray second.
	step := anArray third
]

{ #category : 'accessing' }
PhTX81ZParameter >> shortLabel [
	"my label without the operator, for the operator strips"

	^ shortLabel
]

{ #category : 'private - initialization' }
PhTX81ZParameter >> shortLabel: aString [

	shortLabel := aString
]

{ #category : 'accessing' }
PhTX81ZParameter >> step [

	^ step
]
