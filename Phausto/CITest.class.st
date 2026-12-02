Class {
	#name : 'CITest',
	#superclass : 'TestCase',
	#instVars : [
		'exp'
	],
	#category : 'Phausto-Tests',
	#package : 'Phausto',
	#tag : 'Tests'
}

{ #category : 'tests' }
CITest >> setUp [

	'VM: ' trace.
	Smalltalk vm fullPath asFileReference parent traceCr.

	Smalltalk platform isMacOS ifTrue: [
		{
			BoxAPI uniqueInstance macLibraryName.
			PhaustoDynamicEngine uniqueInstance macLibraryName } traceCr ].

"	Smalltalk platform isUnix ifTrue: [
		PhaustoDynamicEngine uniqueInstance unix64LibraryName asFileReference copyTo:
			Smalltalk vm fullPath asFileReference parent / 'libdynamic-engine.so'.

		{
			BoxAPI uniqueInstance unix64LibraryName.
			PhaustoDynamicEngine uniqueInstance unix64LibraryName } traceCr ].
"
	Smalltalk platform isWindows ifTrue: [
		{
			BoxAPI uniqueInstance win32LibraryName.
			PhaustoDynamicEngine uniqueInstance win32LibraryName } traceCr ]
]

{ #category : 'tests' }
CITest >> tearDown [

	BoxAPI uniqueInstance destroyLibContext
]

{ #category : 'tests' }
CITest >> testCmajorExportCI [

	| file |
	exp := LibFaust uniqueInstance
		       createCMajorFileFromString: 'process = 1 ;'
		       withName: 'emptyPatch'.
	file := FileLocator documents / 'cmajorPatches' / 'emptyPatch'
	        / 'emptyPatch.cmajor'.
	self assert: exp.
	self assert: file exists.
	self assert: (file contents includesSubstring: 'processor emptyPatch')
]

{ #category : 'tests' }
CITest >> testDsp [

	self deny: 1 asBox asDsp isNull
]

{ #category : 'tests' }
CITest >> testInputProcess [


	self deny: (DSP create: 'process = _;') isNull
]

{ #category : 'tests' }
CITest >> testSineOscCI [

	self deny: SineOsc new asDsp isNull
]

{ #category : 'tests' }
CITest >> testWireCI [

	self deny: Wire new asDsp isNull
]
