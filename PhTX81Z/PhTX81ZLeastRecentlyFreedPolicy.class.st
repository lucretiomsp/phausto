"
I take the voice freed longest ago, the rule of the Cmajor `std::voices::VoiceAllocator` the TX81Z example uses: a released note keeps ringing as long as possible. I am the default policy.
"
Class {
	#name : 'PhTX81ZLeastRecentlyFreedPolicy',
	#superclass : 'PhTX81ZAllocationPolicy',
	#category : 'PhTX81Z-Voices',
	#package : 'PhTX81Z',
	#tag : 'Voices'
}

{ #category : 'choosing' }
PhTX81ZLeastRecentlyFreedPolicy >> chooseAmong: aCollectionOfFreeVoices [
	"detectMin: keeps the first of equals: voices that never played go in index order"

	^ aCollectionOfFreeVoices detectMin: [ :each | each freedAt ]
]
