"
Create a stereo recursion from two arbitrary processors p and q: the inputs plus the feedback go through p, its outputs come back through q.
With 1-in/1-out processors each channel gets its own copy (sp.stereoize).

Faust: `ro.recursivize` (2 in / 2 out)

## Parameters
**forward:** p, the forward processor (raw Faust code, a route or any 1-in/1-out or 2-in/2-out Faust function object)
**feedback:** q, the feedback processor (raw Faust code, a route or any 1-in/1-out or 2-in/2-out Faust function object)

## Example
```language=Pharo
rec := (SineOsc new freq: 220) , (SineOsc new freq: 330) => (PhRecursivize new forward: 'fi.lowpass(2, 2000)'; feedback: '@(4800) : *(0.6)').
rec asDsp.
```
"
Class {
	#name : 'PhRecursivize',
	#superclass : 'PhRoute',
	#instVars : [
		'forward',
		'feedback'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhRecursivize class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#forward -> 'p, the forward processor (raw Faust code, a route or any 1-in/1-out or 2-in/2-out Faust function object)').
		  (#feedback -> 'q, the feedback processor (raw Faust code, a route or any 1-in/1-out or 2-in/2-out Faust function object)') }
]

{ #category : 'faust' }
PhRecursivize class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #forward #feedback )
]

{ #category : 'faust' }
PhRecursivize class >> faustName [

	^ 'recursivize'
]

{ #category : 'accessing' }
PhRecursivize >> feedback [

	^ feedback
]

{ #category : 'accessing' }
PhRecursivize >> feedback: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'accessing' }
PhRecursivize >> forward [

	^ forward
]

{ #category : 'accessing' }
PhRecursivize >> forward: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhRecursivize >> initializeArguments [

	forward := '*(0.5)'.
	feedback := '*(0.3)'
]
