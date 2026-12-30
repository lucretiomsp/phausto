"
I am LibFaust, use me to execute functions from LibFaust
"
Class {
	#name : 'LibFaust',
	#superclass : 'FFILibrary',
	#category : 'Phausto-DynamicEngine',
	#package : 'Phausto',
	#tag : 'DynamicEngine'
}

{ #category : 'library path' }
LibFaust class >> ensurePathInDLLSearch [

	| currentPath librariesBundlePath |

	currentPath := OSPlatform current environment at: 'PATH'.
	librariesBundlePath := (FileLocator image parent / 'librariesBundle') resolve fullName.
	(currentPath includesSubstring: librariesBundlePath) ifTrue: [ ^self ].
	OSPlatform current environment at: 'PATH' put: librariesBundlePath , ';', currentPath .	

]

{ #category : 'export - bela' }
LibFaust >> createBelaCppFileFromString: aFaustProgram architecturePath: anArchitecturePath outputPath: anOutputPath [
	"libfaust writes aFaustProgram as a Bela render.cpp: C++ wrapped in the bela.cpp architecture,
	 to anOutputPath. -i inlines the Faust headers the architecture includes, as faust2bela does,
	 so the file builds on a board without Faust installed.
	 Answers libfaust's message, empty when it had nothing to say."

	^ self
		generateAuxFilesFromString: aFaustProgram
		arguments: { '-i'. '-a'. anArchitecturePath. '-lang'. 'cpp'. '-o'. anOutputPath }
]

{ #category : 'export - c' }
LibFaust >> createCFileFromString: aFaustProgram className: aName architecturePath: anArchitecturePath outputPath: anOutputPath [
	"libfaust writes aFaustProgram as C, wrapped in the architecture file, to anOutputPath.
	 aName (-cn) names the C struct and ends every function name. No -i: the architecture is
	 already inlined. Uses the bundled Faust libraries, like the live DSPs.
	 Answers libfaust's message, empty when it had nothing to say."

	^ self generateAuxFilesFromString: aFaustProgram arguments: {
			  '-a'.
			  anArchitecturePath.
			  '-lang'.
			  'c'.
			  '-cn'.
			  aName.
			  '-o'.
			  anOutputPath } , BoxAPI faustImportArguments
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString [
|errorBuffer|


errorBuffer := ByteArray new: 4096.

	^  self createCMajorFileFromString: aString buffer: errorBuffer
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString buffer: errorMsg [
| myArgv fileOutput |

fileOutput := FileLocator documents asAbsolute pathString .


	myArgv := ExternalAddress arrayOfStringsFrom:
		         #('-lang' 'cmajor' '-o' 'testOutput.cmajor').
	
	^ [
	  self
		  createCMajorFileFromString: aString 
		  buffer: errorMsg arguments: myArgv  ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString buffer: errorMsg argumentCount: argc arguments: argv [
	"libfaust writes aString as Cmajor, as told by the argc C strings in argv."

	^ self ffiCall:
		  #( bool generateCAuxFilesFromString
		     ( const char * 'MyApp',
		       const char * aString,
		       int argc,
		       void * argv,
		       ByteArray errorMsg ) )
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString buffer: errorMsg arguments: argv [ 

^ self ffiCall:
		   #( bool generateCAuxFilesFromString
        ( const char * 'MyApp', 
          const char * aString, 
          int 4, 
          void * argv, 
          ByteArray errorMsg
        )
    )
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString buffer: errorMsg withName: aName [
	"Writes <Documents>/cmajorPatches/<aName>/<aName>.cmajor: the Faust processor alone,
	 class named aName, with no architecture file around it. -lang cmajor-poly only
	 names the parameter endpoints event_<label> (plain cmajor names them after the Faust
	 internal variables, eventfHslider0); without -a nothing polyphonic is added."

	| arguments myArgv fileOutput cmajorPatchesDir patchDir |
	"we create the cmajorPatches folder in the documents folder if it not exists"
	cmajorPatchesDir := (FileLocator documents / 'cmajorPatches')
		                    ensureCreateDirectory.
	patchDir := (cmajorPatchesDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/' , aName
	              , '.cmajor'.

	arguments := {
		             '-lang'.
		             'cmajor-poly'.
		             '-cn'.
		             aName.
		             '-o'.
		             fileOutput }.
	myArgv := ExternalAddress arrayOfStringsFrom: arguments.

	^ [
	  self
		  createCMajorFileFromString: aString
		  buffer: errorMsg
		  argumentCount: arguments size
		  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorFileFromString: aString withName: aName [
|errorBuffer|


errorBuffer := ByteArray new: 4096.

	^  self createCMajorFileFromString: aString buffer: errorBuffer withName: aName
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorMIDIFileFromString: aString buffer: errorMsg arguments: argv [

	^ self ffiCall:
		  #( bool generateCAuxFilesFromString #( const char #* 'MyApp'
		        #, const char #* aString #, int 8 #, void #* argv #, ByteArray
		        errorMsg ) )
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorMIDIFileFromString: aString buffer: errorMsg withName: aName [

	| myArgv fileOutput cmajorPatchesDir patchDir architecturePath |
	"we locate the needed archictecture files"
	architecturePath  := (FileLocator imageDirectory / 'architecture/cmajor/poly-dsp.cmajor')  asAbsolute pathString .
	"we create the cmajorPatches folder in the documents folder if it not exists"
	cmajorPatchesDir := (FileLocator documents / 'cmajorPatches')
		                    ensureCreateDirectory.
	patchDir := (cmajorPatchesDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/' , aName
	              , '.cmajor'.


	myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-a'.
			          architecturePath .
			          '-lang'.
			          'cmajor-poly'.
			          '-cn'.
			          aName .
			          '-o'.
			          fileOutput }.

	^ [
	  self
		  createCMajorMIDIFileFromString: aString
		  buffer: errorMsg
		  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - cmajor' }
LibFaust >> createCMajorMIDIFileFromString: aString withName: aName [

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createCMajorMIDIFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aFaustProgram architecturePath: anArchitecturePath outputPath: anOutputPath [
	"libfaust writes aFaustProgram as C++, wrapped in the architecture file, to anOutputPath.
	 The caller decides both absolute paths. No -i: the architectures are already inlined.
	 Answers libfaust's message, empty when it had nothing to say."

	^ self
		generateAuxFilesFromString: aFaustProgram
		arguments: { '-a'. anArchitecturePath. '-lang'. 'cpp'. '-o'. anOutputPath }
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString buffer: errorMsg arguments: argv [ 

'chiamato cppexportrt' traceCr.

^ self ffiCall:
		   #( bool generateCAuxFilesFromString
        ( const char * 'MyApp', 
          const char * aString, 
          int 6, 
          void * argv, 
          ByteArray errorMsg
        )
    )
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString buffer: errorMsg withName: aName architecture: anArchitecture [

	| myArgv fileOutput cmajorPatchesDir patchDir architecturePath |
	"we locate the architecture file"
	architecturePath := (FileLocator documents
	                     / ('architecture/' , anArchitecture)) asAbsolute
		                    pathString.
	"we create the cmajorPatches folder in the documents folder if it not exists"
	cmajorPatchesDir := (FileLocator documents / 'faust2Juce')
		                    ensureCreateDirectory.
	patchDir := (cmajorPatchesDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/' , 'FaustEffect.h'.

myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-i'.
			          '-a'.
			          architecturePath .
			          '-lang'.
			          'cpp'.
			          '-o'.
			          fileOutput }.

	^ [
		  self
			  createFaustHeaderFileFromString: aString
			  buffer: errorMsg
			  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString buffer: errorMsg withName: aName architecture: anArchitecture type: aPluginType [ 

	| myArgv fileOutput faust2JuceDir patchDir architecturePath sourceDir |
	"we locate the architecture file"
	architecturePath := (FileLocator documents
	                     / ('architecture/' , anArchitecture)) asAbsolute
		                    pathString.
	"we create the cmajorPatches folder in the documents folder if it not exists"
	faust2JuceDir := (FileLocator documents / 'faust2Juce')
		                 ensureCreateDirectory.

	patchDir := (faust2JuceDir / aName) ensureCreateDirectory.

	sourceDir := (patchDir / 'Source') ensureCreateDirectory.

	fileOutput := sourceDir asAbsolute pathString , '/Faust'
	              , aPluginType , '.h'.

	myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-a'.
			          architecturePath.
			          '-lang'.
			          'cpp'.
			          '-o'.
			          fileOutput }.


	^ [
		  self
			  createFaustHeaderFileFromString: aString
			  buffer: errorMsg
			  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]

]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString withName: aName architecture: anArchitecture [

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createFaustHeaderFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
		  architecture: anArchitecture
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString withName: aName architecture: anArchitecture type: aPluginType [

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createFaustHeaderFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
		  architecture: anArchitecture
		  type: aPluginType
]

{ #category : 'export - juce' }
LibFaust >> createFaustHeaderFileFromString: aString withName: aName type: aPluginType [

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createFaustHeaderFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
		  type: aPluginType 
		   
]

{ #category : 'export - juce' }
LibFaust >> createFaustPolySynthHeaderFileFromString: aString buffer: errorMsg arguments: argv [ 

'chiamato cppexportrt' traceCr.

^ self ffiCall:
		   #( bool generateCAuxFilesFromString
        ( const char * 'MyApp', 
          const char * aString, 
          int 5, 
          void * argv, 
          ByteArray errorMsg
        )
    )
]

{ #category : 'export - juce' }
LibFaust >> createFaustPolySynthHeaderFileFromString: aString buffer: errorMsg withName: aName [

	| myArgv fileOutput faust2JuceDir patchDir architecturePath |
	"we locate the architecture file"
	architecturePath := (FileLocator documents
	                     / 'architecture/juce/juce-plugin.cpp')
		                    asAbsolute pathString.
	architecturePath inspect.
	"we create the cmajorPatches folder in the documents folder if it not exists"
	faust2JuceDir := (FileLocator documents / 'faust2Juce')
		                 ensureCreateDirectory.
	patchDir := (faust2JuceDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/'
	              , 'FaustPluginProcessor.cpp'.

	myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-i'.
			          '-a'.
			          '/Users/domenicocipriani/Documents/architecture/juce/juce-plugin.cpp'.
			          '-o'.
			          fileOutput }.
	"'a'.
			          architecturePath."

	^ [
		  self
			  createFaustPolySynthHeaderFileFromString: aString
			  buffer: errorMsg
			  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - juce' }
LibFaust >> createFaustPolySynthHeaderFileFromString: aString buffer: errorMsg withName: aName type: aPluginType [

	| myArgv fileOutput faust2JuceDir patchDir architecturePath |
	"we locate the architecture file"
	architecturePath := (FileLocator documents
	                     / 'architecture/juce/juce-plugin.cpp')
		                    asAbsolute pathString.
	architecturePath inspect.
	"we create the cmajorPatches folder in the documents folder if it not exists"
	faust2JuceDir := (FileLocator documents / 'faust2Juce')
		                 ensureCreateDirectory.
	patchDir := (faust2JuceDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/'
	              , 'FaustPluginProcessor.cpp'.

	myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-i'.
			          '-a'.
			          '/Users/domenicocipriani/Documents/architecture/juce/juce-plugin.cpp'.
			          '-o'.
			          fileOutput }.
	"'a'.
			          architecturePath."

	^ [
		  self
			  createFaustPolySynthHeaderFileFromString: aString
			  buffer: errorMsg
			  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - juce' }
LibFaust >> createFaustPolySynthHeaderFileFromString: aString withName: aName [

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createFaustPolySynthHeaderFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
]

{ #category : 'export - juce' }
LibFaust >> createFaustSynthHeaderFileFromString: aString buffer: errorMsg withName: aName [

	| myArgv fileOutput faust2JuceDir patchDir architecturePath |
	"we locate the architecture file"
	architecturePath := (FileLocator documents
	                     / 'architecture/juce/juce-plugin.cpp')
		                    asAbsolute pathString.

	"we create the faust2juce folder in the documents folder if it not exists"

	faust2JuceDir := (FileLocator documents / 'faust2Juce')
		                 ensureCreateDirectory.
	patchDir := (faust2JuceDir / aName) ensureCreateDirectory.

	fileOutput := patchDir asAbsolute pathString , '/' , 'FaustEffect.h'.

	myArgv := ExternalAddress arrayOfStringsFrom: {
			          '-i'.
			          '-a'.
			          '/Users/domenicocipriani/Documents/architecture/faustMinimal.h'.
			          '-lang'.
			          'cpp'.
			          '-o'.
			          fileOutput }.
	"'a'.
			          architecturePath."

	^ [
		  self
			  createFaustHeaderFileFromString: aString
			  buffer: errorMsg
			  arguments: myArgv ] ensure: [ myArgv freeArrayOfStrings ]
]

{ #category : 'export - juce' }
LibFaust >> createFaustSynthHeaderFileFromString: aString withName: aName [ 

	| errorBuffer |
	errorBuffer := ByteArray new: 4096.

	^ self
		  createFaustSynthHeaderFileFromString: aString
		  buffer: errorBuffer
		  withName: aName
]

{ #category : 'generate' }
LibFaust >> generateAuxFilesFromString: aFaustProgram argc: anInteger argv: argv buffer: errorMsg [
	"FFI. Unlike the older calls with a hardcoded int 5 or int 6, argc is passed in,
	 so it can never disagree with the argument array."

	^ self ffiCall: #( bool generateCAuxFilesFromString ( const char * 'MyApp', const char * aFaustProgram, int anInteger, void * argv, ByteArray errorMsg ) )

]

{ #category : 'generate' }
LibFaust >> generateAuxFilesFromString: aFaustProgram arguments: anArray [
	"Runs the Faust compiler on aFaustProgram with the command-line options anArray, such as
	 { '-lang'. 'cpp'. '-o'. aPath }. Answers libfaust's message, empty when it had nothing to say.
	 Fails with that message when libfaust reports an error (it may leave an empty output file).
	 libfaust can also answer true without writing anything, so callers check their output file."

	| argv errorBuffer succeeded message |
	errorBuffer := ByteArray new: 4096.
	argv := ExternalAddress arrayOfStringsFrom: anArray.
	succeeded := [ self
		generateAuxFilesFromString: aFaustProgram
		argc: anArray size
		argv: argv
		buffer: errorBuffer ] ensure: [ argv freeArrayOfStrings ].
	message := (errorBuffer asString copyUpTo: Character null) trimBoth.
	succeeded ifFalse: [ self error: 'Faust: ' , message ].
	^ message
]

{ #category : 'export - juce' }
LibFaust >> headerFolderFor: aName [
	"Where the C function writes the Faust header: a folder it picks itself.
	 Remove once the destination path is passed to it."

	^ FileLocator documents / 'faust2Juce' / aName / 'Source'
]

{ #category : 'accessing - platform' }
LibFaust >> macLibraryName [

	^ FFIMacLibraryFinder findLibrary: 'librariesBundle/libfaust.2.dylib'
]

{ #category : 'accessing - platform' }
LibFaust >> unix64LibraryName [

	^ FFIUnix64LibraryFinder findLibrary: 'librariesBundle/libfaust.so'
]

{ #category : 'accessing - platform' }
LibFaust >> win32LibraryName [

	LibFaust ensurePathInDLLSearch.

	^ FFIWindowsLibraryFinder new findLibrary:
		  'librariesBundle\libfaust.dll'
]
