"
I am the abstract superclass of the Phausto ports of whole Faust libraries, written as Faust code (text) instead of connected Boxes:
- PhPmFunction: physmodels.lib (pm.)
- PhRoute: routes.lib (ro.)

Each concrete subclass stands for one Faust function: it knows the library prefix (class side `faustPrefix`), the function name (class side `faustName`) and keeps the Faust arguments in slots listed, in the Faust order, by `argumentNames`.
Writing text keeps constant (structural) arguments constant (`ro.cross(3)`, `pm.waveguide(1024, ...)`), lets Faust pattern-match its arguments (`pm.chain(a : b)`) and keeps the argument order unambiguous.

An argument can be a Number, a UI primitive (PhHSlider, PhButton...), any UnitGenerator or Box, another Faust function object, a String of raw Faust code (`'*(-1)'`) or a collection (a Faust list).
Every argument has a getter and a `<paramSetter>` setter: a Number sets the initial value of a UI widget (or replaces a constant), a Symbol relabels it, anything else replaces it.
When `input` is set, it is wired in front of the function (`input : ro.cross(3)`).

If libfaust cannot compile my code, `asBox` signals an Error instead of handing a null Box to `asDsp`.

"
Class {
	#name : 'PhFaustFunction',
	#superclass : 'UnitGenerator',
	#instVars : [
		'input'
	],
	#category : 'Phausto-ToolKit',
	#package : 'Phausto',
	#tag : 'ToolKit'
}

{ #category : 'faust' }
PhFaustFunction class >> argumentDescriptions [
	"argument name -> description, from the physmodels.lib documentation"

	^ Dictionary new
]

{ #category : 'faust' }
PhFaustFunction class >> argumentNames [
	"The slots holding my Faust arguments, in the order of the Faust signature"

	^ #(  )
]

{ #category : 'instance creation' }
PhFaustFunction class >> concreteClasses [
	"all the physmodels.lib functions available in Phausto"

	^ (self allSubclasses reject: [ :each | each isAbstract ]) sorted: [ :a :b | a name <= b name ]
]

{ #category : 'faust' }
PhFaustFunction class >> faustName [
	"The name of the Faust library function I stand for, without the library prefix. nil for abstract classes"

	^ nil
]

{ #category : 'faust' }
PhFaustFunction class >> faustPrefix [
	"The prefix of the Faust library of my functions (pm, ro...), without the dot. nil for abstract classes"

	^ nil
]

{ #category : 'testing' }
PhFaustFunction class >> isAbstract [

	^ self faustName isNil or: [ self faustPrefix isNil ]
]

{ #category : 'accessing' }
PhFaustFunction >> argumentNames [

	^ self class argumentNames
]

{ #category : 'converting' }
PhFaustFunction >> asBox [
	"my Faust code compiled by libfaust. A null Box (Faust could not compile the code) must never reach asDsp: it crashes the VM"

	| box |
	box := super asBox.
	(box isNil or: [ box isNull ]) ifTrue: [
		^ self error: 'Faust could not compile ' , self processExpression ].
	^ box
]

{ #category : 'faust' }
PhFaustFunction >> asFaustArgument [

	^ input
		  ifNil: [ self faustExpression ]
		  ifNotNil: [ '(' , self faustExpression , ')' ]
]

{ #category : 'faust' }
PhFaustFunction >> faustArguments [
	"my Faust arguments in the order of the Faust signature: Numbers, Strings of Faust code, collections (Faust lists), UI primitives, boxes or UnitGenerators"

	^ self argumentNames collect: [ :each | self instVarNamed: each ]
]

{ #category : 'faust' }
PhFaustFunction >> faustCall [
	"prefix.name(arg1, arg2, ...) - the arguments are written as Faust code, so constant (structural) arguments stay constant and blocks can be composed and pattern matched by Faust"

	| arguments |
	arguments := self faustArguments.
	arguments isEmpty ifTrue: [ ^ self faustPrefix , '.' , self faustName ].
	^ String streamContents: [ :stream |
		  stream << self faustPrefix << '.' << self faustName << '('.
		  arguments
			  do: [ :each | stream << each asFaustArgument ]
			  separatedBy: [ stream << ', ' ].
		  stream << ')' ]
]

{ #category : 'faust' }
PhFaustFunction >> faustExpression [
	"my Faust code; when I have an input it is wired in front of me with the sequential operator"

	^ input
		  ifNil: [ self faustCall ]
		  ifNotNil: [ input asFaustArgument , ' : ' , self faustCall ]
]

{ #category : 'accessing' }
PhFaustFunction >> faustName [

	^ self class faustName
]

{ #category : 'accessing' }
PhFaustFunction >> faustPrefix [

	^ self class faustPrefix
]

{ #category : 'initialization' }
PhFaustFunction >> initialize [

	super initialize.
	self initializeArguments.
	self initializeNestedLabels.
	self initializeArgumentControlParameters
]

{ #category : 'initialization' }
PhFaustFunction >> initializeArgumentControlParameters [

	self argumentNames do: [ :each |
		| argument |
		argument := self instVarNamed: each.
		(argument isKindOf: UIPrimitive) ifTrue: [
			self controlParameters
				at: each asSymbol
				put: (argument
						 asControlParameterOfWidgetType: argument widgetType
						 description: (self class argumentDescriptions
								  at: each asSymbol
								  ifAbsent: [ each asString ])) ] ]
]

{ #category : 'initialization' }
PhFaustFunction >> initializeArguments [
	"Subclasses create the default values of their Faust arguments here"
]

{ #category : 'initialization' }
PhFaustFunction >> initializeNestedLabels [
	"Physical models nested as arguments are labelled after me.
	The excitation shares my label, so its trigger is <my label>Trigger, the name Coypu plays: PhSteelString new label: 'str' -> strTrigger.
	Any other nested model is labelled after me and the argument: PhEndChain + block -> PhEndChainBlock"

	self argumentNames do: [ :each |
		| argument |
		argument := self instVarNamed: each.
		(argument isKindOf: PhFaustFunction) ifTrue: [
			argument label: (each = #excitation
					 ifTrue: [ self label ]
					 ifFalse: [ self label , each capitalized ]) ] ]
]

{ #category : 'accessing' }
PhFaustFunction >> input [
	"the signal wired into my inputs (nil: my inputs stay open)"

	^ input
]

{ #category : 'accessing' }
PhFaustFunction >> input: aUnitGeneratorOrABox [

	<paramSetter>
	self paramSetter value: aUnitGeneratorOrABox
]

{ #category : 'accessing' }
PhFaustFunction >> label: aString [
	"relabel my UI parameters and the physical models nested in my arguments"

	super label: aString.
	self initializeNestedLabels
]

{ #category : 'helper' }
PhFaustFunction >> paramSetter [
	"Same contract as UnitGenerator>>paramSetter (the parameter name is the selector of the calling setter) but works for every kind of Faust argument:
	- a Number sets the initial value of a UI widget, or replaces a constant
	- a Symbol relabels a UI widget (or a nested physical model)
	- an Array of 4 numbers sets init, min, max and step of a UI widget
	- anything else (a UnitGenerator, a Box, a String of Faust code, a list...) replaces the argument"

	| argumentName |
	argumentName := thisContext sender method selector allButLast.
	^ [ :value | self setArgument: argumentName to: value ]
]

{ #category : 'connecting' }
PhFaustFunction >> patchedWith: aUnitGenerator [

	self input: aUnitGenerator
]

{ #category : 'faust' }
PhFaustFunction >> processExpression [

	^ 'process = ' , self faustExpression , ';'
]

{ #category : 'helper' }
PhFaustFunction >> setArgument: aString to: aValue [

	| current |
	current := self instVarNamed: aString.
	(current isKindOf: UIPrimitive) ifTrue: [
		aValue isNumber ifTrue: [ ^ current init: aValue ].
		aValue isSymbol ifTrue: [ ^ current label: aValue ].
		(aValue isArray and: [ aValue size = 4 and: [ aValue allSatisfy: [ :each | each isNumber ] ] ])
			ifTrue: [ ^ aValue asParam: aString forUGen: self ] ].
	(aValue isSymbol and: [ current isKindOf: PhFaustFunction ]) ifTrue: [ ^ current label: aValue ].
	self instVarNamed: aString put: aValue
]
