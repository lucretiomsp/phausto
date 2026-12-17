Class {
	#name : 'PhysicalModelTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
PhysicalModelTest >> testBlowerAsDsp [

	self deny:  PhBlower new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testBlowerUIAsDsp [

	self deny: PhBlower_UI new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testDjembeAsDsp [

	self deny: Djembe new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testElecGuitarAsDsp [

	self deny: ElecGuitar new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testF2lAsDsp [

	self deny: PhF2l new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testFrenchBellAsDsp [

	self deny: FrenchBell new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testGuitarAsDsp [

	self deny: Guitar new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testImpulseExcitationAsDsp [

	self deny: PhImpulseExcitation new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testL2fAsDsp [

	self deny: PhL2f new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testL2sAsDsp [

	self deny: PhL2s new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testMarimbaAsDsp [

	self deny: Marimba new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testModeFilterAsDsp [

	self deny: PhModeFilter new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testPhAllpassNLDsp [

	self deny: PhAllpassNL new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhBridgeFilterAsDsp [

	self deny: PhBridgeFilter new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testPhGuitarBridgeAsDsp [

	self deny: PhGuitarBridge new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhGuitarNutsAsDsp [

	self deny:  PhGuitarNuts new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhModalModelAsDsp [

	self deny: PhModalModel new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhSVfBpAsDsp [

	self deny: PhSvfBp new asDsp isNull.

]

{ #category : 'tests' }
PhysicalModelTest >> testPhSVfHpAsDsp [

	self deny: PhSvfHp new asDsp isNull.

]

{ #category : 'tests' }
PhysicalModelTest >> testPhSVfLpAsDsp [

	self deny: PhSvfLp new asDsp isNull.

]

{ #category : 'tests' }
PhysicalModelTest >> testPhSvfNotchAsDsp [

	self deny: PhSvfNotch new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhSvfPeakAsDsp [

	self deny: PhSvfPeak new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPhWaveguideAsDsp [

	self deny: PhWaveguide new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testPluckStringAsDsp [

	self deny: PhPluckString new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testSFFormantModelBPAsDsp [

	self deny: SFFormantModelBP new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testSFFormantModelFofCycleAsDsp [

	self deny: SFFormantModelFofCycle new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testStrikeAsDsp [

	self deny:  PhStrike new asDsp isNull
]

{ #category : 'tests' }
PhysicalModelTest >> testStrikeModelAsDsp [

	self deny:  PhStrikeModel new asDsp isNull 
]

{ #category : 'tests' }
PhysicalModelTest >> testViolinMIDIAsDsp [

	self assert: ViolinMIDI new asDsp isNull equals: false
]

{ #category : 'tests' }
PhysicalModelTest >> testViolinModelAsDsp [

	self deny: ViolinModel new asDsp isNull
]
