"
First implementation of Box API for Phausto, deprecated
"
Class {
	#name : 'ManifestPhausto',
	#superclass : 'PackageManifest',
	#category : 'Phausto-Manifest',
	#package : 'Phausto',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestPhausto class >> ruleAssignmentInIfTrueRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#FluteModel #mouthPosition: #false)) #'2024-08-05T15:19:53.278305+02:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleCascadedNextPutAllsRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'DSP class' #asCmajorPatchFileNamed: #true)) #'2024-08-22T09:34:26.638554+02:00') #(#(#RGMethodDefinition #(#'DSP class' #asCmajorPatchFileNamed:hasMIDI: #true)) #'2024-09-06T10:40:19.450496+02:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleExcessiveVariablesRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGClassDefinition #(#Dx7Op)) #'2026-07-23T09:03:47.984847+02:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleInconsistentMethodClassificationRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#PhFibonacci #initialize #false)) #'2026-01-19T14:41:05.782901+01:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleMethodSourceContainsLinefeedsRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DSPTest #testWithoutCmajorGroups #false)) #'2026-12-04T16:24:24.684165+01:00') #(#(#RGMethodDefinition #(#DSPTest #testPhDac #false)) #'2026-12-04T16:30:27.989191+01:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> rulePrecedenceRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#LFORandomPos #asBox #false)) #'2024-10-14T13:38:08.64591+02:00') #(#(#RGMethodDefinition #(#Fm2Op #asBox #false)) #'2024-11-18T10:34:30.410787+01:00') #(#(#RGMethodDefinition #(#Acid #asBox #false)) #'2024-11-27T09:07:12.134506+01:00') #(#(#RGMethodDefinition #(#TpReese #asBox #false)) #'2025-06-27T08:40:00.584264+02:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleStringConcatenationRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#PhList #asBox #false)) #'2024-12-23T14:16:08.160049+01:00') )
]

{ #category : 'code-critics' }
ManifestPhausto class >> ruleUsesAddRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#UnitGenerator #, #false)) #'2025-08-04T23:09:24.70091+02:00') )
]
