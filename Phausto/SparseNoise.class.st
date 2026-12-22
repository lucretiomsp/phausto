"
Sparse noise generator. Random impulses in the amplitude range -1 to 1 are generated at an average rate of _frequency_ impulses per second.


##Parameter
**frequency:** average frequency of noise impulses per second


"
Class {
	#name : 'SparseNoise',
	#superclass : 'Noise',
	#traits : 'PhFrequencySetter',
	#classTraits : 'PhFrequencySetter classTrait',
	#instVars : [
		'frequency'
	],
	#category : 'Phausto-Noises',
	#package : 'Phausto',
	#tag : 'Noises'
}

{ #category : 'converting' }
SparseNoise >> asBox [

	| intermediateBox finalBox |
	intermediateBox := super asBox.
	finalBox := self frequency asBox connectTo: intermediateBox.
	^ finalBox * self uLevel asBox
]

{ #category : 'accessing' }
SparseNoise >> frequency [ 

^ frequency
]

{ #category : 'initialization' }
SparseNoise >> initialize [

	super initialize.
	frequency := PhSlider new label: self label , 'Frequency' values: #(18 10 800 0.1).
	processExpression := 'process = no.sparse_noise;'
]
