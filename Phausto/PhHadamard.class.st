"
Hadamard matrix of size N = 2^k: every output is a sum and difference of all the inputs. Used as the mixing matrix of feedback delay network reverbs.

Faust: `ro.hadamard` (N in / N out)

## Parameters
**numberOfSignals:** N = 2^k, the size of the matrix (power of two Integer constant)

## Example
```language=Pharo
(PhHadamard new numberOfSignals: 8) faustExpression. ""'ro.hadamard(8)'""
```
"
Class {
	#name : 'PhHadamard',
	#superclass : 'PhRoute',
	#instVars : [
		'numberOfSignals'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhHadamard class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#numberOfSignals -> 'N = 2^k, the size of the matrix (power of two Integer constant)') }
]

{ #category : 'faust' }
PhHadamard class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #numberOfSignals )
]

{ #category : 'faust' }
PhHadamard class >> faustName [

	^ 'hadamard'
]

{ #category : 'initialization' }
PhHadamard >> initializeArguments [

	numberOfSignals := 4
]

{ #category : 'accessing' }
PhHadamard >> numberOfSignals [

	^ numberOfSignals
]

{ #category : 'accessing' }
PhHadamard >> numberOfSignals: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhHadamard >> validateArguments [

	self validatePowerOfTwo: numberOfSignals named: 'numberOfSignals'
]
