"
I compile the TX81Z program with libfaust once for all the tests that need it (a few seconds), and destroy it afterwards. The DSP is initialized but never started: no sound.
"
Class {
	#name : 'PhTX81ZDspResource',
	#superclass : 'TestResource',
	#instVars : [
		'port'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'testing' }
PhTX81ZDspResource >> isAvailable [
	"a resource kept in a saved image holds a dead native DSP after a restart"

	^ port notNil and: [ port isCompiled ]
]

{ #category : 'accessing' }
PhTX81ZDspResource >> port [

	^ port
]

{ #category : 'running' }
PhTX81ZDspResource >> setUp [

	super setUp.
	port := PhTX81ZDspPort on: PhTX81ZFaustSource new.
	port compile
]

{ #category : 'running' }
PhTX81ZDspResource >> tearDown [

	port ifNotNil: [ port destroy ].
	super tearDown
]
