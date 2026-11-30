"
Sort N parallel signals in ascending order, sample by sample, with a bitonic sorting network (Dario Sanfilippo): log2(N) * (log2(N) + 1) / 2 stages of N / 2 comparators, zero latency. For N = 32: 15 stages and 240 comparators, against 31 stages and 496 comparators for the Bubble Sort.
The Faust definitions come from routes.lib 1.4.1 (class side faustDefinitions), as the libraries bundled with Phausto do not have it yet.

Faust: `ro.bitonicSort` (N in / N out)

## Parameters
**numberOfSignals:** N, the number of signals to sort (power of two Integer constant)

## Example
```language=Pharo
(PhBitonicSort new numberOfSignals: 8) asDsp.
```
"
Class {
	#name : 'PhBitonicSort',
	#superclass : 'PhRoute',
	#instVars : [
		'numberOfSignals'
	],
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhBitonicSort class >> argumentDescriptions [

	^ Dictionary newFrom: {
		  (#numberOfSignals -> 'N, the number of signals to sort (power of two Integer constant)') }
]

{ #category : 'faust' }
PhBitonicSort class >> argumentNames [
	"the slots holding my Faust arguments, in the order of the Faust signature"

	^ #( #numberOfSignals )
]

{ #category : 'faust' }
PhBitonicSort class >> faustDefinitions [
	"ro.bitonicSort and its helpers, from routes.lib 1.4.1 (Dario Sanfilippo, MIT license)"

	^ 'route0idx(N, M, connectionList) = 
    route(N, M, si.vecOp((connectionList, par(i, outputs(connectionList), 1)), +));
comparatorDes(x0, x1) = max(x0, x1) , min(x0, x1);
comparatorAsc(x0, x1) = min(x0, x1) , max(x0, x1);
comparator(0, x0, x1) = comparatorDes(x0, x1);
comparator(1, x0, x1) = comparatorAsc(x0, x1);
comparatorDirections(N, s) = par(i, N / 2, (i % (2 ^ (s + 1)) < (2 ^ s)));
bitonicRouteCompareInputList(N, G) = inlets , outlets : ro.interleave(N, 2) with {
    inlets = par(j, N / (2 * G) , par(i, G, i + j * (2 * G) , i + G + j * (2 * G)));
    outlets = par(i, N, i);
};
bitonicRouteCompareOutputList(N, G) = inlets , outlets : ro.interleave(N, 2) with {
    inlets = par(i, N, i);
    outlets = par(j, N / (2 * G) , par(i, G, i + j * (2 * G) , i + G + j * (2 * G)));
};
bitonicRouteInput(N, G) = route0idx(N, N, (bitonicRouteCompareInputList(N, G)));
bitonicRouteOutput(N, G) = route0idx(N, N, (bitonicRouteCompareOutputList(N, G)));
bitonicBuilderLayer(N, s, p) = Y with {
    G = 2 ^ (s - p);
    D(i) = ba.pick(comparatorDirections(N, s), i);
    Y = bitonicRouteInput(N, G) : par(i, N / 2, comparator(D(i))) : bitonicRouteOutput(N, G);
};
bitonicBuilderNetwork(N) = Y with {
    S = rint(log2(N) - 1);
    Y = seq(s, S, seq(p, s + 1, bitonicBuilderLayer(N, s, p)));
    log2(x) = log(x)/log(2.0);
};
bitonicSorterLayer(N, s, p) = Y with {
    G = 2 ^ (s - p);
    Y = bitonicRouteInput(N, G) : par(i, N / 2, comparator(1)) : bitonicRouteOutput(N, G);
};
bitonicSorterNetwork(N) = Y with {
    S = rint(log2(N) - 1);
    Y = seq(p, S + 1, bitonicSorterLayer(N, S, p));
    log2(x) = log(x)/log(2.0);
};
bitonicSort(N) = bitonicBuilderNetwork(N) : bitonicSorterNetwork(N);'
]

{ #category : 'faust' }
PhBitonicSort class >> faustName [

	^ 'bitonicSort'
]

{ #category : 'faust' }
PhBitonicSort >> faustCall [
	"Written with its own definitions (class side faustDefinitions, from routes.lib 1.4.1): the libraries bundled with Phausto do not have ro.bitonicSort yet"

	self validateArguments.
	^ String streamContents: [ :stream |
		  stream << '(' << self faustName << '(' << numberOfSignals asFaustArgument << ') with { '.
		  stream << self class faustDefinitions.
		  stream << ' })' ]
]

{ #category : 'initialization' }
PhBitonicSort >> initializeArguments [

	numberOfSignals := 4
]

{ #category : 'accessing' }
PhBitonicSort >> numberOfSignals [

	^ numberOfSignals
]

{ #category : 'accessing' }
PhBitonicSort >> numberOfSignals: aNumberOrAString [

	<paramSetter>
	self paramSetter value: aNumberOrAString
]

{ #category : 'validating' }
PhBitonicSort >> validateArguments [

	self validatePowerOfTwo: numberOfSignals named: 'numberOfSignals'
]
