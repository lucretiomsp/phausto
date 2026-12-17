"
I am the Baseline of Phausto
"
Class {
	#name : 'BaselineOfPhausto',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPhausto',
	#package : 'BaselineOfPhausto'
}

{ #category : 'baselines' }
BaselineOfPhausto >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec postLoadDoIt: #copyLibraries.

			spec package: 'Phausto' with: [ spec postLoadDoIt: #copyTurboSamples ].
			spec package: 'Phausto-Tests' with: [ spec requires: #( 'Phausto' ) ].

			spec group: 'default' with: #( 'Phausto' 'Phausto-Tests' ).

			spec group: 'ci' with: #( 'Phausto' 'Phausto-Tests' ) ]
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyARM64LibrariesFrom: repoDirectory [
	"Libs for ARM64 are stored in a dmg file, copied with a command equivalent to:
	[ dmg attach copyTo: (imgDirPath / 'librariesBundle') ensureCreateDirectory ]
		ensure: [ dmg detach ]"

	| imgDirPath command |
	imgDirPath := Smalltalk imagePath copyUpToLast: $/.
	command := String streamContents: [ :s |
		           s << '(hdiutil attach "'
		             << (repoDirectory / 'phaustoLibrariesM1.dmg') pathString
		             << '" -mountpoint /Volumes/phaustoLibrariesM1 -nobrowse -readonly'
		             << ' && mkdir -m 777 -p "' << imgDirPath << '/librariesBundle"'
		             << ' && cp -R /Volumes/phaustoLibrariesM1/* "'
		             << imgDirPath << '/librariesBundle"'
		             << '); hdiutil detach /Volumes/phaustoLibrariesM1' ].
	command traceCr.
	(LibC runCommand: command) = 0 ifFalse: [ self warnCopyFailed ]
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyAllResources [
	"Fetch the phausto-resources release zip and fan out its folders next to the image."

	| imageDir tmp zip extracted |
	imageDir := FileLocator imageDirectory asFileReference.
	"Skip if already fetched."
	(imageDir / 'librariesBundle') exists ifTrue: [ ^ self ].

	[ tmp := FileLocator temp asFileReference.
	  zip := tmp / 'phausto-resources.zip'.
	  ZnClient new
		url: 'https://github.com/lucretiomsp/phausto-resources/releases/download/resources/phausto-resources.zip';
		downloadTo: zip.

	  extracted := tmp / 'phausto-resources-extracted'.
	  extracted exists ifTrue: [ extracted deleteAll ].
	  ZipArchive new
		readFrom: zip;
		extractAllTo: extracted.

	  "Fan out — move each folder to its destination."
	  #( 'librariesBundle' 'TurboSamples' 'architectures' ) do: [ :folder |
		| src dst |
		src := extracted / folder.
		dst := imageDir / folder.
		src exists ifTrue: [
			dst exists ifTrue: [ dst deleteAll ].
			src copyAllTo: dst ] ].

	  zip delete.
	  extracted deleteAll ]
		on: Error
		do: [ :e | self warnCopyFailed  ]

]

{ #category : 'utilities' }
BaselineOfPhausto >> copyArchitecture [

	| destination |
	destination := FileLocator imageDirectory asFileReference / 'architecture'.
	IceRepository registry
		detect: [ :each | each includesPackageNamed: self class packageName ]
		ifFound: [ :repository |
			| source |
			source := repository location / 'architecture'.
			source exists ifFalse: [
				('architecture folder not found at: ' , source asString) traceCr.
				^ self ].
			('Copying architecture from ' , source asString , ' to ' , destination asString) traceCr.
			destination exists ifTrue: [ destination deleteAll ].
			source copyAllTo: destination ]
		ifNone: [ 'Could not find repository to copy the architecture folder' traceCr ]
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyLibraries [
	"Copy the libraries from the Phausto Git directory to the image directory."

	IceRepository registry
		detect: [ :each | each includesPackageNamed: self class packageName ]
		ifFound: [ :registry |
			self copyLibrariesFrom: registry subdirectoryReference ]
		ifNone: [ self warnCopyFailed ]
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyLibrariesFrom: repoDirectory [

	| platform source |
	platform := OSPlatform current.
	(platform isMacOS and: [ platform processorArchitecture = 'arm64' ])
		ifTrue: [ ^ self copyARM64LibrariesFrom: repoDirectory ].

	source := repoDirectory / (platform isMacOS
		           ifTrue: [ 'librariesBundle_mac_intel.zip' ]
		           ifFalse: [
			           platform isUnix
				           ifTrue: [ 'librariesBundle_Linux.zip' ]
				           ifFalse: [ 'librariesBundle_windows_intel.zip' ] ]).

	('Unzip ' , source asString , ' into ' , Smalltalk imagePath asFileReference parent asString) traceCr.

	ZipArchive
		extractFrom: source
		to: Smalltalk imagePath asFileReference parent
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyPackageResources [
	"Everything the Phausto package needs next to the image."

	self
		copyTurboSamples;
		copyArchitecture
]

{ #category : 'utilities' }
BaselineOfPhausto >> copyTurboSamples [
	"Copy the TurboSamples folder next to the current image."

	| destination |
	destination := FileLocator imageDirectory asFileReference / 'TurboSamples'.
	destination exists ifTrue: [
		'TurboSamples already present next to the image, skipping copy.' traceCr.
		^ self ].
	IceRepository registry
		detect: [ :each | each includesPackageNamed: self class packageName ]
		ifFound: [ :repository |
			| source |
			source := repository subdirectoryReference / 'TurboSamples'.
			source exists ifFalse: [
				('TurboSamples folder not found at: ' , source asString) traceCr.
				^ self ].
			('Copying TurboSamples from ' , source asString , ' to ' , destination asString) traceCr.
			destination ensureCreateDirectory.
			source copyAllTo: destination ]
		ifNone: [ 'Could not find repository to copy TurboSamples' traceCr ]
]

{ #category : 'utilities' }
BaselineOfPhausto >> logDirectories [

	Character cr traceCr.

	'Iceberg repositories:' traceCr.
	Transcript trace: (Character cr join: IceRepository registry).

	Character cr traceCr.
	Character cr traceCr.

	'Image directory:' traceCr.
	Smalltalk imageDirectory traceCr.

	Character cr traceCr
]

{ #category : 'utilities' }
BaselineOfPhausto >> warnCopyFailed [

	<debuggerCompleteToSender>
	self logDirectories.
	
	Warning signal:
		'Failed to install Faust libraries, they must be copied to the image directory manually, see https://github.com/lucretiomsp/phausto/wiki'
]
