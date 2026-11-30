"
Like PhBitonicSort, but outputs the indices (0 .. N-1) of the inputs in ascending order of their values, instead of the values. Useful to sort one set of signals by another one.
The Faust definitions come from routes.lib 1.4.1 (class side faustDefinitions).

## Parameters
**numberOfSignals:** N, the number of signals to sort (power of two Integer constant)

Faust: `ro.bitonicSortIdx` (N in / N out)

## Example
```language=Pharo
""0.3, -0.2, 0.8, -0.5 -> 3, 1, 0, 2""
(PhBitonicSortIdx new numberOfSignals: 4) asDsp.
```
"
Class {
	#name : 'PhBitonicSortIdx',
	#superclass : 'PhBitonicSort',
	#category : 'Phausto-Routes',
	#package : 'Phausto',
	#tag : 'Routes'
}

{ #category : 'faust' }
PhBitonicSortIdx class >> faustDefinitions [
	"ro.bitonicSortIdx and its helpers, from routes.lib 1.4.1 (Dario Sanfilippo, MIT license)"

	^ 'route0idx(N, M, connectionList) = 
    route(N, M, si.vecOp((connectionList, par(i, outputs(connectionList), 1)), +));

comparatorDesIdx(x0, i0, x1, i1) = ba.if(cond, x1, x0) , ba.if(cond, i1, i0) , ba.if(cond, x0, x1) , ba.if(cond, i0, i1) with {
    cond = x1 > x0;
};
comparatorAscIdx(x0, i0, x1, i1) = ba.if(cond, x1, x0) , ba.if(cond, i1, i0) , ba.if(cond, x0, x1) , ba.if(cond, i0, i1) with {
    cond = x0 > x1;
};
comparatorIdx(0, x0, i0, x1, i1) = comparatorDesIdx(x0, i0, x1, i1);
comparatorIdx(1, x0, i0, x1, i1) = comparatorAscIdx(x0, i0, x1, i1);
comparatorDirectionsIdx(N, s) = par(i, N / 2, (i % (2 ^ (s + 1)) < (2 ^ s)));
bitonicRouteCompareInputListIdx(N, G) = inlets , outlets : ro.interleave(2 * N, 2) with {
    inlets = par(j, N / (2 * G) , par(i, G,
        2 * (i + j * (2 * G)) ,
        2 * (i + j * (2 * G)) + 1 ,
        2 * (i + G + j * (2 * G)) ,
        2 * (i + G + j * (2 * G)) + 1
    ));
    outlets = par(i, N, 2 * i , 2 * i + 1);
};
bitonicRouteCompareOutputListIdx(N, G) = inlets , outlets : ro.interleave(2 * N, 2) with {
    inlets = par(i, N, 2 * i , 2 * i + 1);
    outlets = par(j, N / (2 * G) , par(i, G,
        2 * (i + j * (2 * G)) ,
        2 * (i + j * (2 * G)) + 1 ,
        2 * (i + G + j * (2 * G)) ,
        2 * (i + G + j * (2 * G)) + 1
    ));
};
bitonicRouteInputIdx(N, G) = route0idx(2 * N, 2 * N, (bitonicRouteCompareInputListIdx(N, G)));
bitonicRouteOutputIdx(N, G) = route0idx(2 * N, 2 * N, (bitonicRouteCompareOutputListIdx(N, G)));
bitonicBuilderLayerIdx(N, s, p) = Y with {
    G = 2 ^ (s - p);
    D(i) = ba.pick(comparatorDirectionsIdx(N, s), i);
    Y = bitonicRouteInputIdx(N, G) : par(i, N / 2, comparatorIdx(D(i))) : bitonicRouteOutputIdx(N, G);
};
bitonicBuilderNetworkIdx(N) = Y with {
    S = rint(log2(N) - 1);
    Y = seq(s, S, seq(p, s + 1, bitonicBuilderLayerIdx(N, s, p)));
    log2(x) = log(x)/log(2.0);
};
bitonicSorterLayerIdx(N, s, p) = Y with {
    G = 2 ^ (s - p);
    Y = bitonicRouteInputIdx(N, G) : par(i, N / 2, comparatorIdx(1)) : bitonicRouteOutputIdx(N, G);
};
bitonicSorterNetworkIdx(N) = Y with {
    S = rint(log2(N) - 1);
    Y = seq(p, S + 1, bitonicSorterLayerIdx(N, S, p));
    log2(x) = log(x)/log(2.0);
};
bitonicSortIdx(N) = si.bus(N) , par(i, N, i) : ro.interleave(N, 2) : bitonicBuilderNetworkIdx(N) : bitonicSorterNetworkIdx(N) : par(i, N, ! , _);'
]

{ #category : 'faust' }
PhBitonicSortIdx class >> faustName [

	^ 'bitonicSortIdx'
]
