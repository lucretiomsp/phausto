"
I say how the panel presents a value, as params.js of the web view does: the name printed on the panel, the title on the LCD (at most 12 characters, with 'OPn ' in front for an operator), how the value is written, whether the control is continuous, bipolar (bar graph from the centre) or a waveform, and its skew (Fixed Freq gives more of its travel to the low values).

I am the presentation side of a `PhTX81ZParameter` (`PhTX81ZControlSpec for: aParameter`, cached), or of a control that is not a parameter (the wheels: `pitchBend`, `modulation`).

```
(PhTX81ZControlSpec for: 'Osc 2 Fixed Freq' asTX81ZParameter) format: 440.
(PhTX81ZControlSpec for: PhTX81ZParameter pitchOffset) lcdTitle.
```
"
Class {
	#name : 'PhTX81ZControlSpec',
	#superclass : 'Object',
	#instVars : [
		'parameter',
		'panelLabel',
		'lcdTitle',
		'minValue',
		'maxValue',
		'step',
		'defaultValue',
		'skew',
		'isBipolar',
		'isWave',
		'formatter'
	],
	#classInstVars : [
		'specs'
	],
	#category : 'PhTX81Z-UI',
	#package : 'PhTX81Z',
	#tag : 'UI'
}

{ #category : 'private - building' }
PhTX81ZControlSpec class >> buildFor: aParameter [

	| row |
	row := self table at: (aParameter isOperatorParameter
			        ifTrue: [ aParameter shortLabel ]
			        ifFalse: [ aParameter label ]).
	^ self new
		  setParameter: aParameter
		  panelLabel: row first
		  lcdTitle: (aParameter isOperatorParameter
				   ifTrue: [ 'OP' , aParameter operator printString , ' ' , row second ]
				   ifFalse: [ row second ])
		  continuous: (row at: 3)
		  options: (row at: 4)
		  formatter: (row at: 5)
]

{ #category : 'formatting' }
PhTX81ZControlSpec class >> fixedFrequencyText: aNumber [
	"the patch adds it to the ratio-based frequency, so zero means not fixed"

	aNumber < 0.05 ifTrue: [ ^ 'OFF' ].
	aNumber < 100 ifTrue: [ ^ (aNumber printShowingDecimalPlaces: 1) , 'Hz' ].
	aNumber < 10000 ifTrue: [ ^ aNumber rounded printString , 'Hz' ].
	^ (aNumber / 1000 printShowingDecimalPlaces: 1) , 'k'
]

{ #category : 'accessing' }
PhTX81ZControlSpec class >> for: aParameterOrLabel [

	| parameter |
	parameter := aParameterOrLabel asTX81ZParameter.
	specs ifNil: [ specs := Dictionary new ].
	^ specs at: parameter label ifAbsentPut: [ self buildFor: parameter ]
]

{ #category : 'accessing' }
PhTX81ZControlSpec class >> modulation [
	"the modulation wheel, shown on the LCD like a parameter (the patch has no LFO)"

	^ self new
		  setTitle: 'Modulation'
		  min: 0
		  max: 127
		  bipolar: false
		  formatter: [ :value | value rounded printString ]
]

{ #category : 'accessing' }
PhTX81ZControlSpec class >> pitchBend [
	"the pitch wheel, from -1 to 1, for +/- 2 semitones"

	^ self new
		  setTitle: 'Pitch Bend'
		  min: -1
		  max: 1
		  bipolar: true
		  formatter: [ :value | (value >= 0 ifTrue: [ '+' ] ifFalse: [ '' ]) , (value * 2 printShowingDecimalPlaces: 2) ]
]

{ #category : 'class initialization' }
PhTX81ZControlSpec class >> reset [

	specs := nil
]

{ #category : 'private - building' }
PhTX81ZControlSpec class >> table [
	"params.js: label or short label -> panel label, LCD title, continuous, options, formatter"

	| signed integer |
	signed := [ :value | (value > 0 ifTrue: [ '+' ] ifFalse: [ '' ]) , value rounded printString ].
	integer := [ :value | value rounded printString ].
	^ Dictionary new
		  at: 'Volume' put: { 'VOLUME'. 'Master Volume'. false. #(). [ :value | value rounded printString , 'dB' ] };
		  at: 'Pitch Offset' put: { 'TRANSPOSE'. 'Transpose'. false. #( #bipolar ). signed };
		  at: 'Algorithm' put: { 'ALGORITHM'. 'Algorithm'. false. #(). [ :value | 'ALG ' , value rounded printString ] };
		  at: 'Pitch Bend' put: { 'PITCH'. 'Pitch Bend'. true. #( #bipolar ). [ :value | (value >= 0 ifTrue: [ '+' ] ifFalse: [ '' ]) , (value printShowingDecimalPlaces: 2) ] };
		  at: 'Waveshape' put: { 'WAVE'. 'Waveform'. false. #( #wave ). [ :value | 'W' , value rounded printString ] };
		  at: 'Freq Multiplier' put: { 'RATIO'. 'Freq Ratio'. true. #(). [ :value | value printShowingDecimalPlaces: 2 ] };
		  at: 'Fixed Freq' put: { 'FIXED'. 'Fixed Freq'. true. #( #skew5 ). [ :value | self fixedFrequencyText: value ] };
		  at: 'Feedback' put: { 'FEEDBACK'. 'Feedback'. false. #(). integer };
		  at: 'KVS' put: { 'KVS'. 'Key Vel Sens'. false. #(). integer };
		  at: 'Rate Scaling' put: { 'RATE SCL'. 'Rate Scaling'. false. #(). integer };
		  at: 'Level' put: { 'LEVEL'. 'Out Level'. false. #(). integer };
		  at: 'Attack Rate' put: { 'AR'. 'Attack Rate'. false. #(). integer };
		  at: 'Decay Rate 1' put: { 'D1R'. 'Decay1 Rate'. false. #(). integer };
		  at: 'Decay Level' put: { 'D1L'. 'Decay1 Level'. false. #(). integer };
		  at: 'Decay Rate 2' put: { 'D2R'. 'Decay2 Rate'. false. #(). integer };
		  at: 'Release Rate' put: { 'RR'. 'Release Rate'. false. #(). integer };
		  yourself
]

{ #category : 'operations' }
PhTX81ZControlSpec >> constrain: aNumber [
	"clamped, and rounded to the step of a stepped control"

	| value |
	value := (aNumber max: minValue) min: maxValue.
	self isStepped ifTrue: [ value := minValue + ((value - minValue) / step) rounded * step ].
	^ value
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> defaultValue [
	"where a double-click puts the control back"

	^ defaultValue
]

{ #category : 'formatting' }
PhTX81ZControlSpec >> format: aNumber [

	^ formatter value: aNumber
]

{ #category : 'operations' }
PhTX81ZControlSpec >> fromNormalised: aPosition [
	"the value at a position, from 0 to 1, along the control's travel"

	| proportion |
	proportion := skew > 0
		              ifTrue: [ aPosition ** skew ]
		              ifFalse: [ aPosition ].
	^ self constrain: minValue + (proportion * (maxValue - minValue))
]

{ #category : 'testing' }
PhTX81ZControlSpec >> isBipolar [

	^ isBipolar
]

{ #category : 'testing' }
PhTX81ZControlSpec >> isStepped [

	^ step > 0
]

{ #category : 'testing' }
PhTX81ZControlSpec >> isWave [

	^ isWave
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> lcdTitle [

	^ lcdTitle
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> maxValue [

	^ maxValue
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> minValue [

	^ minValue
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> panelLabel [

	^ panelLabel
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> parameter [
	"the parameter I present, nil for a wheel"

	^ parameter
]

{ #category : 'printing' }
PhTX81ZControlSpec >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; nextPutAll: lcdTitle; nextPut: $)
]

{ #category : 'private' }
PhTX81ZControlSpec >> setParameter: aParameter panelLabel: aLabel lcdTitle: aTitle continuous: isContinuous options: anArray formatter: aBlock [

	parameter := aParameter.
	panelLabel := aLabel.
	lcdTitle := aTitle.
	minValue := aParameter minValue.
	maxValue := aParameter maxValue.
	step := isContinuous
		        ifTrue: [ 0 ]
		        ifFalse: [ aParameter step ].
	defaultValue := aParameter defaultValue.
	skew := (anArray includes: #skew5)
		        ifTrue: [ 5 ]
		        ifFalse: [ 0 ].
	isBipolar := anArray includes: #bipolar.
	isWave := anArray includes: #wave.
	formatter := aBlock
]

{ #category : 'private' }
PhTX81ZControlSpec >> setTitle: aTitle min: aMin max: aMax bipolar: aBoolean formatter: aBlock [

	panelLabel := aTitle asUppercase.
	lcdTitle := aTitle.
	minValue := aMin.
	maxValue := aMax.
	step := 0.
	defaultValue := 0.
	skew := 0.
	isBipolar := aBoolean.
	isWave := false.
	formatter := aBlock
]

{ #category : 'accessing' }
PhTX81ZControlSpec >> step [
	"0 for a continuous control"

	^ step
]

{ #category : 'operations' }
PhTX81ZControlSpec >> toNormalised: aNumber [
	"a value's position, from 0 to 1, along the control's travel"

	| proportion |
	maxValue <= minValue ifTrue: [ ^ 0 ].
	proportion := ((aNumber - minValue) / (maxValue - minValue) max: 0) min: 1.
	^ skew > 0
		  ifTrue: [ proportion ** (1 / skew) ]
		  ifFalse: [ proportion ]
]
