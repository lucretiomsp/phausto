"
Swap the two middle signals of four: (a, b, c, d) -> (a, c, b, d). Kept by Faust for compatibility with some old misceffects.lib functions.

Faust: `ro.cross2` (4 in / 4 out)

## Example
```language=Pharo
PhCross2 new faustExpression. ""'ro.cross2'""
```
"
Class {
	#name : 'PhCross2',
	#superclass : 'PhRoute',
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhCross2 class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #(  )
]

{ #category : 'faust' }
PhCross2 class >> faustName [

	^ 'cross2'
]
