"
I give notes to the voices of the Faust DSP and take them back, with the sustain pedal, as the Cmajor voice allocator does around the TX81Z voices. I only keep the books: the synth sends what I decide to its port.

My clock is logical, one tick per event, so the policies (`PhTX81ZAllocationPolicy`) are deterministic and testable. Serials, the values a voice's gate takes, run from 1 to `maxSerial` (a float holds every integer up to 2^24 exactly) and wrap, never reaching 0.

```
| allocator voice |
allocator := PhTX81ZVoiceAllocator voices: 8.
voice := allocator noteOn: 60 velocity: 0.8.
allocator noteOff: 60.
```
"
Class {
	#name : 'PhTX81ZVoiceAllocator',
	#superclass : 'Object',
	#instVars : [
		'voices',
		'policy',
		'clock',
		'serial',
		'sustainPedal'
	],
	#category : 'PhTX81Z-Voices',
	#package : 'PhTX81Z',
	#tag : 'Voices'
}

{ #category : 'accessing' }
PhTX81ZVoiceAllocator class >> maxSerial [

	^ 16777215
]

{ #category : 'instance creation' }
PhTX81ZVoiceAllocator class >> voices: anInteger [

	^ self voices: anInteger policy: PhTX81ZLeastRecentlyFreedPolicy new
]

{ #category : 'instance creation' }
PhTX81ZVoiceAllocator class >> voices: anInteger policy: anAllocationPolicy [

	anInteger strictlyPositive ifFalse: [ ^ self error: 'a synth needs at least one voice' ].
	^ self new setVoices: anInteger policy: anAllocationPolicy
]

{ #category : 'accessing' }
PhTX81ZVoiceAllocator >> activeVoices [
	"the voices holding a note, held or sustained"

	^ voices reject: [ :each | each isFree ]
]

{ #category : 'testing' }
PhTX81ZVoiceAllocator >> isSustaining [

	^ sustainPedal
]

{ #category : 'private' }
PhTX81ZVoiceAllocator >> nextSerial [

	serial := serial \\ self class maxSerial + 1.
	^ serial
]

{ #category : 'operations' }
PhTX81ZVoiceAllocator >> noteOff: aNote [
	"release the voices playing aNote and answer those whose gate must close (none while the pedal holds them)"

	| playing |
	playing := voices select: [ :each | each isPlaying: aNote ].
	sustainPedal ifTrue: [
		playing do: [ :each | each sustain ].
		^ #(  ) ].
	^ self release: playing
]

{ #category : 'operations' }
PhTX81ZVoiceAllocator >> noteOn: aNote velocity: aVelocity [
	"start aNote on the voice the policy chooses, and answer that voice"

	| voice |
	voice := policy voiceFrom: voices.
	voice
		start: aNote
		velocity: aVelocity
		serial: self nextSerial
		at: self tick.
	^ voice
]

{ #category : 'accessing' }
PhTX81ZVoiceAllocator >> policy [

	^ policy
]

{ #category : 'accessing' }
PhTX81ZVoiceAllocator >> policy: anAllocationPolicy [

	policy := anAllocationPolicy
]

{ #category : 'private' }
PhTX81ZVoiceAllocator >> release: aCollectionOfVoices [

	aCollectionOfVoices do: [ :each | each releaseAt: self tick ].
	^ aCollectionOfVoices asArray
]

{ #category : 'operations' }
PhTX81ZVoiceAllocator >> releaseAll [
	"panic: free every voice and answer those that held a note"

	sustainPedal := false.
	^ self release: self activeVoices
]

{ #category : 'private' }
PhTX81ZVoiceAllocator >> setVoices: anInteger policy: anAllocationPolicy [

	voices := (1 to: anInteger) collect: [ :each | PhTX81ZVoice index: each ].
	policy := anAllocationPolicy.
	clock := 0.
	serial := 0.
	sustainPedal := false
]

{ #category : 'operations' }
PhTX81ZVoiceAllocator >> sustain: aBoolean [
	"press or lift the sustain pedal; answer the voices whose gate must close"

	sustainPedal := aBoolean.
	aBoolean ifTrue: [ ^ #(  ) ].
	^ self release: (voices select: [ :each | each isSustained ])
]

{ #category : 'private' }
PhTX81ZVoiceAllocator >> tick [

	clock := clock + 1.
	^ clock
]

{ #category : 'accessing' }
PhTX81ZVoiceAllocator >> voiceCount [

	^ voices size
]

{ #category : 'accessing' }
PhTX81ZVoiceAllocator >> voices [

	^ voices
]
