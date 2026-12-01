"
Tests of the synth facade on a recording port: what reaches the engine, and what is announced.
"
Class {
	#name : 'PhTX81ZTest',
	#superclass : 'TestCase',
	#instVars : [
		'port',
		'synth',
		'announcements'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZTest >> setUp [

	super setUp.
	port := PhTX81ZRecordingPort new.
	synth := PhTX81Z onPort: port voices: 4.
	announcements := OrderedCollection new.
	synth announcer when: PhTX81ZAnnouncement do: [ :each | announcements add: each ] for: self
]

{ #category : 'tests' }
PhTX81ZTest >> testAllNotesOffClosesEveryGate [

	synth noteOn: 60 velocity: 100.
	synth noteOn: 64 velocity: 100.
	port reset.
	synth allNotesOff.
	self assert: port sent asArray equals: { 'Voice 1 Gate' -> 0. 'Voice 2 Gate' -> 0 }
]

{ #category : 'tests' }
PhTX81ZTest >> testAnUnchangedValueIsNeitherSentNorAnnounced [

	synth at: 'Osc 1 Level' put: (synth at: 'Osc 1 Level').
	self assert: port sent isEmpty.
	self assert: announcements isEmpty
]

{ #category : 'tests' }
PhTX81ZTest >> testAtPutSendsClampsAndAnnounces [

	self assert: (synth operator: 2 at: 'Level' put: 150) equals: 99.
	self assert: (port lastValueOf: 'Osc 2 Level') equals: 99.
	self assert: announcements size equals: 1.
	self assert: announcements first parameter label equals: 'Osc 2 Level'.
	self assert: announcements first value equals: 99.
	self assert: announcements first synth identicalTo: synth
]

{ #category : 'tests' }
PhTX81ZTest >> testDestroyFreesThePort [

	synth noteOn: 60 velocity: 100.
	synth destroy.
	self assert: port isDestroyed.
	self assert: (port lastValueOf: 'Voice 1 Gate') equals: 0
]

{ #category : 'tests' }
PhTX81ZTest >> testLoadPatchSendsEveryPatchValue [

	| patch |
	patch := PhTX81ZPatch new.
	patch at: 'Algorithm' put: 7.
	synth loadPatch: patch.
	self assert: port sent size equals: 50.
	self assert: (port lastValueOf: 'Algorithm') equals: 7.
	self assert: synth programIndex isNil.
	self assert: announcements first class equals: PhTX81ZPatchLoaded
]

{ #category : 'tests' }
PhTX81ZTest >> testNoteOffClosesTheGate [

	synth noteOn: 60 velocity: 100.
	port reset.
	synth noteOff: 60.
	self assert: port sent asArray equals: { 'Voice 1 Gate' -> 0 }
]

{ #category : 'tests' }
PhTX81ZTest >> testNoteOnSendsKeyVelocityThenGate [

	| voice |
	voice := synth noteOn: 60 velocity: 127.
	self assert: port labelsSent asArray equals: #( 'Voice 1 Key' 'Voice 1 Velocity' 'Voice 1 Gate' ).
	self assert: (port lastValueOf: 'Voice 1 Key') equals: 60.
	self assert: (port lastValueOf: 'Voice 1 Velocity') equals: 1.0.
	self assert: (port lastValueOf: 'Voice 1 Gate') equals: voice serial
]

{ #category : 'tests' }
PhTX81ZTest >> testNoteOnWithZeroVelocityIsANoteOff [

	synth noteOn: 60 velocity: 100.
	port reset.
	self assert: (synth noteOn: 60 velocity: 0) isNil.
	self assert: port sent asArray equals: { 'Voice 1 Gate' -> 0 }
]

{ #category : 'tests' }
PhTX81ZTest >> testPatchIsACopy [

	synth patch at: 'Algorithm' put: 8.
	self deny: synth algorithm equals: 8
]

{ #category : 'tests' }
PhTX81ZTest >> testPerformanceControls [

	self assert: synth volume equals: -6.
	synth volume: -100.
	synth pitchBend: 1.5.
	self assert: (port lastValueOf: 'Volume') equals: -48.
	self assert: (port lastValueOf: 'Pitch Bend') equals: 1.5
]

{ #category : 'tests' }
PhTX81ZTest >> testProgramChangesKeepTheVolume [

	synth volume: -20.
	port reset.
	synth program: 'A01'.
	self assert: synth volume equals: -20.
	self assert: synth patch name equals: 'GrandPiano'.
	self assert: synth programIndex equals: 1.
	self deny: (port labelsSent includes: 'Volume')
]

{ #category : 'tests' }
PhTX81ZTest >> testProgramNavigationWraps [

	synth program: 128.
	synth nextProgram.
	self assert: synth programIndex equals: 1.
	synth previousProgram.
	self assert: synth programIndex equals: 128.
	self assert: announcements last programIndex equals: 128
]

{ #category : 'tests' }
PhTX81ZTest >> testStartSendsTheWholeSound [

	synth start.
	self assert: port isRunning.
	self assert: port sent size equals: 52.
	self assert: (port lastValueOf: 'Algorithm') equals: synth algorithm
]

{ #category : 'tests' }
PhTX81ZTest >> testStartsOnLatelyBass [

	self assert: synth patch displayName equals: 'C15 LatelyBass'.
	self assert: synth programIndex equals: 79
]

{ #category : 'tests' }
PhTX81ZTest >> testSustainPedal [

	synth noteOn: 60 velocity: 100.
	synth sustain: true.
	port reset.
	synth noteOff: 60.
	self assert: port sent isEmpty.
	synth sustain: false.
	self assert: port sent asArray equals: { 'Voice 1 Gate' -> 0 }
]

{ #category : 'tests' }
PhTX81ZTest >> testVoiceCount [

	self assert: synth voiceCount equals: 4
]
