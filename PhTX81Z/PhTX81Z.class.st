"
I am the TX81Z: a 4-operator FM synthesiser with 8 algorithms, 8 waveshapes, a TX81Z envelope per operator, 8 voices and the 128 factory voices. I am a Pharo clone of faust-tx81z (Stéphane Letz's Faust port of the Cmajor TX81Z example), played with Phausto and shown with CoypuIDE.

I am a Facade over:
- a patch (`PhTX81ZPatch`, the 50 values of the sound) and performance controls (Volume, Pitch Bend);
- a bank of programs (`PhTX81ZBank factory`);
- a voice allocator (`PhTX81ZVoiceAllocator`, with a replaceable `PhTX81ZAllocationPolicy`), as the installed Phausto engine has no polyphony of its own;
- a port (`PhTX81ZPort`), where every value goes: a Phausto DSP compiled from `PhTX81ZFaustSource`, or a recording port.

I announce each change (`PhTX81ZParameterChanged`, `PhTX81ZPatchLoaded`) so that views follow me. A value equal to the current one changes nothing and announces nothing, so a view that sends back what it shows cannot loop.

```
| tx |
tx := PhTX81Z new.
tx start.
""open the UI""
tx open.

""if you want to control the TX81Z from the playground""
tx program: 'A01'.
tx noteOn: 60 velocity: 100.
tx noteOff: 60.
tx playNote: 64 velocity: 90 duration: 500 milliSeconds.
tx operator: 2 at: 'Level' put: 85.
tx algorithm: 5.

tx destroy.
```
"
Class {
	#name : 'PhTX81Z',
	#superclass : 'Object',
	#instVars : [
		'port',
		'patch',
		'controls',
		'bank',
		'programIndex',
		'allocator',
		'announcer',
		'lock'
	],
	#category : 'PhTX81Z-Synth',
	#package : 'PhTX81Z',
	#tag : 'Synth'
}

{ #category : 'accessing' }
PhTX81Z class >> defaultProgram [
	"C15 LatelyBass, the program the Cmajor patch starts on"

	^ 'C15'
]

{ #category : 'instance creation' }
PhTX81Z class >> new [
	"a synth on a Phausto DSP of 8 voices, compiled when it starts"

	^ self voices: PhTX81ZFaustSource defaultVoiceCount
]

{ #category : 'instance creation' }
PhTX81Z class >> onPort: aPort [

	^ self onPort: aPort voices: PhTX81ZFaustSource defaultVoiceCount
]

{ #category : 'instance creation' }
PhTX81Z class >> onPort: aPort voices: anInteger [
	"aPort must reach a program of anInteger voices"

	^ self basicNew initializeOnPort: aPort voices: anInteger
]

{ #category : 'instance creation' }
PhTX81Z class >> voices: anInteger [

	^ self onPort: (PhTX81ZDspPort on: (PhTX81ZFaustSource voices: anInteger)) voices: anInteger
]

{ #category : 'parameters' }
PhTX81Z >> algorithm [

	^ self at: PhTX81ZParameter algorithm
]

{ #category : 'parameters' }
PhTX81Z >> algorithm: anInteger [

	^ self at: PhTX81ZParameter algorithm put: anInteger
]

{ #category : 'notes' }
PhTX81Z >> allNotesOff [
	"panic: close every gate and lift the sustain pedal"

	lock critical: [ allocator releaseAll do: [ :each | self closeGateOf: each ] ]
]

{ #category : 'accessing' }
PhTX81Z >> allocator [

	^ allocator
]

{ #category : 'private' }
PhTX81Z >> announce: anAnnouncement [

	anAnnouncement synth: self.
	announcer announce: anAnnouncement
]

{ #category : 'accessing' }
PhTX81Z >> announcer [

	^ announcer
]

{ #category : 'parameters' }
PhTX81Z >> at: aParameterOrLabel [

	| parameter |
	parameter := aParameterOrLabel asTX81ZParameter.
	^ parameter isPatchParameter
		  ifTrue: [ patch at: parameter ]
		  ifFalse: [ controls at: parameter label ]
]

{ #category : 'parameters' }
PhTX81Z >> at: aParameterOrLabel put: aNumber [
	"set a patch parameter or a performance control, clamped to its range; answer the value set"

	| parameter value |
	parameter := aParameterOrLabel asTX81ZParameter.
	value := parameter clamp: aNumber.
	(self at: parameter) = value ifTrue: [ ^ value ].
	parameter isPatchParameter
		ifTrue: [ patch at: parameter put: value ]
		ifFalse: [ controls at: parameter label put: value ].
	port send: value to: parameter label.
	self announce: (PhTX81ZParameterChanged new
			 parameter: parameter;
			 value: value;
			 yourself).
	^ value
]

{ #category : 'accessing' }
PhTX81Z >> bank [

	^ bank
]

{ #category : 'accessing' }
PhTX81Z >> bank: aBank [
	"play the programs of aBank; the current sound stays until the next program change"

	bank := aBank.
	programIndex := nil
]

{ #category : 'private' }
PhTX81Z >> closeGateOf: aVoice [

	port send: 0 to: aVoice gateLabel
]

{ #category : 'lifecycle' }
PhTX81Z >> destroy [
	"free the engine; I cannot play again"

	self allNotesOff.
	port destroy
]

{ #category : 'initialization' }
PhTX81Z >> initializeOnPort: aPort voices: anInteger [

	self initialize.
	port := aPort.
	allocator := PhTX81ZVoiceAllocator voices: anInteger.
	announcer := Announcer new.
	lock := Mutex new.
	controls := Dictionary new.
	(PhTX81ZParameter all reject: [ :each | each isPatchParameter ]) do: [ :each |
		controls at: each label put: each defaultValue ].
	bank := PhTX81ZBank factory.
	programIndex := bank indexOfLabel: self class defaultProgram.
	patch := bank at: programIndex
]

{ #category : 'testing' }
PhTX81Z >> isRunning [

	^ port isRunning
]

{ #category : 'programs' }
PhTX81Z >> loadPatch: aPatch [
	"play a copy of aPatch, from the bank or not"

	self loadPatch: aPatch programIndex: nil
]

{ #category : 'private' }
PhTX81Z >> loadPatch: aPatch programIndex: anIntegerOrNil [

	patch := aPatch copy.
	programIndex := anIntegerOrNil.
	self sendPatch.
	self announce: (PhTX81ZPatchLoaded new
			 patch: patch copy;
			 programIndex: programIndex;
			 yourself)
]

{ #category : 'programs' }
PhTX81Z >> nextProgram [

	self program: (bank indexAfter: (programIndex ifNil: [ 0 ]))
]

{ #category : 'notes' }
PhTX81Z >> noteOff: aNote [
	"release aNote, or leave it to the sustain pedal"

	lock critical: [ (allocator noteOff: aNote) do: [ :each | self closeGateOf: each ] ]
]

{ #category : 'notes' }
PhTX81Z >> noteOn: aNote velocity: aMidiVelocity [
	"play the MIDI note aNote (0-127) at aMidiVelocity (1-127, 0 is a note-off, as in MIDI); answer the voice playing it"

	aMidiVelocity <= 0 ifTrue: [
		self noteOff: aNote.
		^ nil ].
	^ lock critical: [
		  | voice |
		  voice := allocator
			           noteOn: ((aNote max: 0) min: 127)
			           velocity: ((aMidiVelocity min: 127) / 127) asFloat.
		  port
			  send: voice note to: voice keyLabel;
			  send: voice velocity to: voice velocityLabel;
			  send: voice serial to: voice gateLabel.
		  voice ]
]

{ #category : 'ui' }
PhTX81Z >> open [
	"open my panel in a window"

	^ PhTX81ZPanel openOn: self
]

{ #category : 'parameters' }
PhTX81Z >> operator: anOperator at: aShortLabel [

	^ self at: (PhTX81ZParameter operator: anOperator named: aShortLabel)
]

{ #category : 'parameters' }
PhTX81Z >> operator: anOperator at: aShortLabel put: aNumber [

	^ self at: (PhTX81ZParameter operator: anOperator named: aShortLabel) put: aNumber
]

{ #category : 'accessing' }
PhTX81Z >> patch [
	"a copy of the sound I play"

	^ patch copy
]

{ #category : 'programs' }
PhTX81Z >> patchName: aString [
	"rename the patch I play (10 characters, as on the hardware); the sound stays"

	| name |
	name := aString size > 10
		        ifTrue: [ aString first: 10 ]
		        ifFalse: [ aString ].
	name = patch name ifTrue: [ ^ self ].
	patch name: name.
	self announce: (PhTX81ZPatchRenamed new
			 name: name;
			 yourself)
]

{ #category : 'parameters' }
PhTX81Z >> pitchBend [

	^ self at: PhTX81ZParameter pitchBend
]

{ #category : 'parameters' }
PhTX81Z >> pitchBend: aNumberOfSemitones [
	"-2 to 2 semitones, as the TX81Z's wheel"

	^ self at: PhTX81ZParameter pitchBend put: aNumberOfSemitones
]

{ #category : 'notes' }
PhTX81Z >> playNote: aNote velocity: aMidiVelocity duration: aDuration [
	"play aNote now and release it after aDuration, without blocking the caller"

	self noteOn: aNote velocity: aMidiVelocity.
	[
	aDuration wait.
	self noteOff: aNote ] fork
]

{ #category : 'accessing' }
PhTX81Z >> port [

	^ port
]

{ #category : 'programs' }
PhTX81Z >> previousProgram [

	self program: (bank indexBefore: (programIndex ifNil: [ 1 ]))
]

{ #category : 'printing' }
PhTX81Z >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; nextPutAll: patch displayName; nextPut: $)
]

{ #category : 'programs' }
PhTX81Z >> program: anIndexOrLabel [
	"load a program of the bank, by number (1-128) or label ('A01'-'D32'); the volume stays, as on the TX81Z"

	| index |
	index := anIndexOrLabel isString
		         ifTrue: [ bank indexOfLabel: anIndexOrLabel ]
		         ifFalse: [ anIndexOrLabel ].
	self loadPatch: (bank at: index) programIndex: index
]

{ #category : 'programs' }
PhTX81Z >> programIndex [
	"the bank position of the patch I play, nil if it is not from the bank"

	^ programIndex
]

{ #category : 'private' }
PhTX81Z >> sendAll [

	self sendPatch.
	controls keysAndValuesDo: [ :label :value | port send: value to: label ]
]

{ #category : 'private' }
PhTX81Z >> sendPatch [

	patch valuesDo: [ :parameter :value | port send: value to: parameter label ]
]

{ #category : 'lifecycle' }
PhTX81Z >> start [
	"start the engine (compiling the DSP the first time) and send it the whole sound"

	port start.
	self sendAll
]

{ #category : 'lifecycle' }
PhTX81Z >> stop [

	self allNotesOff.
	port stop
]

{ #category : 'notes' }
PhTX81Z >> sustain: aBoolean [
	"the sustain pedal: while down, released notes keep their gate open"

	lock critical: [ (allocator sustain: aBoolean) do: [ :each | self closeGateOf: each ] ]
]

{ #category : 'announcements' }
PhTX81Z >> unsubscribe: aSubscriber [

	announcer unsubscribe: aSubscriber
]

{ #category : 'accessing' }
PhTX81Z >> voiceCount [

	^ allocator voiceCount
]

{ #category : 'parameters' }
PhTX81Z >> volume [

	^ self at: PhTX81ZParameter volume
]

{ #category : 'parameters' }
PhTX81Z >> volume: aNumberOfDecibels [
	"-48 to 0 dB"

	^ self at: PhTX81ZParameter volume put: aNumberOfDecibels
]

{ #category : 'announcements' }
PhTX81Z >> when: anAnnouncementClass send: aSelector to: aSubscriber [

	^ announcer when: anAnnouncementClass send: aSelector to: aSubscriber
]
