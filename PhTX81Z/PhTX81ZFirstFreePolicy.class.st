"
I take the free voice with the lowest index, the rule of Faust's `mydsp_poly` (the faust-tx81z JUCE plugin): simple and predictable, but a new note may cut the release of the last one.
"
Class {
	#name : 'PhTX81ZFirstFreePolicy',
	#superclass : 'PhTX81ZAllocationPolicy',
	#category : 'PhTX81Z-Voices',
	#package : 'PhTX81Z',
	#tag : 'Voices'
}

{ #category : 'choosing' }
PhTX81ZFirstFreePolicy >> chooseAmong: aCollectionOfFreeVoices [

	^ aCollectionOfFreeVoices detectMin: [ :each | each index ]
]
