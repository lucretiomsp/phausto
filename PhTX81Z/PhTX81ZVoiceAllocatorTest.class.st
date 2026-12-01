"
Tests of voice allocation: both policies, stealing, sustain pedal, serials.
"
Class {
	#name : 'PhTX81ZVoiceAllocatorTest',
	#superclass : 'TestCase',
	#instVars : [
		'allocator'
	],
	#category : 'PhTX81Z-Tests',
	#package : 'PhTX81Z',
	#tag : 'Tests'
}

{ #category : 'running' }
PhTX81ZVoiceAllocatorTest >> setUp [

	super setUp.
	allocator := PhTX81ZVoiceAllocator voices: 4
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testFirstFreePolicyReusesTheLowestVoice [

	allocator policy: PhTX81ZFirstFreePolicy new.
	allocator noteOn: 60 velocity: 1.
	allocator noteOn: 62 velocity: 1.
	allocator noteOff: 60.
	self assert: (allocator noteOn: 64 velocity: 1) index equals: 1
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testLeastRecentlyFreedPolicyLetsReleasesRing [

	allocator noteOn: 60 velocity: 1.
	allocator noteOff: 60.
	"voice 1 is releasing: the next note takes a voice that never played"
	self assert: (allocator noteOn: 62 velocity: 1) index equals: 2.
	allocator noteOff: 62.
	allocator noteOn: 64 velocity: 1.
	allocator noteOn: 65 velocity: 1.
	allocator noteOff: 64.
	allocator noteOff: 65.
	"every voice was freed once: the oldest release, voice 1, goes first"
	self assert: (allocator noteOn: 67 velocity: 1) index equals: 1
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testNoteOffReleasesOnlyThatNote [

	| released |
	allocator noteOn: 60 velocity: 1.
	allocator noteOn: 64 velocity: 1.
	released := allocator noteOff: 60.
	self assert: (released collect: [ :each | each index ]) equals: #( 1 ).
	self assert: (allocator activeVoices collect: [ :each | each note ]) asArray equals: #( 64 ).
	self assert: (allocator noteOff: 61) isEmpty
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testNoteOnStartsAVoice [

	| voice |
	voice := allocator noteOn: 60 velocity: 0.5.
	self
		assert: voice index equals: 1;
		assert: voice note equals: 60;
		assert: voice velocity equals: 0.5;
		assert: voice isPlaying;
		assert: voice keyLabel equals: 'Voice 1 Key';
		assert: voice velocityLabel equals: 'Voice 1 Velocity';
		assert: voice gateLabel equals: 'Voice 1 Gate'
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testReleaseAll [

	allocator noteOn: 60 velocity: 1.
	allocator noteOn: 64 velocity: 1.
	allocator sustain: true.
	self assert: allocator releaseAll size equals: 2.
	self assert: allocator activeVoices isEmpty.
	self deny: allocator isSustaining
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testSerialsChangeAndNeverReachZero [

	| serials |
	serials := (1 to: 6) collect: [ :each | (allocator noteOn: 60 velocity: 1) serial ].
	self assert: serials asArray equals: #( 1 2 3 4 5 6 ).
	allocator instVarNamed: 'serial' put: PhTX81ZVoiceAllocator maxSerial.
	self assert: (allocator noteOn: 60 velocity: 1) serial equals: 1
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testStealsSustainedNotesFirst [

	#( 60 62 64 65 ) do: [ :each | allocator noteOn: each velocity: 1 ].
	allocator sustain: true.
	allocator noteOff: 64.
	self assert: (allocator noteOn: 67 velocity: 1) index equals: 3
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testStealsTheOldestNote [

	| voice |
	#( 60 62 64 65 ) do: [ :each | allocator noteOn: each velocity: 1 ].
	voice := allocator noteOn: 67 velocity: 1.
	self assert: voice index equals: 1.
	self assert: voice note equals: 67
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testSustainPedalHoldsReleases [

	| released |
	allocator noteOn: 60 velocity: 1.
	allocator sustain: true.
	self assert: (allocator noteOff: 60) isEmpty.
	self assert: allocator voices first isSustained.
	released := allocator sustain: false.
	self assert: (released collect: [ :each | each note ]) equals: #( 60 ).
	self assert: allocator voices first isFree
]

{ #category : 'tests' }
PhTX81ZVoiceAllocatorTest >> testVoiceCountMustBePositive [

	self should: [ PhTX81ZVoiceAllocator voices: 0 ] raise: Error
]
