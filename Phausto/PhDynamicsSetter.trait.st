"
I am a trait for dynamics related classes: Compressor, Expanders, Limiters
"
Trait {
	#name : 'PhDynamicsSetter',
	#category : 'Phausto-Traits',
	#package : 'Phausto',
	#tag : 'Traits'
}

{ #category : 'LiveCoding-ExtraParams' }
PhDynamicsSetter >> ratio: aNumberOrABoxOrASymbol [

	self paramSetter value: aNumberOrABoxOrASymbol
]
