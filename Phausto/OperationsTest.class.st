Class {
	#name : 'OperationsTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto',
	#tag : 'Tests'
}

{ #category : 'tests' }
OperationsTest >> testPatchedRecursionAsDsp [
	"source => (forward ~ feedback) is source : (forward ~ feedback)"

	| echo dsp |
	echo := (PhSmoothDelay new input: (PhAdder new
			          inputL: Wire new;
			          inputR: Wire new)) ~ (PhMultiplicator new
		         inputL: Wire new;
		         inputR: (PhHSlider new
				          label: 'feedback'
				          init: 0.5
				          min: 0
				          max: 1.09
				          step: 0.01)).
	dsp := (PinkNoise new => echo) asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 0.
	self assert: dsp numberOfOutputs equals: 1
]

{ #category : 'tests' }
OperationsTest >> testPhAdderAsDsp [

	self deny: PhAdder new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhDividerAsDsp [

	self deny: PhDivider new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhMergeOperationAsDsp [

	self deny: PhMergeOperation new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhModulorAsDsp [

	self deny: PhModulor new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhMultiplicatorAsDsp [

	self deny: PhMultiplicator new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhPowerAsDsp [

	self deny: PhPower new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhRecursiveOperationAsDsp [

	self deny: PhRecursiveOperation new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhSplitOperationAsDsp [

	self deny: PhSplitOperation new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhSubtractorAsDsp [

	self deny: PhSubtractor new asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testPhZeroListAsDsp [


| zeroList |
zeroList := PhZeroList new addAll: {  SineOsc new . SquareOsc new }.
	self deny: zeroList asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testSum3UgensAsDsp [


| sum |
sum := SquareOsc new + TriOsc  new + SineOsc  new.
	self deny: sum asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testTildeFeedbackDelayAsDsp [
	"(+ : de.sdelay(N, interp, dtime)) ~ *(fback)"

	| echo dsp |
	echo := (PhSmoothDelay new input: (PhAdder new
			          inputL: Wire new;
			          inputR: Wire new)) ~ (PhMultiplicator new
		         inputL: Wire new;
		         inputR: (PhHSlider new
				          label: 'feedback'
				          init: 0.5
				          min: 0
				          max: 1.09
				          step: 0.01)).
	dsp := echo asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 1.
	self assert: dsp numberOfOutputs equals: 1
]

{ #category : 'tests' }
OperationsTest >> testTildeRecordsTheOperation [
	"~ only records forward and feedback, no box is made before asBox"

	| forward feedback recursion |
	forward := PhAdder new
		           inputL: Wire new;
		           inputR: Wire new.
	feedback := PhMultiplicator new
		            inputL: Wire new;
		            inputR: 0.5 asBox.
	recursion := forward ~ feedback.
	self assert: recursion class equals: PhRecursiveOperation.
	self assert: recursion forward identicalTo: forward.
	self assert: recursion feedback identicalTo: feedback.
	self assert: recursion input isNil
]

{ #category : 'tests' }
OperationsTest >> testUGenMultipleParalleCompositionAsDsp [

	| composite |
	composite := SquareOsc new , SineOsc new , TriOsc  new.
	self deny: composite asDsp isNull
]

{ #category : 'tests' }
OperationsTest >> testUGenSimpleParalleCompositionAsDsp [

	| composite |
	composite := SquareOsc  new , SineOsc new .
	self deny: composite asDsp isNull
]
