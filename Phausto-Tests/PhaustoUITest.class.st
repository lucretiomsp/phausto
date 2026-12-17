Class {
	#name : 'PhaustoUITest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
PhaustoUITest >> testPhHBargraphAsBox [

	self deny: PhHBarGraph new asBox isNull
]

{ #category : 'tests' }
PhaustoUITest >> testPhHButtonAsBox [

	| button |
	button := PhButton new label: 'Button'.
	self deny: button asBox isNull
]

{ #category : 'tests' }
PhaustoUITest >> testPhHCheckBoxAsBox [

	| checkBox |
	checkBox := PhCheckbox new label: 'CheckBox'.

	self assert: checkBox asBox isNull equals: false.
	self assert: (checkBox label includesSubstring: '~checkbox')
]

{ #category : 'tests' }
PhaustoUITest >> testPhHSliderAsBox [

	| slider |
	slider := PhHSlider new label: 'Slider' init: 0 min: 0 max: 1 step: 0.001.

	self assert: slider asBox isNull equals: false
]

{ #category : 'tests' }
PhaustoUITest >> testPhNumEntryAsBox [

.

	self assert: PhNumEntry new asBox isNull equals: false
]

{ #category : 'tests' }
PhaustoUITest >> testPhVBargraphAsBox [

	self deny: PhVBarGraph new asBox isNull
]

{ #category : 'tests' }
PhaustoUITest >> testPhVSliderAsBox [

	| slider |
	slider := PhVSlider new label: 'Slider' init: 0 min: 0 max: 1 step: 0.001.

	self assert: slider asBox isNull equals: false
]

{ #category : 'tests' }
PhaustoUITest >> testSymbolAsPhButtonContructVerticalSlider [

	| slider |
	slider := #MySlider asPhButton .

	self assert: slider isNull equals: false
]

{ #category : 'tests' }
PhaustoUITest >> testSymbolAsPhHSliderContructVerticalSlider [

	| slider |
	slider := #MySlider asPhHSlider.
	self deny: slider isNull
]
