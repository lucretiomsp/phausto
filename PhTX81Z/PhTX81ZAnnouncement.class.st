"
I am what a `PhTX81Z` announces when its sound changes, so that views (the panel, its LCD) follow it without the synth knowing them.
"
Class {
	#name : 'PhTX81ZAnnouncement',
	#superclass : 'Announcement',
	#instVars : [
		'synth'
	],
	#category : 'PhTX81Z-Synth',
	#package : 'PhTX81Z',
	#tag : 'Synth'
}

{ #category : 'accessing' }
PhTX81ZAnnouncement >> synth [

	^ synth
]

{ #category : 'accessing' }
PhTX81ZAnnouncement >> synth: aSynth [

	synth := aSynth
]
