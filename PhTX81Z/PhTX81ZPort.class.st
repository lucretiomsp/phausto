"
I am where the synth sends its values: one number to one Faust control, named by its label ('Osc 1 Level', 'Voice 3 Gate'). The synth never sees the engine behind me.

Adapters: `PhTX81ZDspPort` drives a Phausto DSP, `PhTX81ZRecordingPort` keeps what it receives (tests, offline work, a panel without sound).
"
Class {
	#name : 'PhTX81ZPort',
	#superclass : 'Object',
	#category : 'PhTX81Z-Engine',
	#package : 'PhTX81Z',
	#tag : 'Engine'
}

{ #category : 'testing' }
PhTX81ZPort class >> isAbstract [

	^ self == PhTX81ZPort
]

{ #category : 'lifecycle' }
PhTX81ZPort >> destroy [
	"free the engine; I cannot be started again"

	self subclassResponsibility
]

{ #category : 'testing' }
PhTX81ZPort >> isRunning [

	^ self subclassResponsibility
]

{ #category : 'sending' }
PhTX81ZPort >> send: aNumber to: aLabel [

	self subclassResponsibility
]

{ #category : 'lifecycle' }
PhTX81ZPort >> start [

	self subclassResponsibility
]

{ #category : 'lifecycle' }
PhTX81ZPort >> stop [

	self subclassResponsibility
]
