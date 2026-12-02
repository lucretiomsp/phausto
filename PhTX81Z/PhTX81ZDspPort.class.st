"
I adapt a Phausto DSP to the port protocol: I compile the program of a `PhTX81ZFaustSource` with libfaust (on the first `start`, or on `compile`: a few seconds), then send each value to the full Faust address of its label, through `DSP>>setValue:address:`, which ignores unknown addresses instead of crashing libfaust.

```
| port |
port := PhTX81ZDspPort on: PhTX81ZFaustSource new.
port compile.
port dsp getParamCount.
port destroy.
```
"
Class {
	#name : 'PhTX81ZDspPort',
	#superclass : 'PhTX81ZPort',
	#instVars : [
		'source',
		'dsp',
		'addresses',
		'isRunning'
	],
	#category : 'PhTX81Z-Engine',
	#package : 'PhTX81Z',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
PhTX81ZDspPort class >> on: aFaustSource [

	^ self new setSource: aFaustSource
]

{ #category : 'accessing' }
PhTX81ZDspPort >> addressOf: aLabel [
	"the full Faust address: the group, then the label with its spaces turned into underscores"

	^ addresses at: aLabel ifAbsentPut: [ '/' , PhTX81ZFaustSource dspName , '/' , (aLabel copyReplaceAll: ' ' with: '_') ]
]

{ #category : 'lifecycle' }
PhTX81ZDspPort >> compile [
	"create and initialize the DSP, if not done yet"

	self isCompiled ifTrue: [ ^ self ].
	dsp := DSP create: source contents withName: PhTX81ZFaustSource dspName.
	dsp init
]

{ #category : 'lifecycle' }
PhTX81ZDspPort >> destroy [
	"stop the audio first: freeing a DSP the audio thread still renders crashes the VM"

	self stop.
	dsp ifNotNil: [ dsp destroy ]
]

{ #category : 'accessing' }
PhTX81ZDspPort >> dsp [
	"the Phausto DSP, nil before compile"

	^ dsp
]

{ #category : 'initialization' }
PhTX81ZDspPort >> initialize [

	super initialize.
	addresses := Dictionary new.
	isRunning := false
]

{ #category : 'testing' }
PhTX81ZDspPort >> isCompiled [

	^ dsp notNil and: [ dsp isNull not and: [ dsp isInitialized ] ]
]

{ #category : 'testing' }
PhTX81ZDspPort >> isRunning [

	^ isRunning and: [ self isCompiled ]
]

{ #category : 'sending' }
PhTX81ZDspPort >> send: aNumber to: aLabel [
	"before compile there is nothing to set: the synth sends every value again when it starts"

	self isCompiled ifFalse: [ ^ self ].
	dsp setValue: aNumber asFloat address: (self addressOf: aLabel)
]

{ #category : 'private' }
PhTX81ZDspPort >> setSource: aFaustSource [

	source := aFaustSource
]

{ #category : 'accessing' }
PhTX81ZDspPort >> source [

	^ source
]

{ #category : 'lifecycle' }
PhTX81ZDspPort >> start [

	self compile.
	dsp start.
	isRunning := true
]

{ #category : 'lifecycle' }
PhTX81ZDspPort >> stop [

	self isCompiled ifTrue: [ dsp stop ].
	isRunning := false
]
