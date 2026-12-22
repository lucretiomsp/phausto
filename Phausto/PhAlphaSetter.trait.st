"
I am a trait for UNitGenerators that use an Alphaparameter
"
Trait {
	#name : 'PhAlphaSetter',
	#category : 'Phausto-Traits',
	#package : 'Phausto',
	#tag : 'Traits'
}

{ #category : 'accessing' }
PhAlphaSetter >> alpha: aNumberOrABoxOrASymbol [

self paramSetter value: aNumberOrABoxOrASymbol
]
