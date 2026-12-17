Class {
	#name : 'QuantizersTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
QuantizersTest >> testPhQuantizeAsDsp [

self deny: PhQuantize  new asDsp isNull.
]
