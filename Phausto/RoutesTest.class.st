"
Tests of the Phausto port of routes.lib (PhRoute subclasses). One test per function checks that the default instance gives a valid DSP with the number of inputs and outputs measured with the Faust compiler; the others cover the Faust code, setters, inputs and the size checks (wrong sizes must never reach libfaust).
"
Class {
	#name : 'RoutesTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto',
	#tag : 'Tests'
}

{ #category : 'tests - dsp' }
RoutesTest >> testBitonicSortAsDsp [

	| dsp |
	dsp := PhBitonicSort new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testBitonicSortIdxAsDsp [

	| dsp |
	dsp := PhBitonicSortIdx new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testBubbleSortAsDsp [

	| dsp |
	dsp := PhBubbleSort new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testButterflyAsDsp [

	| dsp |
	dsp := PhButterfly new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests' }
RoutesTest >> testConcreteClasses [

	self assert: PhRoute concreteClasses size equals: 13.
	self deny: (PhRoute concreteClasses includes: PhRoute).
	self deny: (PhPmFunction concreteClasses includes: PhCross).
	self assert: PhPmFunction concreteClasses size equals: 150
]

{ #category : 'tests - dsp' }
RoutesTest >> testCross1nAsDsp [

	| dsp |
	dsp := PhCross1n new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testCross2AsDsp [

	| dsp |
	dsp := PhCross2 new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testCrossAsDsp [

	| dsp |
	dsp := PhCross new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 3.
	self assert: dsp numberOfOutputs equals: 3.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testCrossNMAsDsp [

	| dsp |
	dsp := PhCrossNM new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 5.
	self assert: dsp numberOfOutputs equals: 5.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testCrossn1AsDsp [

	| dsp |
	dsp := PhCrossn1 new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testCrossnnAsDsp [

	| dsp |
	dsp := PhCrossnn new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests' }
RoutesTest >> testCrossnnKeepsN [

	| route |
	route := PhCrossnn new n: 3; yourself.
	self assert: route n equals: 3.
	self assert: route busSize equals: 3.
	self assert: route faustExpression equals: 'ro.crossnn(3)'
]

{ #category : 'tests' }
RoutesTest >> testFaustExpressions [

	self assert: PhCross new faustExpression equals: 'ro.cross(3)'.
	self assert: PhCross2 new faustExpression equals: 'ro.cross2'.
	self assert: (PhCrossNM new firstBusSize: 1; secondBusSize: 4; yourself) faustExpression equals: 'ro.crossNM(1, 4)'.
	self assert: (PhInterleave new rowLength: 3; yourself) faustExpression equals: 'ro.interleave(3, 2)'.
	self assert: PhRecursivize new faustExpression equals: 'ro.recursivize(*(0.5), *(0.3))'.
	self assert: (PhBitonicSort new faustExpression beginsWith: '(bitonicSort(4) with {').
	self assert: (PhBitonicSortIdx new faustExpression beginsWith: '(bitonicSortIdx(4) with {')
]

{ #category : 'tests - dsp' }
RoutesTest >> testHadamardAsDsp [

	| dsp |
	dsp := PhHadamard new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testInputAsDsp [

	| dsp |
	dsp := (SineOsc new , SineOsc new => (PhButterfly new numberOfSignals: 2)) asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 0.
	self assert: dsp numberOfOutputs equals: 2.
	dsp destroy
]

{ #category : 'tests' }
RoutesTest >> testInputWithComma [

	| route |
	route := SineOsc new , SineOsc new , SineOsc new => PhCross new.
	self assert: route class equals: PhCross.
	self assert: (route faustExpression endsWith: ' : ro.cross(3)')
]

{ #category : 'tests - dsp' }
RoutesTest >> testInterleaveAsDsp [

	| dsp |
	dsp := PhInterleave new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 4.
	self assert: dsp numberOfOutputs equals: 4.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testRecursivizeAsDsp [

	| dsp |
	dsp := PhRecursivize new asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfInputs equals: 2.
	self assert: dsp numberOfOutputs equals: 2.
	dsp destroy
]

{ #category : 'tests - dsp' }
RoutesTest >> testRecursivizeWithRoutes [

	| route dsp |
	route := PhRecursivize new
		         forward: (PhCross new numberOfSignals: 2);
		         feedback: '*(0.5)';
		         yourself.
	self assert: route faustExpression equals: 'ro.recursivize(ro.cross(2), *(0.5))'.
	dsp := route asDsp.
	self deny: dsp isNull.
	self assert: dsp numberOfOutputs equals: 2.
	dsp destroy
]

{ #category : 'tests' }
RoutesTest >> testRouteIntoRoute [

	| route |
	route := PhCross new => (PhBubbleSort new numberOfSignals: 3).
	self assert: route class equals: PhBubbleSort.
	self assert: route faustExpression equals: 'ro.cross(3) : ro.bubbleSort(3)'
]

{ #category : 'tests' }
RoutesTest >> testSetters [

	| route |
	route := PhHadamard new numberOfSignals: 8; yourself.
	self assert: route numberOfSignals equals: 8.
	self assert: route faustExpression equals: 'ro.hadamard(8)'.
	route numberOfSignals: 'N'.
	self assert: route faustExpression equals: 'ro.hadamard(N)'
]

{ #category : 'tests' }
RoutesTest >> testWrongSizesAreRefusedBeforeCompiling [

	self should: [ (PhHadamard new numberOfSignals: 6) faustExpression ] raise: Error.
	self should: [ (PhBitonicSort new numberOfSignals: 3) faustExpression ] raise: Error.
	self should: [ (PhButterfly new numberOfSignals: 3) faustExpression ] raise: Error.
	self should: [ (PhCross new numberOfSignals: 0) faustExpression ] raise: Error.
	self should: [ (PhCrossNM new secondBusSize: 1.5) faustExpression ] raise: Error.
	self should: [ (PhInterleave new rowLength: -1) asBox ] raise: Error
]
