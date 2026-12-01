"
I am TX81Z::getWaveshape of the Cmajor patch, as copied in params.js to draw the waveforms: the level, from -1 to 1, of waveshape 1 to 8 at a phase (any number, wrapped to 0-1). The Faust program has its own, sample-exact version; I am for pictures (the LCD's waveform glyphs).

```
PhTX81ZWaveshape level: 3 phase: 0.25.
```
"
Class {
	#name : 'PhTX81ZWaveshape',
	#superclass : 'Object',
	#category : 'PhTX81Z-Model',
	#package : 'PhTX81Z',
	#tag : 'Model'
}

{ #category : 'computing' }
PhTX81ZWaveshape class >> level: aWaveshape phase: aPhase [

	| phase sin sin2 |
	phase := aPhase - aPhase floor.
	sin := [ :p | (p * 2 * Float pi) sin ].
	sin2 := [ :p | (p * 4 * Float pi) sin ].
	aWaveshape = 1 ifTrue: [ ^ sin value: phase ].
	aWaveshape = 2 ifTrue: [
		phase < 0.25 ifTrue: [ ^ (sin value: phase - 0.25) + 1 ].
		phase < 0.5 ifTrue: [ ^ (sin value: phase + 0.25) + 1 ].
		phase < 0.75 ifTrue: [ ^ (sin value: phase - 0.25) - 1 ].
		^ (sin value: phase + 0.25) - 1 ].
	aWaveshape = 3 ifTrue: [
		^ phase < 0.5
			  ifTrue: [ sin value: phase ]
			  ifFalse: [ 0 ] ].
	aWaveshape = 4 ifTrue: [
		phase < 0.25 ifTrue: [ ^ (sin value: phase - 0.25) + 1 ].
		phase < 0.5 ifTrue: [ ^ (sin value: phase + 0.25) + 1 ].
		^ 0 ].
	aWaveshape = 5 ifTrue: [
		^ phase < 0.5
			  ifTrue: [ sin value: 2 * phase ]
			  ifFalse: [ 0 ] ].
	aWaveshape = 6 ifTrue: [
		phase < 0.125 ifTrue: [ ^ (sin2 value: phase - 0.125) + 1 ].
		phase < 0.25 ifTrue: [ ^ (sin2 value: phase + 0.125) + 1 ].
		phase < 0.375 ifTrue: [ ^ (sin2 value: phase - 0.125) - 1 ].
		phase < 0.5 ifTrue: [ ^ (sin2 value: phase + 0.125) - 1 ].
		^ 0 ].
	aWaveshape = 7 ifTrue: [
		phase < 0.25 ifTrue: [ ^ sin2 value: phase ].
		phase < 0.5 ifTrue: [ ^ (sin2 value: phase) negated ].
		^ 0 ].
	aWaveshape = 8 ifTrue: [
		phase < 0.125 ifTrue: [ ^ 1 + (sin2 value: phase - 0.125) ].
		phase < 0.25 ifTrue: [ ^ 1 + (sin2 value: phase + 0.125) ].
		phase < 0.375 ifTrue: [ ^ 1 - (sin2 value: phase - 0.125) ].
		phase < 0.5 ifTrue: [ ^ 1 - (sin2 value: phase + 0.125) ].
		^ 0 ].
	^ 0
]
