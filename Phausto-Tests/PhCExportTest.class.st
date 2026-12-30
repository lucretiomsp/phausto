"
I test DSP>>export2CWithName:, the C export: one self-contained <name>.c per folder.

Every test exports into a fresh temporary folder (DSP class>>cExportFolder:) and deletes it afterwards.

testSoundsLikeTheFaustCommandLineExport exports the same Faust code with the faust command, compiles both C files into a small host program, moves the freq slider and compares the samples. The tests that need a C compiler or the faust command skip when there is none.
"
Class {
	#name : 'PhCExportTest',
	#superclass : 'TestCase',
	#instVars : [
		'dsp',
		'folder'
	],
	#category : 'Phausto-Tests',
	#package : 'Phausto-Tests'
}

{ #category : 'helpers' }
PhCExportTest >> cliExport [
	"The same Faust code exported by the faust command, with the same architecture and libraries."

	| source target |
	source := folder / 'cli' / 'source.dsp'.
	target := folder / 'cli' / (self exportName , '.c').
	source ensureCreateFile.
	source writeStreamDo: [ :s | s nextPutAll: self faustCode ].
	self runCommand: (String streamContents: [ :s |
				 s
					 nextPutAll: (self quoted: (self commandNamed: 'faust'));
					 nextPutAll: ' -lang c -cn ';
					 nextPutAll: self exportName;
					 nextPutAll: ' -a ';
					 nextPutAll: (self quoted: (PhPluginType architectureFolder / 'faustMinimalInlined.c') fullName);
					 nextPutAll: ' -I ';
					 nextPutAll: (self quoted: (FileLocator imageDirectory / 'librariesBundle' / 'faustLibs') fullName);
					 nextPutAll: ' -o ';
					 nextPutAll: (self quoted: target fullName);
					 space;
					 nextPutAll: (self quoted: source fullName) ]).
	^ target
]

{ #category : 'helpers' }
PhCExportTest >> commandNamed: aString [
	"The path of a command-line program, nil when it is not on the PATH."

	| found |
	found := (LibC resultOfCommand: 'command -v ' , aString) trimBoth.
	^ found ifEmpty: [ nil ]
]

{ #category : 'helpers' }
PhCExportTest >> compilerCommand [
	"The first C compiler on the PATH, nil when there is none."

	^ (self commandNamed: 'clang') ifNil: [ self commandNamed: 'gcc' ]
]

{ #category : 'helpers' }
PhCExportTest >> export [

	^ dsp export2CWithName: self exportName
]

{ #category : 'helpers' }
PhCExportTest >> exportName [

	^ 'PhCTest'
]

{ #category : 'helpers' }
PhCExportTest >> faustCode [
	"A sine with a slider for its frequency."

	^ 'import("stdfaust.lib");
process = os.osc(hslider("freq", 440, 50, 2000, 1));'
]

{ #category : 'helpers' }
PhCExportTest >> hostProgram [
	"A C program that finds the freq slider through buildUserInterface, sets it to its first
	 argument and prints 4410 samples (0.1 s at 44100 Hz), one per line."

	^ '#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "NAME.c"

static FAUSTFLOAT* freq = NULL;
static void openBox(void* ui, const char* label) {}
static void closeBox(void* ui) {}
static void declareNothing(void* ui, FAUSTFLOAT* zone, const char* key, const char* value) {}
static void slider(void* ui, const char* label, FAUSTFLOAT* zone, FAUSTFLOAT init, FAUSTFLOAT lo, FAUSTFLOAT hi, FAUSTFLOAT step)
{
	if (strcmp(label, "freq") == 0) freq = zone;
}

int main(int argc, char** argv)
{
	static FAUSTFLOAT samples[4410];
	FAUSTFLOAT* outputs[1] = { samples };
	UIGlue ui;
	NAME* dsp = newNAME();
	memset(&ui, 0, sizeof(ui));
	ui.openVerticalBox = ui.openHorizontalBox = ui.openTabBox = openBox;
	ui.closeBox = closeBox;
	ui.addHorizontalSlider = slider;
	ui.declare = declareNothing;
	initNAME(dsp, 44100);
	buildUserInterfaceNAME(dsp, &ui);
	if (argc < 2 || freq == NULL || getNumInputsNAME(dsp) != 0 || getNumOutputsNAME(dsp) != 1) return 1;
	*freq = (FAUSTFLOAT)atof(argv[1]);
	computeNAME(dsp, 4410, NULL, outputs);
	for (int i = 0; i < 4410; i++) printf("%.9f\n", (double)samples[i]);
	deleteNAME(dsp);
	return 0;
}
' copyReplaceAll: 'NAME' with: self exportName
]

{ #category : 'helpers' }
PhCExportTest >> quoted: aString [
	"aString as one single-quoted shell word."

	^ '''' , (aString copyReplaceAll: '''' with: '''\''''') , ''''
]

{ #category : 'helpers' }
PhCExportTest >> risingZeroCrossingsIn: samples [

	^ (2 to: samples size) count: [ :i | (samples at: i - 1) < 0 and: [ (samples at: i) >= 0 ] ]
]

{ #category : 'helpers' }
PhCExportTest >> runCommand: aString [
	"Runs a shell command, fails with its output unless it exits with 0. Answers the output."

	| output |
	output := (LibC resultOfCommand: aString , ' 2>&1; echo "exit:$?"') trimBoth.
	self assert: (output endsWith: 'exit:0') description: aString , String cr , output.
	^ (output allButLast: 6) trimBoth
]

{ #category : 'helpers' }
PhCExportTest >> samplesOf: aCFile at: aFrequency [
	"Compiles aCFile into the host program, runs it and answers the samples it computes."

	| host program |
	host := aCFile parent / 'host.c'.
	program := aCFile parent / 'host'.
	host ensureDelete.
	host writeStreamDo: [ :s | s nextPutAll: self hostProgram ].
	self runCommand:
		(self quoted: self compilerCommand) , ' -std=c99 -o ' , (self quoted: program fullName) , ' ' , (self quoted: host fullName)
		, ' -lm'.
	^ (self runCommand: (self quoted: program fullName) , ' ' , aFrequency asString) lines collect: [ :each | each asNumber asFloat ]
]

{ #category : 'running' }
PhCExportTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('PhCExportTest-' , UUID new asString).
	DSP cExportFolder: folder.
	dsp := DSP new generatedCode: self faustCode
]

{ #category : 'running' }
PhCExportTest >> tearDown [

	DSP cExportFolder: nil.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
PhCExportTest >> testAnswersCFileInItsFolder [

	| file |
	file := self export.
	self assert: file exists.
	self assert: file fullName equals: (folder / self exportName / (self exportName , '.c')) fullName
]

{ #category : 'tests' }
PhCExportTest >> testCFileCompilesAlone [

	self timeLimit: 60 seconds.
	self compilerCommand ifNil: [ ^ self skip: 'No C compiler on the PATH' ].
	self runCommand: (self quoted: self compilerCommand) , ' -std=c99 -fsyntax-only ' , (self quoted: self export fullName)
]

{ #category : 'tests' }
PhCExportTest >> testCFileDefinesTheDspFunctions [

	| contents |
	contents := self export contents.
	#( 'new' 'delete' 'init' 'compute' 'buildUserInterface' ) do: [ :each |
		self assert: (contents includesSubstring: each , self exportName , '(') description: each , self exportName , ' missing' ].
	self assert: (contents includesSubstring: '"freq"')
]

{ #category : 'tests' }
PhCExportTest >> testCFileNeedsNoFaustHeaders [

	self deny: (self export contents includesSubstring: '#include "')
]

{ #category : 'tests' }
PhCExportTest >> testDspWithoutFaustCodeFails [

	dsp generatedCode: nil.
	self should: [ self export ] raise: Error
]

{ #category : 'tests' }
PhCExportTest >> testExportReplacesPreviousFile [

	| file |
	file := folder / self exportName / (self exportName , '.c').
	file ensureCreateFile.
	file writeStreamDo: [ :s | s nextPutAll: 'stale' ].
	self export.
	self deny: (file contents beginsWith: 'stale')
]

{ #category : 'tests' }
PhCExportTest >> testFrequencySliderSetsThePitch [

	| samples |
	self timeLimit: 60 seconds.
	self compilerCommand ifNil: [ ^ self skip: 'No C compiler on the PATH' ].
	samples := self samplesOf: self export at: 880.
	self assert: samples size equals: 4410.
	self assert: (samples max closeTo: 1.0 precision: 0.01).
	"880 Hz for 0.1 s: 88 periods, give or take the one at the edge."
	self assert: ((self risingZeroCrossingsIn: samples) between: 87 and: 88)
]

{ #category : 'tests' }
PhCExportTest >> testInvalidFaustCodeFailsWithoutCFile [

	dsp generatedCode: 'process = noSuchFunction;'.
	self
		should: [ self export ]
		raise: Error
		withExceptionDo: [ :e | self assert: (e messageText includesSubstring: 'noSuchFunction') ].
	self deny: (folder / self exportName / (self exportName , '.c')) exists
]

{ #category : 'tests' }
PhCExportTest >> testNamesThatAreNotCIdentifiersFail [

	#( '' 'My Tone' '2Tone' 'a/b' 'tone-1' 'float' ) do: [ :each |
			self should: [ dsp export2CWithName: each ] raise: Error.
			self deny: folder exists ].
	self assert: (DSP isValidCIdentifier: '_Tone_2')
]

{ #category : 'tests' }
PhCExportTest >> testSoundsLikeTheFaustCommandLineExport [
	"The two C texts differ, because the faust command and the bundled libfaust are different
	 versions, so I compare what they compute."

	| fromPharo fromCli |
	self timeLimit: 60 seconds.
	self compilerCommand ifNil: [ ^ self skip: 'No C compiler on the PATH' ].
	(self commandNamed: 'faust') ifNil: [ ^ self skip: 'No faust command on the PATH' ].
	fromPharo := self export.
	fromCli := self cliExport.
	#( 440 880 ) do: [ :frequency |
			| ours theirs |
			ours := self samplesOf: fromPharo at: frequency.
			theirs := self samplesOf: fromCli at: frequency.
			self assert: ours size equals: 4410.
			self assert: theirs size equals: 4410.
			self assert: (ours max closeTo: 1.0 precision: 0.01).
			ours with: theirs do: [ :a :b | self assert: (a - b) abs < 0.0001 ] ]
]
