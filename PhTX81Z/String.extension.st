Extension { #name : 'String' }

{ #category : '*PhTX81Z' }
String >> asTX81ZParameter [
	"the TX81Z parameter labelled with me, so that every API takes a label or a parameter"

	^ PhTX81ZParameter named: self
]
