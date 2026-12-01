"
I choose the voice a new note plays on (a Strategy of `PhTX81ZVoiceAllocator`).

Template method: `voiceFrom:` takes a free voice chosen by `chooseAmong:` (my subclasses' rule), or, when every voice is busy, steals one with `stealFrom:`: the oldest note, sustained notes before held ones.
"
Class {
	#name : 'PhTX81ZAllocationPolicy',
	#superclass : 'Object',
	#category : 'PhTX81Z-Voices',
	#package : 'PhTX81Z',
	#tag : 'Voices'
}

{ #category : 'testing' }
PhTX81ZAllocationPolicy class >> isAbstract [

	^ self == PhTX81ZAllocationPolicy
]

{ #category : 'choosing' }
PhTX81ZAllocationPolicy >> chooseAmong: aCollectionOfFreeVoices [

	^ self subclassResponsibility
]

{ #category : 'choosing' }
PhTX81ZAllocationPolicy >> stealFrom: aCollectionOfVoices [
	"no voice is free: the oldest sustained note, else the oldest held one"

	| sustained |
	sustained := aCollectionOfVoices select: [ :each | each isSustained ].
	^ (sustained ifEmpty: [ aCollectionOfVoices ]) detectMin: [ :each | each startedAt ]
]

{ #category : 'choosing' }
PhTX81ZAllocationPolicy >> voiceFrom: aCollectionOfVoices [

	| free |
	free := aCollectionOfVoices select: [ :each | each isFree ].
	^ free
		  ifEmpty: [ self stealFrom: aCollectionOfVoices ]
		  ifNotEmpty: [ self chooseAmong: free ]
]
