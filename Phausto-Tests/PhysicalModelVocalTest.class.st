Class {
	#name : 'PhysicalModelVocalTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
PhysicalModelVocalTest >> testVoiceGenderAsDsp [

	self deny: PhVoiceGender new asDsp isNull 
]
