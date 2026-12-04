"
I am a convenience class to transform a Unit Generators graph into a DSP.

```lanugage=Pharo
dsp := SquareOsc new => PhTranspose new => PhDAC new.
```
"
Class {
	#name : 'PhDAC',
	#superclass : 'Object',
	#category : 'Phausto-DSP',
	#package : 'Phausto',
	#tag : 'DSP'
}

{ #category : 'connecting' }
PhDAC >> patchedWith: aUnitGeneratorGraph [

^ aUnitGeneratorGraph stereo asDsp.
]
