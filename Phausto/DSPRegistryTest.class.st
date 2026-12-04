"
I check that the DSP registry (DSP class>>initializedDSPs) does not keep DSPs whose native object is gone, for instance after an image restart (see DSP class>>startUp:).
"
Class {
	#name : 'DSPRegistryTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto',
	#tag : 'Tests'
}

{ #category : 'helpers' }
DSPRegistryTest >> nullRegisteredDSP [
	"A DSP as found after an image restart: registered and initialized, but with a null handle"

	| dsp |
	dsp := DSP new.
	dsp isInitialized: true.
	DSP register: dsp.
	^ dsp
]

{ #category : 'tests' }
DSPRegistryTest >> testBlockUsesInvalidDSP [

	| dsp written |
	dsp := DSP new.
	self assert: (DSP blockUsesInvalidDSP: [ :x | dsp setValue: x parameter: 'gate' ]).
	written := nil.
	written := DSP new.
	self assert: (DSP blockUsesInvalidDSP: [ :x | written := x ]).
	self deny: (DSP blockUsesInvalidDSP: [ :x | x traceCr ]).
	self deny: (DSP blockUsesInvalidDSP: nil)
]

{ #category : 'tests' }
DSPRegistryTest >> testBlockUsingALiveDSPIsKept [

	| dsp |
	dsp := DSP create: 'process = _;'.
	dsp init.
	[ self deny: (DSP blockUsesInvalidDSP: [ :x | dsp setValue: x parameter: 'gate' ]) ]
		ensure: [ dsp destroy ]
]

{ #category : 'tests' }
DSPRegistryTest >> testDestroyedDSPLeavesTheRegistry [

	| dsp |
	dsp := DSP create: 'process = _;'.
	dsp init.
	dsp destroy.
	self deny: (DSP initializedDSPs includes: dsp)
]

{ #category : 'tests' }
DSPRegistryTest >> testDynamicEngineForgetsInvalidDSPs [

	| savedDsp savedPlaying |
	savedDsp := PhaustoDynamicEngine instVarNamed: #dsp.
	savedPlaying := PhaustoDynamicEngine instVarNamed: #dspPlaying.
	[
	PhaustoDynamicEngine instVarNamed: #dsp put: DSP new.
	PhaustoDynamicEngine instVarNamed: #dspPlaying put: DSP new.
	PhaustoDynamicEngine forgetInvalidDSPs.
	self assert: (PhaustoDynamicEngine instVarNamed: #dsp) isNil.
	self assert: (PhaustoDynamicEngine instVarNamed: #dspPlaying) isNil ] ensure: [
			PhaustoDynamicEngine instVarNamed: #dsp put: savedDsp.
			PhaustoDynamicEngine instVarNamed: #dspPlaying put: savedPlaying ]
]

{ #category : 'tests' }
DSPRegistryTest >> testEnginesForgetTheirInvalidTpDsp [

	| saved |
	saved := TurboPhausto instVarNamed: #tpDsp.
	[
	TurboPhausto instVarNamed: #tpDsp put: DSP new.
	PhaustoEngine forgetInvalidTpDSPs.
	self assert: (TurboPhausto instVarNamed: #tpDsp) isNil ] ensure: [
		TurboPhausto instVarNamed: #tpDsp put: saved ]
]

{ #category : 'tests' }
DSPRegistryTest >> testIsInvalid [

	self assert: (DSP isInvalid: DSP new).
	self deny: (DSP isInvalid: nil).
	self deny: (DSP isInvalid: ExternalAddress new)
]

{ #category : 'tests' }
DSPRegistryTest >> testPurgeKeepsLiveDSPs [

	| dsp |
	dsp := DSP create: 'process = _;'.
	dsp init.
	[
	self deny: (DSP purgeInvalidDSPs includes: dsp).
	self assert: (DSP initializedDSPs includes: dsp).
	self assert: dsp isInitialized ] ensure: [ dsp destroy ]
]

{ #category : 'tests' }
DSPRegistryTest >> testPurgeRemovesNullDSPs [

	| dsp removed |
	dsp := self nullRegisteredDSP.
	[
	removed := DSP purgeInvalidDSPs.
	self assert: (removed includes: dsp).
	self deny: (DSP initializedDSPs includes: dsp).
	self deny: dsp isInitialized ] ensure: [ DSP unregister: dsp ]
]

{ #category : 'tests' }
DSPRegistryTest >> testRegisteredForSessionStartUp [

	self assert: (((SessionManager default categoryNamed: 'User') prioritizedList collect: [ :each | each handlerId ]) includes: DSP name)
]

{ #category : 'tests' }
DSPRegistryTest >> testStartUpCleanupMethods [

	| methods |
	methods := DSP startUpCleanupMethods.
	self assert: (methods allSatisfy: [ :each | each methodClass isClassSide ]).
	self assert: (methods includes: PhaustoDynamicEngine class >> #forgetInvalidDSPs).
	self assert: (methods includes: PhaustoEngine class >> #forgetInvalidTpDSPs).
	self assert: (methods includes: Performance class >> #forgetInvalidDSPs).
	self assert: (methods includes: ICPianoNoteElement class >> #forgetInvalidDSPCallbacks)
]

{ #category : 'tests' }
DSPRegistryTest >> testStartUpPurgesOnlyWhenResuming [

	| dsp |
	dsp := self nullRegisteredDSP.
	[
	DSP startUp: false.
	self assert: (DSP initializedDSPs includes: dsp).
	DSP startUp: true.
	self deny: (DSP initializedDSPs includes: dsp) ] ensure: [ DSP unregister: dsp ]
]

{ #category : 'tests' }
DSPRegistryTest >> testStartUpRunsTheCleanups [

	| saved |
	saved := PhaustoDynamicEngine instVarNamed: #dspPlaying.
	[
	PhaustoDynamicEngine instVarNamed: #dspPlaying put: DSP new.
	DSP startUp: false.
	self assert: (DSP isInvalid: (PhaustoDynamicEngine instVarNamed: #dspPlaying)).
	DSP startUp: true.
	self assert: (PhaustoDynamicEngine instVarNamed: #dspPlaying) isNil ] ensure: [
		PhaustoDynamicEngine instVarNamed: #dspPlaying put: saved ]
]
