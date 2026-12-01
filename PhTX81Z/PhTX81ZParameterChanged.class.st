"
One parameter of the synth took a new value (a patch parameter or a performance control).
"
Class {
	#name : 'PhTX81ZParameterChanged',
	#superclass : 'PhTX81ZAnnouncement',
	#instVars : [
		'parameter',
		'value'
	],
	#category : 'PhTX81Z-Synth',
	#package : 'PhTX81Z',
	#tag : 'Synth'
}

{ #category : 'accessing' }
PhTX81ZParameterChanged >> parameter [

	^ parameter
]

{ #category : 'accessing' }
PhTX81ZParameterChanged >> parameter: aParameter [

	parameter := aParameter
]

{ #category : 'accessing' }
PhTX81ZParameterChanged >> value [

	^ value
]

{ #category : 'accessing' }
PhTX81ZParameterChanged >> value: aNumber [

	value := aNumber
]
