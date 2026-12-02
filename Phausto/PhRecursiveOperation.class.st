"
Convenience class for the Faust recursive composition (~): it keeps two UnitGenerators and turns them into PhBoxes only when asBox is sent, like PhSplitOperation and PhMergeOperation.

forward ~ feedback: the outputs of feedback come back, one sample later, into the first inputs of forward; the outputs of forward are the outputs of the whole. Usually made with UnitGenerator>>#~.

A feedback delay, (+ : de.sdelay(N, interp, dtime)) ~ *(fback) in Faust:

| delay echo |
delay := PhSmoothDelay new input: (PhAdder new inputL: Wire new; inputR: Wire new).
echo := delay ~ (PhMultiplicator new inputL: Wire new; inputR: (PhHSlider new label: 'feedback' init: 0.5 min: 0 max: 1.09 step: 0.01)).
(Noise new * 0.1) => echo.
"
Class {
	#name : 'PhRecursiveOperation',
	#superclass : 'UnitGenerator',
	#instVars : [
		'forward',
		'feedback',
		'input'
	],
	#category : 'Phausto-Operations',
	#package : 'Phausto',
	#tag : 'Operations'
}

{ #category : 'converting' }
PhRecursiveOperation >> asBox [
	"Faust recursive composition forward ~ feedback, preceded by input when one was patched in (input : (forward ~ feedback)). Every part stays a UnitGenerator until now, so they are all turned into boxes together, in the current lib context"

	| recursion |
	recursion := self forward asBox ~ self feedback asBox.
	self input ifNil: [ ^ recursion ].
	^ self input asBox connectTo: recursion
]

{ #category : 'accessing' }
PhRecursiveOperation >> feedback [

	^ feedback
]

{ #category : 'accessing' }
PhRecursiveOperation >> feedback: aUnitGenerator [
	"the block fed by the outputs of forward, its outputs go back (one sample later) into the first inputs of forward"

	feedback := aUnitGenerator
]

{ #category : 'accessing' }
PhRecursiveOperation >> forward [

	^ forward
]

{ #category : 'accessing' }
PhRecursiveOperation >> forward: aUnitGenerator [
	"the block whose outputs are the outputs of the recursion; its first inputs receive the feedback"

	forward := aUnitGenerator
]

{ #category : 'initialization' }
PhRecursiveOperation >> initialize [
	"Default: a one-pole integrator, (+) ~ *(0.5)"

	super initialize.
	forward := PhAdder new
		           inputL: Wire new;
		           inputR: Wire new.
	feedback := PhMultiplicator new
		            inputL: Wire new;
		            inputR: 0.5 asBox
]

{ #category : 'accessing' }
PhRecursiveOperation >> input [
	"the source sent into the free inputs of the recursion, nil when they are left open"

	^ input
]

{ #category : 'accessing' }
PhRecursiveOperation >> input: aUnitGenerator [

	input := aUnitGenerator
]

{ #category : 'connecting' }
PhRecursiveOperation >> patchedWith: aUnitGenerator [
	"aUnitGenerator => self: aUnitGenerator feeds the free inputs of the recursion"

	self input: aUnitGenerator
]
