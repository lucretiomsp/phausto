"
The synth loaded a whole patch: every patch parameter may have changed. `programIndex` is its bank position, or nil for a patch that is not from the bank.
"
Class {
	#name : 'PhTX81ZPatchLoaded',
	#superclass : 'PhTX81ZAnnouncement',
	#instVars : [
		'patch',
		'programIndex'
	],
	#category : 'PhTX81Z-Synth',
	#package : 'PhTX81Z',
	#tag : 'Synth'
}

{ #category : 'accessing' }
PhTX81ZPatchLoaded >> patch [

	^ patch
]

{ #category : 'accessing' }
PhTX81ZPatchLoaded >> patch: aPatch [

	patch := aPatch
]

{ #category : 'accessing' }
PhTX81ZPatchLoaded >> programIndex [

	^ programIndex
]

{ #category : 'accessing' }
PhTX81ZPatchLoaded >> programIndex: anIntegerOrNil [

	programIndex := anIntegerOrNil
]
