Class {
	#name : 'BasicCountersTest',
	#superclass : 'TestCase',
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'tests' }
BasicCountersTest >> testCountDownAsDsp [

	self deny: PhCountDown new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testCountUpAsDsp [

	self deny: PhCountUp new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testCounterAsDsp [

	self deny: Counter new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testPhBeatAsDsp [

	self deny: PhBeat new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testPhLineAsDsp [

	self assert: PhLine  new asDsp isNull equals: false
]

{ #category : 'tests' }
BasicCountersTest >> testPhPeriodAsDsp [

	self assert: PhPeriod  new asDsp isNull equals: false
]

{ #category : 'tests' }
BasicCountersTest >> testPhRampAsDsp [

	self deny: PhRamp new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testPhTempoAsDsp [

	self deny: (PhTempo new tempo: 144) asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testPhTimeAsDsp [

	self assert: PhTime new asDsp isNull equals: false
]

{ #category : 'tests' }
BasicCountersTest >> testPulseAsDsp [

	self deny: Pulse new asDsp isNull 
]

{ #category : 'tests' }
BasicCountersTest >> testPulseCountDownLoopAsDsp [

	self assert: PulseCountDownLoop new asDsp isNull equals: false
]

{ #category : 'tests' }
BasicCountersTest >> testPulseCountUpLoopAsDsp [

	self deny: PulseCountUpLoop new asDsp isNull
]

{ #category : 'tests' }
BasicCountersTest >> testPulsenAsDsp [

	self deny: Pulsen new asDsp isNull 
]

{ #category : 'tests' }
BasicCountersTest >> testResetCtrAsDsp [

	self deny: PhResetCtr new asDsp isNull
]
