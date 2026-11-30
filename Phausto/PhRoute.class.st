"
I am the abstract superclass of the Phausto port of the Faust routing library (routes.lib, `ro.`): one subclass per function.
Routes cross, interleave, mix and sort N parallel signals. Their sizes are compile-time constants (Integers), so, like the physical models, I write my Faust code as text: `ro.cross(3)`.

Wire N signals into a route with `,` and `=>` (or `input:`), and give the result to asDsp: a route with N outputs makes a DSP with N output channels. Do not use `stereo` on routes with more than 2 outputs.

```language=Pharo
route := (SineOsc new freq: 200) , (SineOsc new freq: 300) , (SineOsc new freq: 400) => PhCross new.
route faustExpression.
dsp := route asDsp.
```

A route without input keeps its inputs open, so it can sit inside a larger Faust expression or be used as a processor argument (see PhRecursivize).
Sizes are checked before compiling: a wrong size signals an Error instead of reaching libfaust.

Run `PhRoute concreteClasses` for the list.

**Do not use this superclass directly; it exists only for grouping and establishing a basic inheritance chain. Use one of its subclasses instead.**
"
Class {
	#name : 'PhRoute',
	#superclass : 'PhFaustFunction',
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhRoute class >> faustPrefix [

	^ 'ro'
]

{ #category : 'faust' }
PhRoute >> faustCall [
	"check my constant sizes before writing them: a wrong size would only fail inside libfaust"

	self validateArguments.
	^ super faustCall
]

{ #category : 'validating' }
PhRoute >> validate: aValue named: aString atLeast: anInteger [
	"a size written as a Number must be an Integer >= anInteger; a String (raw Faust code) is not checked"

	aValue isString ifTrue: [ ^ self ].
	(aValue isInteger and: [ aValue >= anInteger ]) ifFalse: [
		self error: self class name , ': ' , aString , ' must be an Integer >= ' , anInteger printString , ', not ' , aValue printString ]
]

{ #category : 'validating' }
PhRoute >> validateArguments [
	"Subclasses check their sizes here (see validate:named:atLeast:, validatePowerOfTwo:named:, validateEven:named:)"

]

{ #category : 'validating' }
PhRoute >> validateEven: aValue named: aString [

	self validate: aValue named: aString atLeast: 2.
	(aValue isInteger and: [ aValue even not ]) ifTrue: [
		self error: self class name , ': ' , aString , ' must be even, not ' , aValue printString ]
]

{ #category : 'validating' }
PhRoute >> validatePowerOfTwo: aValue named: aString [

	self validate: aValue named: aString atLeast: 2.
	(aValue isInteger and: [ (aValue bitAnd: aValue - 1) ~= 0 ]) ifTrue: [
		self error: self class name , ': ' , aString , ' must be a power of two, not ' , aValue printString ]
]
