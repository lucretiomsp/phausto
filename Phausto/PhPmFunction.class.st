"
I am the abstract superclass of the Phausto port of the Faust physical modeling library (physmodels.lib, `pm.`).
Each of my concrete subclasses stands for one Faust function: it knows the function name (class side `faustName`) and keeps the Faust arguments in slots listed, in the Faust order, by `argumentNames`.

I write my Faust code as text: `pm.openString(hslider(""PhOpenStringLength"", ...), ..., pm.impulseExcitation(button(...)))`.
So:
- constant (structural) arguments like `nMax` or `nModes` are real constants: give them a Number
- bidirectional blocks can be composed with `=>`: it writes `pm.chain(A : B : C)`, which the Faust compiler pattern matches. Between two bidirectional blocks `=>` is NOT the plain sequential operator: the waves travel in both directions

An argument can be a Number, a UI primitive (PhHSlider, PhButton...), any UnitGenerator or Box, another physical model, a String of raw Faust code (`'*(-1)'`) or a collection (a Faust list).
Every argument has a getter and a `<paramSetter>` setter: a Number sets the initial value of the UI widget, a Symbol relabels it, anything else replaces it.
When `input` is set, it is wired in front of the function (`input : pm.modeFilter(...)`).

## Examples

```language=Pharo
""a ready-to-play instrument""
(Marimba new freq: 220; trigger: (Pulsen new period: 0.3)) stereo asDsp.

""compose bidirectional blocks into a string and close the chain""
string := PhLStringRigidTermination new => (PhOpenString new length: 1.2) => PhRStringRigidTermination new.
string endChain stereo asDsp.

""filters, tables and models take their signal from their input: => wires it""
(PhStrike new => (PhModeFilter new freq: 330)) stereo asDsp.

""the Faust code I generate""
PhOpenString new faustExpression.
```

My generic machinery (arguments, setters, Faust code as text, input) lives in my superclass PhFaustFunction, shared with the routes (PhRoute).
"
Class {
	#name : 'PhPmFunction',
	#superclass : 'PhFaustFunction',
	#category : 'Phausto-PhysModels',
	#package : 'Phausto',
	#tag : 'PhysModels'
}

{ #category : 'faust' }
PhPmFunction class >> faustPrefix [

	^ 'pm'
]

{ #category : 'connecting' }
PhPmFunction >> => aUnitGenerator [
	"The ChucK operator, for physical models:
	- between two bidirectional blocks it builds a pm.chain: the waves travel in both directions, (nuts => string => bridge) endChain
	- into another physical model I become its input (Faust sequential operator), written as Faust code so constants and nesting keep working
	- otherwise as UnitGenerator>>=>"

	((self isKindOf: PhPmElement) and: [ aUnitGenerator isKindOf: PhPmElement ])
		ifTrue: [ ^ self chainWith: aUnitGenerator ].
	(aUnitGenerator isKindOf: PhFaustFunction) ifTrue: [
		aUnitGenerator patchedWith: self.
		^ aUnitGenerator ].
	^ super => aUnitGenerator
]

{ #category : 'composing' }
PhPmFunction >> endChain [
	"close the inputs and outputs of the receiver (a bidirectional block or a chain) except its main output"

	^ PhEndChain new block: self
]
