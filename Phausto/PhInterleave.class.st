"
Interleave R x C cables from column order to row order: transposes the input C x R matrix, the first R inputs being the first row.
input: x(0), x(1), x(2) ..., x(row*col-1)
output: x(0+0*row), x(0+1*row), x(0+2*row), ..., x(1+0*row), x(1+1*row), x(1+2*row), ...

Faust: `ro.interleave` (R*C in / R*C out)

## Parameters
**rowLength:** R, the row length (Integer constant)
**columnLength:** C, the column length (Integer constant)

## Example
```language=Pharo
""left, right, left, right -> left, left, right, right""
(PhInterleave new rowLength: 2; columnLength: 2) faustExpression. ""'ro.interleave(2, 2)'""
```
"
Class {
	#name : 'PhInterleave',
	#superclass : 'PhRoute',
	#instVars : [
		'rowLength',
		'columnLength'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhInterleave class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#rowLength -> 'R, the row length (Integer constant)').
		  (#columnLength -> 'C, the column length (Integer constant)') }
]

{ #category : 'faust' }
PhInterleave class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #rowLength #columnLength )
]

{ #category : 'faust' }
PhInterleave class >> faustName [

	^ 'interleave'
]

{ #category : 'accessing' }
PhInterleave >> columnLength [

	^ columnLength
]

{ #category : 'accessing' }
PhInterleave >> columnLength: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'initialization' }
PhInterleave >> initializeArguments [

	rowLength := 2.
	columnLength := 2
]

{ #category : 'accessing' }
PhInterleave >> rowLength [

	^ rowLength
]

{ #category : 'accessing' }
PhInterleave >> rowLength: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhInterleave >> validateArguments [

	self validate: rowLength named: 'rowLength' atLeast: 1.
	self validate: columnLength named: 'columnLength' atLeast: 1
]
