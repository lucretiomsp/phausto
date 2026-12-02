"
s(mooth)delay: a mono delay that doesn't click and doesn't transpose when the delay time is changed.
Interpolation time (in seconds) is by default 0.1 seconds
"
Class {
	#name : 'PhSmoothDelay',
	#superclass : 'PhDelays',
	#instVars : [
		'interpolationTime'
	],
	#category : 'Phausto-Effects',
	#package : 'Phausto',
	#tag : 'Effects'
}

{ #category : 'converting' }
PhSmoothDelay >> asBox [
	"de.sdelay(n, it, d) expects all three arguments in samples"

	| finalBox delayInSamples interpInSamples sampleRate |
	sampleRate := PhSampleRate new.
	delayInSamples := self delayLength asBox * sampleRate.
	interpInSamples := self interpolationTime asBox * sampleRate.

	finalBox := self maxDelayLength asBox , interpInSamples asBox
	            , delayInSamples asBox , self input asBox connectTo:
		            self code asBox.
	^ finalBox
]

{ #category : 'initialization' }
PhSmoothDelay >> initialize [

	super initialize.
	processExpression := 'process = de.sdelay;'.
	interpolationTime := PhHSlider new
			                       label: self label , 'InterpTime'
			                       init: 0.1
			                       min: 0.01
			                       max: 2
			                       step: 0.001
	
]

{ #category : 'accessing' }
PhSmoothDelay >> interpolationTime [

	^ interpolationTime
]

{ #category : 'accessing' }
PhSmoothDelay >> interpolationTime: aNumberOrABoxOrASymbol [

	<paramSetter>
	self paramSetter value: aNumberOrABoxOrASymbol
]
