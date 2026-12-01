"
I am one of the voices of the Faust DSP, as the allocator sees it: the note I play, its velocity, and when I was started and freed (on the allocator's logical clock).

My state is #free, #playing (key held) or #sustained (key up, sustain pedal down). The Faust voice has three hidden controls, named by `keyLabel`, `velocityLabel` and `gateLabel`. The gate takes my `serial`, a number that changes with every note: a voice taken for a new note while it still sounds retriggers without first closing its gate.
"
Class {
	#name : 'PhTX81ZVoice',
	#superclass : 'Object',
	#instVars : [
		'index',
		'state',
		'note',
		'velocity',
		'serial',
		'startedAt',
		'freedAt'
	],
	#category : 'PhTX81Z-Voices',
	#package : 'PhTX81Z',
	#tag : 'Voices'
}

{ #category : 'instance creation' }
PhTX81ZVoice class >> index: anInteger [

	^ self new setIndex: anInteger
]

{ #category : 'accessing' }
PhTX81ZVoice >> controlLabel: aRole [

	^ 'Voice ' , index printString , ' ' , aRole
]

{ #category : 'accessing' }
PhTX81ZVoice >> freedAt [
	"the clock tick of my last release, 0 if I never played"

	^ freedAt
]

{ #category : 'accessing' }
PhTX81ZVoice >> gateLabel [

	^ self controlLabel: 'Gate'
]

{ #category : 'accessing' }
PhTX81ZVoice >> index [
	"1 to the voice count, as in the Faust labels"

	^ index
]

{ #category : 'testing' }
PhTX81ZVoice >> isFree [

	^ state = #free
]

{ #category : 'testing' }
PhTX81ZVoice >> isPlaying [

	^ state = #playing
]

{ #category : 'testing' }
PhTX81ZVoice >> isPlaying: aNote [
	"whether my key aNote is held down"

	^ self isPlaying and: [ note = aNote ]
]

{ #category : 'testing' }
PhTX81ZVoice >> isSustained [

	^ state = #sustained
]

{ #category : 'accessing' }
PhTX81ZVoice >> keyLabel [

	^ self controlLabel: 'Key'
]

{ #category : 'accessing' }
PhTX81ZVoice >> note [

	^ note
]

{ #category : 'printing' }
PhTX81ZVoice >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; print: index; space; nextPutAll: state.
	self isFree ifFalse: [ aStream space; print: note ].
	aStream nextPut: $)
]

{ #category : 'operations' }
PhTX81ZVoice >> releaseAt: aTick [

	state := #free.
	freedAt := aTick
]

{ #category : 'accessing' }
PhTX81ZVoice >> serial [
	"the value my gate takes: changes with every note, 0 when released"

	^ serial
]

{ #category : 'private' }
PhTX81ZVoice >> setIndex: anInteger [

	index := anInteger.
	state := #free.
	serial := 0.
	startedAt := 0.
	freedAt := 0
]

{ #category : 'operations' }
PhTX81ZVoice >> start: aNote velocity: aVelocity serial: aSerial at: aTick [

	state := #playing.
	note := aNote.
	velocity := aVelocity.
	serial := aSerial.
	startedAt := aTick
]

{ #category : 'accessing' }
PhTX81ZVoice >> startedAt [

	^ startedAt
]

{ #category : 'accessing' }
PhTX81ZVoice >> state [

	^ state
]

{ #category : 'operations' }
PhTX81ZVoice >> sustain [
	"the key went up while the sustain pedal is down"

	state := #sustained
]

{ #category : 'accessing' }
PhTX81ZVoice >> velocity [
	"0 to 1"

	^ velocity
]

{ #category : 'accessing' }
PhTX81ZVoice >> velocityLabel [

	^ self controlLabel: 'Velocity'
]
