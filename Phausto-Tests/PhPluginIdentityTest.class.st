Class {
	#name : 'PhPluginIdentityTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
PhPluginIdentityTest >> testBundleIdentifier [

	self
		assert: (PhPluginIdentity productName: 'Squid Verb') bundleIdentifier
		equals: 'com.phausto.squidverb'
]

{ #category : 'tests' }
PhPluginIdentityTest >> testCMakeJuceAddPluginUsesIdentity [
    | section identity |
    identity := PhPluginIdentity productName: 'Zitello'.
    section := DSP new
        cmakeJuceAddPluginFor: identity
        type: PhEffectPluginType new.
    self assert: (section includesSubstring: 'PLUGIN_CODE ' , identity pluginCode).
    self assert: (section includesSubstring: 'BUNDLE_ID com.phausto.zitello').
    self deny: (section includesSubstring: 'Fplu')
]

{ #category : 'tests' }
PhPluginIdentityTest >> testPluginCode [
	"A literal on purpose: hosts find a re-exported plugin by this code, so it must never change."

	self assert: (PhPluginIdentity productName: 'Zitello') pluginCode equals: 'Qolk'
]

{ #category : 'tests' }
PhPluginIdentityTest >> testPluginCodeOfAShortNameHasFourCharacters [
	"JUCE wants four characters, exactly one of them upper-case, however short the name."

	| code |
	code := (PhPluginIdentity productName: 'Fx') pluginCode.
	self assert: code size equals: 4.
	self assert: code first isUppercase.
	self assert: (code allButFirst allSatisfy: [ :each | each isLowercase ])
]

{ #category : 'tests' }
PhPluginIdentityTest >> testTargetNameDropsSpaces [

	self assert: (PhPluginIdentity productName: 'Squid Verb') targetName equals: 'SquidVerb'
]
