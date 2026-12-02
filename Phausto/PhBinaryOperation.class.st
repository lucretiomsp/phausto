"
Super class for Phausto binary operations.
By default the two inputs are two Wires
These operations implemented in the toolkit keep the conversion into PhBoxes before Dsp cobversion
"
Class {
	#name : 'PhBinaryOperation',
	#superclass : 'UnitGenerator',
	#traits : 'PhInputSetter',
	#classTraits : 'PhInputSetter classTrait',
	#instVars : [
		'inputL',
		'inputR'
	],
	#category : 'Phausto-Operations',
	#package : 'Phausto',
	#tag : 'Operations'
}

{ #category : 'converting' }
PhBinaryOperation >> asBox [ 

^ self inputL asBox , self inputR asBox connectTo: super asBox
]

{ #category : 'as yet unclassified' }
PhBinaryOperation >> initialize [

	super initialize.
	inputL := Wire new.
	inputR := Wire new
]

{ #category : 'as yet unclassified' }
PhBinaryOperation >> inputL [

^ inputL
]

{ #category : 'as yet unclassified' }
PhBinaryOperation >> inputR [

^ inputR
]
