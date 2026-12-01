"
I load PhTX81Z, the TX81Z FM synthesiser for Phausto and CoypuIDE (CoypuIDE brings Phausto with it).

```
Metacello new
	baseline: 'PhTX81Z';
	repository: 'tonel://<path to PhTX81Z>/src';
	load.
```
"
Class {
	#name : 'BaselineOfPhTX81Z',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPhTX81Z',
	#package : 'BaselineOfPhTX81Z'
}

{ #category : 'baselines' }
BaselineOfPhTX81Z >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			baseline: 'Phausto'
			with: [ spec repository: 'github://lucretiomsp/phausto:main/' ].
		spec
			baseline: 'CoypuIDE'
			with: [ spec repository: 'github://pharo-graphics/CoypuIDE:master/' ].
		spec package: 'PhTX81Z' with: [ spec requires: #( 'Phausto' 'CoypuIDE' ) ].
		spec group: 'default' with: #( 'PhTX81Z' ) ]
]
