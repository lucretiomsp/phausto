"
I keep every value sent to me, in order, and the last value of each control. I make no sound: tests use me, and so can a panel or a sequence worked out offline.

```
| port synth |
port := PhTX81ZRecordingPort new.
synth := PhTX81Z onPort: port.
synth noteOn: 60 velocity: 100.
port lastValueOf: 'Voice 1 Key'.
```
"
Class {
	#name : 'PhTX81ZRecordingPort',
	#superclass : 'PhTX81ZPort',
	#instVars : [
		'sent',
		'isRunning',
		'isDestroyed'
	],
	#category : 'PhTX81Z-Engine',
	#package : 'PhTX81Z',
	#tag : 'Engine'
}

{ #category : 'lifecycle' }
PhTX81ZRecordingPort >> destroy [

	isRunning := false.
	isDestroyed := true
]

{ #category : 'initialization' }
PhTX81ZRecordingPort >> initialize [

	super initialize.
	sent := OrderedCollection new.
	isRunning := false.
	isDestroyed := false
]

{ #category : 'testing' }
PhTX81ZRecordingPort >> isDestroyed [

	^ isDestroyed
]

{ #category : 'testing' }
PhTX81ZRecordingPort >> isRunning [

	^ isRunning
]

{ #category : 'accessing' }
PhTX81ZRecordingPort >> labelsSent [
	"the labels in the order they were sent to"

	^ sent collect: [ :each | each key ]
]

{ #category : 'accessing' }
PhTX81ZRecordingPort >> lastValueOf: aLabel [
	"the last value sent to aLabel, nil if none"

	^ (sent reverse
		   detect: [ :each | each key = aLabel ]
		   ifNone: [ nil ]) ifNotNil: [ :each | each value ]
]

{ #category : 'operations' }
PhTX81ZRecordingPort >> reset [

	sent removeAll
]

{ #category : 'sending' }
PhTX81ZRecordingPort >> send: aNumber to: aLabel [

	isDestroyed ifTrue: [ ^ self ].
	sent add: aLabel -> aNumber
]

{ #category : 'accessing' }
PhTX81ZRecordingPort >> sent [
	"associations label -> value, oldest first"

	^ sent
]

{ #category : 'lifecycle' }
PhTX81ZRecordingPort >> start [

	isDestroyed ifTrue: [ ^ self error: 'this port was destroyed' ].
	isRunning := true
]

{ #category : 'lifecycle' }
PhTX81ZRecordingPort >> stop [

	isRunning := false
]
