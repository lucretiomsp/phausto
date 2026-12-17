Class {
	#name : 'TurboPhaustoTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
TurboPhaustoTest >> testAcidAsBox [

	self deny: Acid new asDsp isNull 
]

{ #category : 'tests' }
TurboPhaustoTest >> testChordyAsBox [

	self deny: Chordy new asDsp isNull
]

{ #category : 'tests' }
TurboPhaustoTest >> testFm2OpAsBox [

	self deny: Fm2Op new asDsp isNull
]

{ #category : 'tests' }
TurboPhaustoTest >> testGreyHoleDWAsBox [

	self deny: GreyHoleDW new asDsp isNull
]

{ #category : 'tests' }
TurboPhaustoTest >> testHooverAsBox [

	self assert: TpHoover new asDsp isNull equals: false
]

{ #category : 'tests' }
TurboPhaustoTest >> testLoadAllSynths [

	| dsp |
	dsp := TurboPhausto loadAllSynths allSynths asArray asSumOfUGen asDsp.
	self deny: dsp isNull 
]

{ #category : 'tests' }
TurboPhaustoTest >> testLoadAllTurboSamplers [

	| allTurboSamplers numOfSamplers|
	allTurboSamplers := TurboPhausto loadAllSamplers.
	numOfSamplers := TurboPhausto turboSamplesFolder asFileReference children select: [ :i | i isDirectory ].
	self
		assert: allTurboSamplers size
		equals: numOfSamplers size.
	
]

{ #category : 'tests' }
TurboPhaustoTest >> testPsgPlusAsBox [

	self deny: PsgPlus new asDsp isNull 
]

{ #category : 'tests' }
TurboPhaustoTest >> testReeseAsBox [

	self deny: TpReese new asDsp isNull 
]

{ #category : 'tests' }
TurboPhaustoTest >> testTpKarplusAsBox [

	self deny: TpKarplus new asDsp isNull
]

{ #category : 'tests' }
TurboPhaustoTest >> testTpSamplerAsBox [

	| pathToFolder |
	pathToFolder := (FileLocator documents asAbsolute pathString
	                 , '/TurboSamples') asFileReference.

	"check if directory exists first"

	self assert: pathToFolder exists .
	self deny: TpSampler new asDsp isNull 
]

{ #category : 'tests' }
TurboPhaustoTest >> testTpSamplerPLUSAsBox [

	| pathToFolder |
	pathToFolder := (FileLocator documents asAbsolute pathString
	                 , '/TurboSamples') asFileReference.

	"check if directory exists first"

	self assert: pathToFolder exists.
	self deny: TpSamplerPLUS new asDsp isNull
]

{ #category : 'tests' }
TurboPhaustoTest >> testTurboSamplesFolderExists [

	self assert: TurboPhausto samplesFolderExists
]
