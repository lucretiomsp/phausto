"
Tests of the Dx7 unit generators (Faust dx7 library 2.0 in librariesBundle/faustLibs/dx7). Each DSP test compiles one class; Dx7Algorithm is compiled for one algorithm only, since every one takes a few seconds.
"
Class {
	#name : 'Dx7Test',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto',
	#tag : 'Tests'
}

{ #category : 'tests' }
Dx7Test >> testAlgorithmAsDsp [

	self deny: (Dx7Algorithm algorithm: 5) asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testAlgorithmCode [

	(1 to: 32) do: [ :n |
			| dx |
			dx := Dx7Algorithm algorithm: n.
			self assert: dx algorithm equals: n.
			self assert: dx processExpression equals: 'process = dx.algorithm(' , n printString , ');' ]
]

{ #category : 'tests' }
Dx7Test >> testAlgorithmDefaultsToOne [

	self assert: Dx7Algorithm new algorithm equals: 1
]

{ #category : 'tests' }
Dx7Test >> testAlgorithmRejectsOutOfRange [

	self should: [ Dx7Algorithm algorithm: 0 ] raise: Error.
	self should: [ Dx7Algorithm algorithm: 33 ] raise: Error.
	self should: [ Dx7Algorithm algorithm: 2.5 ] raise: Error
]

{ #category : 'tests' }
Dx7Test >> testEnvAsDsp [

	self deny: Dx7Env new asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testFeedbackScaleAsDsp [

	self deny: (Dx7FeedbackScale new feedback: 5) asDsp isNull.
	self deny: (Dx7FeedbackScale forAlgorithm: 32) asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testFeedbackScaleVariant [

	self assert: Dx7FeedbackScale new processExpression equals: 'process = dx.fdbkscalef;'.
	#( 4 6 32 ) do: [ :n | self assert: (Dx7FeedbackScale forAlgorithm: n) processExpression equals: 'process = dx.fdbkscalef2;' ].
	self assert: (Dx7FeedbackScale forAlgorithm: 5) processExpression equals: 'process = dx.fdbkscalef;'
]

{ #category : 'tests' }
Dx7Test >> testLfoAsDsp [

	| lfo |
	lfo := Dx7Lfo new.
	self assert: lfo numberOfOutputs equals: 2.
	self deny: lfo asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testOpAsDsp [

	self deny: Dx7Op new asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testOpLabelsAreUnique [

	| params labels |
	params := Dx7Op new uiParameters.
	labels := params values collect: [ :p | p label ].
	self assert: labels asSet size equals: params size
]

{ #category : 'tests' }
Dx7Test >> testOpSetter [

	| op |
	op := Dx7Op new.
	op
		outLevel: 70;
		lfoPitchModSens: 5.
	self deny: op asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testPitchEnvAsDsp [

	self deny: (Dx7PitchEnv new level1: 99) asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testVolumeEnvAsDsp [

	self deny: (Dx7VolumeEnv new outLevel: 80) asDsp isNull
]

{ #category : 'tests' }
Dx7Test >> testVolumeEnvLabelsAreUnique [

	| params labels |
	params := Dx7VolumeEnv new uiParameters.
	labels := params values collect: [ :p | p label ].
	self assert: labels asSet size equals: params size
]
