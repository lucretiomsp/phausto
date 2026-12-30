"
Opaque structure representing a DSP object.
The DSP object describes the sound being played.
Create a new DSP with DSP create: aSTringWithAValidFaustProgram, for example:
myDsp = DSP create: ''import(""stdfaust.lib""); process = os.osc(400)'.

Then initialize the dsp
myDsp init.

Start the sound
myDsp start.

Stop the sound:
myDsp stop.

"
Class {
	#name : 'DSP',
	#superclass : 'FFIOpaqueObject',
	#instVars : [
		'name',
		'isInitialized',
		'generatedCode',
		'displayedUI',
		'parameters',
		'isMIDI',
		'source',
		'parameterStore',
		'pluginIdentity',
		'announcer'
	],
	#classVars : [
		'defaultName',
		'destroyMutex',
		'initializedDSP',
		'initializedDSPs'
	],
	#classInstVars : [
		'juceExportFolder',
		'belaExportFolder',
		'cExportFolder'
	],
	#category : 'Phausto-DSP',
	#package : 'Phausto',
	#tag : 'DSP'
}

{ #category : 'accessing' }
DSP class >> belaExportFolder [
	"Where createBelaCppFileNamed: writes one Bela project per name."

	^ belaExportFolder ifNil: [ FileLocator documents / 'belaPatches' ]
]

{ #category : 'accessing' }
DSP class >> belaExportFolder: aFileReference [
	"nil restores the default."

	belaExportFolder := aFileReference
]

{ #category : 'testing' }
DSP class >> blockUsesInvalidDSP: aBlock [
	"Answer whether aBlock (a callback, typically) captured an invalid DSP: as its receiver, as a
	 copied value (or inside the temp vector of a written temp), or in its outer context"

	| candidates |
	(aBlock isKindOf: BlockClosure) ifFalse: [ ^ false ].
	candidates := OrderedCollection with: aBlock receiver.
	1 to: aBlock numCopiedValues do: [ :index |
			| value |
			value := aBlock copiedValueAt: index.
			candidates add: value.
			value class == Array ifTrue: [ candidates addAll: value ] ].
	aBlock outerContext ifNotNil: [ :context |
			candidates add: context receiver.
			[ 1 to: context numTemps do: [ :index | candidates add: (context tempAt: index) ] ]
				on: Error
				do: [ :error | "an odd context: what we have is enough" ] ].
	^ candidates anySatisfy: [ :each | self isInvalid: each ]
]

{ #category : 'export - c' }
DSP class >> cExportFolder [
	"Where export2CWithName: writes one folder per name."

	^ cExportFolder ifNil: [ FileLocator documents / 'faust2C' ]
]

{ #category : 'export - c' }
DSP class >> cExportFolder: aFileReference [
	"nil restores the default."

	cExportFolder := aFileReference
]

{ #category : 'instance creation' }
DSP class >> create: aStringWithFaustCode [
	"create a new dsp from a string with valid Faust code"

	| currentDsp |
	currentDsp := PhaustoDynamicEngine uniqueInstance createDsp:
		              aStringWithFaustCode.
	
	currentDsp isNull ifTrue: [
		self error: PhaustoDynamicEngine uniqueInstance getLastError ].
	currentDsp name: 'MyApp'.

	^ currentDsp
]

{ #category : 'instance creation' }
DSP class >> create: aStringWithFaustCode withName: aName [
	"create a new dsp from a string with valid Faust code"

	| currentDsp |
	currentDsp := PhaustoDynamicEngine uniqueInstance createDsp:
		              aStringWithFaustCode withName: aName.
	currentDsp isNull ifTrue: [
		self error: PhaustoDynamicEngine uniqueInstance getLastError ].
	currentDsp name: aName .

	^ currentDsp
]

{ #category : 'accessing - defaults' }
DSP class >> defaultName [

^ defaultName 
]

{ #category : 'accessing' }
DSP class >> destroyMutex [
	"Serializes the destruction of DSPs: see DSP >> #destroy"

	^ destroyMutex ifNil: [ destroyMutex := Mutex new ]
]

{ #category : 'class initialization' }
DSP class >> initialize [

	defaultName := '/MyApp/'.
	self registerForSessionStartUp
]

{ #category : 'accessing' }
DSP class >> initializedDSP [

	^ initializedDSP ifNil: [ initializedDSP := DSP new ]
]

{ #category : 'accessing' }
DSP class >> initializedDSP: anObject [

	initializedDSP := anObject
]

{ #category : 'class initialization' }
DSP class >> initializedDSPs [
	^ initializedDSPs ifNil: [ initializedDSPs := IdentitySet new ]
]

{ #category : 'exceptions' }
DSP class >> invalidException [

Smalltalk
	at: #Performance
	ifPresent: [ :perf | perf uniqueInstance stop ].
	Transcript
		clear;
		show: 'This DSP is not valid - check its creation'
			, PhaustoDynamicEngine uniqueInstance getLastError;
		open
]

{ #category : 'testing' }
DSP class >> isInvalid: anObject [
	"Answer whether anObject is a DSP whose native object no longer exists (null handle), as
	 every DSP of the previous session after an image restart"

	^ (anObject isKindOf: DSP) and: [ anObject isNull ]
]

{ #category : 'export - c' }
DSP class >> isValidCIdentifier: aString [
	"True when aString can name a C type: ASCII letters, digits and underscores, not starting
	 with a digit, and not a C keyword."

	aString isEmptyOrNil ifTrue: [ ^ false ].
	aString first isDigit ifTrue: [ ^ false ].
	(aString allSatisfy: [ :each | each asInteger < 128 and: [ each isAlphaNumeric or: [ each = $_ ] ] ]) ifFalse: [ ^ false ].
	^ (#( 'auto' 'break' 'case' 'char' 'const' 'continue' 'default' 'do' 'double' 'else' 'enum' 'extern' 'float' 'for' 'goto' 'if'
	      'inline' 'int' 'long' 'register' 'restrict' 'return' 'short' 'signed' 'sizeof' 'static' 'struct' 'switch' 'typedef'
	      'union' 'unsigned' 'void' 'volatile' 'while' ) includes: aString) not
]

{ #category : 'accessing' }
DSP class >> juceExportFolder [
	"Where export2JuceWithName: writes one project per plugin."

	^ juceExportFolder ifNil: [ FileLocator documents / 'phausto2juce' ]
]

{ #category : 'accessing' }
DSP class >> juceExportFolder: aFileReference [
	"nil restores the default."

	juceExportFolder := aFileReference
]

{ #category : 'exceptions' }
DSP class >> paramException [

^ 'Invalid parameter' inspect

"	^ Error new signal:
		  'This parameter does not exist, check the DSP code'
		  , PhaustoDynamicEngine uniqueInstance getLastError "
]

{ #category : 'system startup' }
DSP class >> purgeInvalidDSPs [
	"Remove from the registry every DSP whose native object no longer exists (null handle),
	 marking it as not initialized. Answer the DSPs removed"

	| invalid |
	invalid := #(  ).
	self destroyMutex critical: [
			invalid := self initializedDSPs select: [ :each | each isNull ].
			invalid do: [ :each | each isInitialized: false ].
			self initializedDSPs removeAll: invalid ].
	^ invalid asArray
]

{ #category : 'class initialization' }
DSP class >> register: aDsp [
	self initializedDSPs add: aDsp

]

{ #category : 'system startup' }
DSP class >> registerForSessionStartUp [
	"Ask the session manager to send #startUp: to the class at each image start, so that
	 DSPs whose native object did not survive the restart are dropped from the registry"

	SessionManager default register: (ClassSessionHandler forClassNamed: self name)
]

{ #category : 'exporting' }
DSP class >> removeCmajorGroupsIn: aCmajorFile [
	"Rewrites aCmajorFile without the group annotations libfaust puts on every endpoint"

	| source |
	source := aCmajorFile contents.
	aCmajorFile ensureDelete.
	aCmajorFile writeStreamDo: [ :stream |
		stream nextPutAll: (self withoutCmajorGroups: source) ]
]

{ #category : 'accessing' }
DSP class >> rendererType [

	| rtype |
	"if Mac and not Apple Silicon, renderer type 0 = PortAudio
	if Windows, renderer type = 1
	"
	rtype := 0.
	OSPlatform current family = #MacOSX ifTrue: [ OSPlatform current processorArchitecture = 'arm64' ifTrue: [ rtype := 3 ] ].
	OSPlatform current family = #Windows ifTrue: [ rtype := 1 ].
	OSPlatform current family = #Unix ifTrue: [ rtype := 1 ].
	^ rtype
]

{ #category : 'system startup' }
DSP class >> runStartUpCleanups [
	"Run every <phaustoStartUp> method on its class. A failing one is reported on the Transcript
	 and does not stop the others, nor the image start-up"

	self startUpCleanupMethods do: [ :method |
			[ method methodClass instanceSide perform: method selector ]
				on: Error
				do: [ :error |
						('Phausto start-up cleanup {1} failed: {2}' format: {
								 method printString.
								 error messageText }) traceCr ] ]
]

{ #category : 'system startup' }
DSP class >> startUp: resuming [
	"When the image starts again, every native DSP of the previous session is gone and FFI has
	 nulled their handles. Drop them from the registry, then let every package forget the ones
	 it still holds (class-side methods tagged <phaustoStartUp>, see #runStartUpCleanups), so
	 that they and their generated code can be garbage collected"

	resuming ifFalse: [ ^ self ].
	self purgeInvalidDSPs.
	self runStartUpCleanups
]

{ #category : 'system startup' }
DSP class >> startUpCleanupMethods [
	"The class-side methods tagged <phaustoStartUp>: each one forgets the invalid DSPs its class
	 holds. Packages add theirs without Phausto knowing about them"

	^ ((Pragma allNamed: #phaustoStartUp)
		   collect: [ :each | each method ]
		   thenSelect: [ :each | each methodClass isClassSide ]) asArray
]

{ #category : 'exceptions' }
DSP class >> uninitializedException [



^ 'Uninitialized DSP !' inspect.
	"^ Error new signal:
		  'This DSP is not initialzed, so it cannot be destroyed'
		  , PhaustoDynamicEngine uniqueInstance getLastError "
]

{ #category : 'class initialization' }
DSP class >> unregister: aDsp [
	self initializedDSPs remove: aDsp ifAbsent: [ ]
]

{ #category : 'exporting' }
DSP class >> withoutCmajorGroups: aCmajorSource [
	"libfaust annotates every endpoint with its Faust path, group: ""/MyApp/feedback"",
	 and Cmajor shows that path in front of the slider name: drop the annotation"

	| marker start end close |
	marker := ', group: "'.
	^ String streamContents: [ :out |
			  start := 1.
			  [
				  (end := aCmajorSource findString: marker startingAt: start) > 0 and: [
					  (close := aCmajorSource indexOf: $" startingAt: end + marker size) > 0 ] ] whileTrue: [
					  out nextPutAll: (aCmajorSource copyFrom: start to: end - 1).
					  start := close + 1 ].
			  out nextPutAll: (aCmajorSource copyFrom: start to: aCmajorSource size) ]
]

{ #category : 'API - accessing' }
DSP >> allParameters [
	"show in transcript alla vailable parameters for this DSP"

	| params |
	params := OrderedCollection new.
	self isInitialized
		ifTrue: [
			0 to: self getParamCount - 1 do: [ :i |
			params add: (self getParamAddress: i) afterLastSlash ].
			^ params asArray ]
		ifFalse: [ Error new signal: 'This DSP is not initialized'. Performance uniqueInstance stop. ]
]

{ #category : 'announcing' }
DSP >> announceDestroyed [
	"tell the subscribers (UI windows, ...) that this DSP is gone"

	announcer ifNotNil: [ :a | a announce: (PhDspDestroyed dsp: self) ]
]

{ #category : 'announcing' }
DSP >> announcer [
	"announces PhDspDestroyed when the DSP is destroyed, so a UI can close itself"

	^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : 'exporting - apvts' }
DSP >> apvtsDescriptorRowFor: aParameter [
	"One Descriptor row. Field order must match the struct in asPhaustoParamsHeader."

	^ String streamContents: [ :s |
		s nextPutAll: '        { "'; nextPutAll: aParameter parameterID;
		  nextPutAll: '", "'; nextPutAll: aParameter address;
		  nextPutAll: '", "'; nextPutAll: aParameter label;
		  nextPutAll: '", ';
		  nextPutAll: (self cppFloat: aParameter minValue); nextPutAll: ', ';
		  nextPutAll: (self cppFloat: aParameter maxValue); nextPutAll: ', ';
		  nextPutAll: (self cppFloat: aParameter initValue); nextPutAll: ', ';
		  nextPutAll: (self cppFloat: aParameter stepValue); nextPutAll: ', ';
		  nextPutAll: aParameter isToggle printString;
		  nextPutAll: ' },' ]
]

{ #category : 'exporting - apvts' }
DSP >> apvtsParameterControls [
	^ self apvtsParameterControlsFrom: self getJSON
]

{ #category : 'exporting - apvts' }
DSP >> apvtsParameterControlsFrom: aJsonString [ 
	^ self apvtsParameterControlsFrom: aJsonString for: PhEffectPluginType new

]

{ #category : 'exporting - apvts' }
DSP >> apvtsParameterControlsFrom: aJsonString for: aPluginType [
	"Host parameters sorted by address. PhParameterSet checks the IDs; the label check is C++'s."

	| kept |
	kept := (PhParameterSet fromJSON: aJsonString) hostParametersFor: aPluginType.
	kept
		detect: [ :each | each label includesAnyOf: '"\' ]
		ifFound: [ :each | self error: 'Label breaks the C++ string literal: ' , each label ].
	^ kept
]

{ #category : 'converting' }
DSP >> asCMakeListsFor: aPhPluginIdentity type: aPluginType [
    | target |
    target := aPhPluginIdentity productName.
    ^ '# CMakeLists.txt generated by Phausto for a Faust/JUCE plugin.
# Configure + build:  cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build
# Use a local JUCE instead of fetching:  cmake -B build -DJUCE_PATH=/path/to/JUCE

cmake_minimum_required(VERSION 3.22)

project(' , target , ' VERSION 1.0.0)

if(DEFINED JUCE_PATH)
    add_subdirectory(${JUCE_PATH} JUCE)
else()
    include(FetchContent)
    FetchContent_Declare(JUCE
        GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
        GIT_TAG 9.0.5
        GIT_SHALLOW TRUE)
    FetchContent_MakeAvailable(JUCE)
endif()

' , (self cmakeJuceAddPluginFor: aPhPluginIdentity type: aPluginType) , '
juce_generate_juce_header(' , target , ')

target_sources(' , target , '
    PRIVATE
        Source/PluginProcessor.cpp
        Source/PluginEditor.cpp)

target_compile_features(' , target , ' PUBLIC cxx_std_17)

target_compile_definitions(' , target , '
    PUBLIC
        JUCE_WEB_BROWSER=0
        JUCE_USE_CURL=0
        JUCE_VST3_CAN_REPLACE_VST2=0)

target_link_libraries(' , target , '
    PRIVATE
        juce::juce_audio_utils
        juce::juce_gui_extra
    PUBLIC
        juce::juce_recommended_config_flags
        juce::juce_recommended_lto_flags
        juce::juce_recommended_warning_flags)
'
]

{ #category : 'exporting' }
DSP >> asCmajorPolyWrapperFor: aName [
	"write the cmajor polyWrapper for the patch / by default 16 voices polyphony"

	| cmajorPatchesDir patchDir fileToWrite |
	"we create the cmajorPatches folder in the documents folder if it not exists"
	cmajorPatchesDir := (FileLocator documents / 'cmajorPatches')
		                    ensureCreateDirectory.
	patchDir := (cmajorPatchesDir / aName) ensureCreateDirectory.
	fileToWrite := patchDir / (aName , 'polyWrapper' , '.cmajor').
	"delete the file if the file already exists and create another one. maybe should we ask for overwrite?"
	fileToWrite exists ifTrue: [ fileToWrite delete ].
	fileToWrite writeStream
		nextPutAll:
			(self getUIItemsLabeledDictionary asCmajorPolyWrapperFor: aName);
		close
]

{ #category : 'converting' }
DSP >> asJucerFor: aPhPluginIdentity type: aPluginType [
    | product isSynth wantsMidi |
    product := aPhPluginIdentity productName.
    isSynth := aPluginType isSynth ifTrue: [ '1' ] ifFalse: [ '0' ].
    wantsMidi := aPluginType acceptsMidi ifTrue: [ '1' ] ifFalse: [ '0' ].
    ^ '<?xml version="1.0" encoding="UTF-8"?>

<JUCERPROJECT id="FaustPlugin"
              name="' , product , '"
              projectType="audioplug"
              version="1.0.0"
              bundleIdentifier="' , aPhPluginIdentity bundleIdentifier , '"
              companyName="' , aPhPluginIdentity companyName , '"
              pluginName="' , product , '"
              pluginDesc="A Faust-based audio plugin made with Pharo"
              pluginManufacturer="' , aPhPluginIdentity companyName , '"
              pluginManufacturerCode="' , aPhPluginIdentity manufacturerCode , '"
              pluginCode="' , aPhPluginIdentity pluginCode , '"
              pluginChannelConfigs=""
              pluginIsSynth="' , isSynth , '"
              pluginWantsMidiInput="' , wantsMidi , '"
              pluginProducesMidiOut="0"
              pluginIsMidiEffect="0"
              pluginEditorRequiresKeys="0"
              pluginAUExportPrefix="' , product , 'pluginAU"
              pluginRTASCategory=""
              aaxIdentifier="' , aPhPluginIdentity bundleIdentifier , '"
              pluginVSTCategory="' , aPluginType jucerVstCategory , '"
              buildVST="0"
              buildVST3="1"
              buildAU="1"
              buildAUv3="0"
              buildRTAS="0"
              buildAAX="1"
              buildStandalone="1"
              enableIAA="0">

  <MAINGROUP id="main" name="' , product , 'Plugin">
    <GROUP id="source" name="Source">
      <FILE id="cpp01" name="PluginProcessor.cpp" compile="1" resource="0" file="Source/PluginProcessor.cpp"/>
      <FILE id="hdr01" name="PluginProcessor.h" compile="0" resource="0" file="Source/PluginProcessor.h"/>
      <FILE id="hdr02" name="Faust' , aPluginType typeName , '.h" compile="0" resource="0" file="Source/Faust' , aPluginType typeName , '.h"/>
      <FILE id="cpp02" name="PluginEditor.cpp" compile="1" resource="0" file="Source/PluginEditor.cpp"/>
      <FILE id="hdr03" name="PluginEditor.h" compile="0" resource="0" file="Source/PluginEditor.h"/>
      <FILE id="hdr04" name="PhaustoParams.h" compile="0" resource="0" file="Source/PhaustoParams.h"/>
    </GROUP>
  </MAINGROUP>

  <MODULES>
    <MODULE id="juce_audio_basics"          showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_devices"         showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_formats"         showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_plugin_client"   showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_processors"      showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_processors_headless" showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_audio_utils"           showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_core"                  showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_data_structures"       showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_events"                showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_graphics"              showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_gui_basics"            showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
    <MODULE id="juce_gui_extra"             showAllCode="1" useLocalCopy="0" useGlobalPath="1"/>
  </MODULES>

  <EXPORTFORMATS>
    <XCODE_MAC targetFolder="Builds/MacOSX">
      <CONFIGURATIONS>
        <CONFIGURATION name="Debug"   isDebug="1" optimisation="1" targetName="' , product , '"/>
        <CONFIGURATION name="Release" isDebug="0" optimisation="3" targetName="' , product , '"/>
      </CONFIGURATIONS>
    </XCODE_MAC>
    <VS2022 targetFolder="Builds/VisualStudio2022">
      <CONFIGURATIONS>
        <CONFIGURATION name="Debug"   isDebug="1" optimisation="1" targetName="' , product , '"/>
        <CONFIGURATION name="Release" isDebug="0" optimisation="3" targetName="' , product , '"/>
      </CONFIGURATIONS>
    </VS2022>
    <LINUX_MAKE targetFolder="Builds/LinuxMakefile">
      <CONFIGURATIONS>
        <CONFIGURATION name="Debug"   isDebug="1" optimisation="1" targetName="' , product , '"/>
        <CONFIGURATION name="Release" isDebug="0" optimisation="3" targetName="' , product , '"/>
      </CONFIGURATIONS>
    </LINUX_MAKE>
  </EXPORTFORMATS>

</JUCERPROJECT>
'
]

{ #category : 'exporting - apvts' }
DSP >> asPhaustoParamsHeader [
	^ self asPhaustoParamsHeaderFrom: self getJSON
]

{ #category : 'exporting' }
DSP >> asPhaustoParamsHeaderFrom: aJsonString [ 
"keep the legacy zero-arg for backward compatibility"
	^ self asPhaustoParamsHeaderFrom: aJsonString for: PhEffectPluginType new

]

{ #category : 'exporting' }
DSP >> asPhaustoParamsHeaderFrom: aJsonString for: aPluginType [ 
	"Single source of truth. Synth types exclude MIDI-driven controls."

	^ String streamContents: [ :s |
		s nextPutAll: '#pragma once
// Generated by Phausto from the Faust DSP JSON. Do not edit.
#include <JuceHeader.h>

namespace PhaustoParams
{
    struct Descriptor {
        const char* id;
        const char* faustPath;
        const char* label;
        float min, max, def, step;
        bool isToggle;
    };

    static const Descriptor table[] = {'; lf.
		(self apvtsParameterControlsFrom: aJsonString for: aPluginType) do: [ :c |
			s nextPutAll: (self apvtsDescriptorRowFor: c); lf ].
		s nextPutAll: '    };

    static constexpr int count = (int) (sizeof (table) / sizeof (Descriptor));

    inline juce::AudioProcessorValueTreeState::ParameterLayout createLayout()
    {
        juce::AudioProcessorValueTreeState::ParameterLayout layout;
        for (auto& d : table)
        {
            if (d.isToggle)
                layout.add (std::make_unique<juce::AudioParameterBool> (
                    juce::ParameterID { d.id, 1 }, d.label, d.def > 0.5f));
            else
                layout.add (std::make_unique<juce::AudioParameterFloat> (
                    juce::ParameterID { d.id, 1 }, d.label,
                    juce::NormalisableRange<float> (d.min, d.max, d.step), d.def));
        }
        return layout;
    }
}
'; lf ]

]

{ #category : 'converting' }
DSP >> asPluginProcessorCppAPVTSFor: aPluginType [
	"The only translation unit that includes the Faust header. The plugin type
	 supplies how fDSP is built, initialised, fed parameters and chunked."

	| proc |
	proc := aPluginType typeName , 'AudioProcessor'.
	^ '#include "PluginProcessor.h"
#include "PluginEditor.h"
#include "Faust' , aPluginType typeName , '.h"

juce::AudioProcessorValueTreeState::ParameterLayout ' , proc , '::createParameterLayout()
{
    return PhaustoParams::createLayout();
}

' , proc , '::' , proc , '()
    : AudioProcessor (' , aPluginType busesPropertiesCpp , '),
      apvts (*this, nullptr, "PARAMETERS", createParameterLayout())
{
' , aPluginType dspConstructionCpp , '
    fUI = std::make_unique<MapUI>();
    fDSP->buildUserInterface (fUI.get());

    for (int i = 0; i < PhaustoParams::count; ++i)
    {
        raw[i] = apvts.getRawParameterValue (PhaustoParams::table[i].id);
        jassert (raw[i] != nullptr);
    }
}

' , proc , '::~' , proc , '() = default;

void ' , proc , '::prepareToPlay (double sampleRate, int samplesPerBlock)
{
' , aPluginType dspInitCpp , '
    channels.prepare (fDSP->getNumInputs(), fDSP->getNumOutputs(),
                      getTotalNumInputChannels(), getTotalNumOutputChannels(),
                      ' , aPluginType computeBlockSizeCpp , ');
}

bool ' , proc , '::isBusesLayoutSupported (const BusesLayout& layouts) const
{
    // PhaustoChannelAdapter maps any program onto mono or stereo buses.
    const auto monoOrStereo = [] (const juce::AudioChannelSet& set)
    {
        return set == juce::AudioChannelSet::mono() || set == juce::AudioChannelSet::stereo();
    };
    const auto input = layouts.getMainInputChannelSet();
    return monoOrStereo (layouts.getMainOutputChannelSet())
        && (input.isDisabled() || monoOrStereo (input));
}

void ' , proc , '::pushParameters()
{
' , aPluginType pushParametersBodyCpp , '
}

' , (aPluginType midiHandlerCpp copyReplaceAll: '<PROC>' with: proc) , '

void ' , proc , '::processBlock (juce::AudioBuffer<float>& buffer, juce::MidiBuffer& midiMessages)
{
    juce::ScopedNoDenormals noDenormals;
' , aPluginType processBlockMidiCallCpp , '
    pushParameters();
    channels.process (*fDSP, buffer);
}

juce::AudioProcessorEditor* ' , proc , '::createEditor()
{
    return new ' , proc , 'Editor (*this);
}

void ' , proc , '::getStateInformation (juce::MemoryBlock& destData)
{
    if (auto xml = apvts.copyState().createXml()) copyXmlToBinary (*xml, destData);
}

void ' , proc , '::setStateInformation (const void* data, int size)
{
    if (auto xml = getXmlFromBinary (data, size))
        apvts.replaceState (juce::ValueTree::fromXml (*xml));
}

juce::AudioProcessor* JUCE_CALLTYPE createPluginFilter() { return new ' , proc , '(); }
'
]

{ #category : 'converting' }
DSP >> asPluginProcessorHeaderAPVTSFor: aPluginType [
	"Declares the Faust types instead of including their header: PluginEditor.cpp
	 includes this file too, and the poly architecture defines symbols. So fDSP
	 is a pointer, for every type."

	| proc |
	proc := aPluginType typeName , 'AudioProcessor'.
	^ '#pragma once
#include <JuceHeader.h>
#include "PhaustoParams.h"
#include "' , PhChannelAdapter new fileName , '"

// Faust types, defined in the Faust header that only PluginProcessor.cpp includes.
class dsp;
class MapUI;

class ' , proc , ' : public juce::AudioProcessor
{
public:
    ' , proc , ' ();
    ~' , proc , '() override;

    void prepareToPlay (double, int) override;
    void releaseResources() override {}
    bool isBusesLayoutSupported (const BusesLayout&) const override;
    void processBlock (juce::AudioBuffer<float>&, juce::MidiBuffer&) override;

    juce::AudioProcessorEditor* createEditor() override;
    bool hasEditor() const override { return true; }
    const juce::String getName() const override { return JucePlugin_Name; }
    bool acceptsMidi() const override { return ' , aPluginType acceptsMidi printString , '; }
    bool producesMidi() const override { return false; }
    double getTailLengthSeconds() const override { return 0.0; }
    int getNumPrograms() override { return 1; }
    int getCurrentProgram() override { return 0; }
    void setCurrentProgram (int) override {}
    const juce::String getProgramName (int) override { return {}; }
    void changeProgramName (int, const juce::String&) override {}
    void getStateInformation (juce::MemoryBlock&) override;
    void setStateInformation (const void*, int) override;

    static juce::AudioProcessorValueTreeState::ParameterLayout createParameterLayout();
    juce::AudioProcessorValueTreeState apvts;

private:
    std::unique_ptr<::dsp> fDSP;
    PhaustoChannelAdapter channels;
    std::unique_ptr<MapUI> fUI;
    std::atomic<float>* raw[PhaustoParams::count] = {};
    void pushParameters();
' , aPluginType dspMembersCpp , '
' , aPluginType midiMembersCpp , '
    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (' , proc , ')
};
'
]

{ #category : 'ui-building' }
DSP >> buttonFor: aString [
" creates a new slider for the parameter named aString"
| index |

index := self getParamIndex: aString.
"the parameter must exist!!"
(index = -1) ifTrue: [ ^ Error new signal: 'Parameter named ' , aString , ' does not exist!!' ] ifFalse: [^ PhButton  new  label: aString; dsp: self ]


]

{ #category : 'exporting - apvts' }
DSP >> cmakeJuceAddPluginFor: aPhPluginIdentity type: aPluginType [
    ^ String streamContents: [ :s |
        s
            nextPutAll: 'juce_add_plugin('; nextPutAll: aPhPluginIdentity productName; cr;
            nextPutAll: '    COMPANY_NAME "'; nextPutAll: aPhPluginIdentity companyName; nextPut: $"; cr;
            nextPutAll: '    BUNDLE_ID '; nextPutAll: aPhPluginIdentity bundleIdentifier; cr;
            nextPutAll: '    PLUGIN_MANUFACTURER_CODE '; nextPutAll: aPhPluginIdentity manufacturerCode; cr;
            nextPutAll: '    PLUGIN_CODE '; nextPutAll: aPhPluginIdentity pluginCode; cr;
            nextPutAll: '    FORMATS AU VST3 Standalone'; cr;
            nextPutAll: '    IS_SYNTH '; nextPutAll: aPluginType isSynth printString asUppercase; cr;
            nextPutAll: '    NEEDS_MIDI_INPUT '; nextPutAll: aPluginType acceptsMidi printString asUppercase; cr;
            nextPutAll: '    NEEDS_MIDI_OUTPUT FALSE'; cr;
            nextPutAll: '    IS_MIDI_EFFECT FALSE'; cr;
            nextPutAll: '    EDITOR_WANTS_KEYBOARD_FOCUS FALSE'; cr;
            nextPutAll: '    COPY_PLUGIN_AFTER_BUILD TRUE'; cr;
            nextPutAll: '    VST3_CATEGORIES "'; nextPutAll: aPluginType vst3Category; nextPut: $"; cr;
            nextPutAll: '    AU_MAIN_TYPE "'; nextPutAll: aPluginType auMainType; nextPut: $"; cr;
            nextPutAll: '    PRODUCT_NAME "'; nextPutAll: aPhPluginIdentity productName; nextPutAll: '")'; cr ]
]

{ #category : 'exporting - apvts' }
DSP >> cppFloat: aNumber [
	"Faust JSON number to a C++ float literal (1 -> 1.0f, 0.3 -> 0.3f)."
	^ aNumber isInteger
		ifTrue: [ aNumber printString , '.0f' ]
		ifFalse: [ aNumber printString , 'f' ]
]

{ #category : 'export - bela' }
DSP >> createBelaCppFileNamed: aName [
	"Writes <belaExportFolder>/<aName>/render.cpp, a Bela project to copy to the board
	 (or open in the Bela IDE). Answers the render.cpp file.
	 Fails loudly: libfaust can answer true without writing anything."

	| render message |
	generatedCode ifNil: [ self error: 'This DSP has no Faust code to export' ].
	render := self class belaExportFolder / aName / 'render.cpp'.
	render parent ensureCreateDirectory.
	render ensureDelete.
	message := [ LibFaust uniqueInstance
		createBelaCppFileFromString: generatedCode
		architecturePath: (PhPluginType architectureFolder / 'bela.cpp') fullName
		outputPath: render fullName ] ifCurtailed: [ render ensureDelete ].
	render exists ifFalse: [ self error: 'libfaust did not write ' , render fullName , ': ' , message ].
	^ render
]

{ #category : 'exporting' }
DSP >> createBuildScriptNamed: aString [

	| script |
	script := PhBuildScript for: (self pluginIdentityNamed: aString).
	self
		writeAsPosixText: script contents
		to: (self projectFolderFor: aString) / script fileName
]

{ #category : 'exporting - apvts' }
DSP >> createCMakeFileNamed: aString for: aPluginType [
    self
        writeAsPosixText: (self
            asCMakeListsFor: (self pluginIdentityNamed: aString)
            type: aPluginType)
        to: (self projectFolderFor: aString) / 'CMakeLists.txt'
]

{ #category : 'exporting' }
DSP >> createChannelAdapterNamed: aString [

	| adapter |
	adapter := PhChannelAdapter new.
	self
		writeAsPosixText: adapter contents
		to: (self sourceFolderFor: aString) / adapter fileName
]

{ #category : 'exporting' }
DSP >> createCmajorFXPatchNamed: aName [
	"Writes <Documents>/cmajorPatches/<aName>/ with the .cmajorpatch manifest and
	 <aName>.cmajor, the Faust processor alone: audio in, audio out,
	 no MIDI or voice wrapper. Answers the .cmajor file; fails loudly when libfaust
	 did not write it."

	| fileToWrite errorBuffer generated |
	fileToWrite := FileLocator documents / 'cmajorPatches' / aName
	               / (aName , '.cmajor').
	fileToWrite parent ensureCreateDirectory.
	fileToWrite ensureDelete.

	CmajorPatch asCmajorPatchFileNamed: aName hasMIDI: false.
	errorBuffer := ByteArray new: 4096.
	generated := LibFaust uniqueInstance
		             createCMajorFileFromString: self generatedCode
		             buffer: errorBuffer
		             withName: aName.
	(generated and: [ fileToWrite exists ]) ifFalse: [
		self error: 'Cmajor export of ' , aName , ' failed: '
			, (errorBuffer copyUpTo: 0) asString ].
	self class removeCmajorGroupsIn: fileToWrite.
	^ fileToWrite
]

{ #category : 'exporting' }
DSP >> createCmajorMIDIPatchNamed: aName [
	"the .cmajorpatch file is always generated "

	| cmajorPatchesDir patchDir stringToTrim streamToTrim newString trimIndex fileToWrite |
	cmajorPatchesDir := (FileLocator documents / 'cmajorPatches')
		                    ensureCreateDirectory.
	patchDir := (cmajorPatchesDir / aName) ensureCreateDirectory.
	fileToWrite := patchDir / (aName , '.cmajor').

	"delete the file if the file already exists and create another one. maybe should we ask for overwrite?"
	fileToWrite exists ifTrue: [ fileToWrite delete ].

	CmajorPatch  asCmajorPatchFileNamed: aName hasMIDI: true.
	self asCmajorPolyWrapperFor: aName.
	"return true if the .cmajor file has been  generated"
	LibFaust uniqueInstance
		createCMajorMIDIFileFromString: self generatedCode
		withName: aName.
	streamToTrim := fileToWrite readStream.
	stringToTrim := streamToTrim contents.
	trimIndex := (stringToTrim findString: 'future') - 1.
	newString := self class withoutCmajorGroups:
		             (stringToTrim truncateTo: trimIndex).
	fileToWrite delete.
	fileToWrite writeStream
		nextPutAll: newString , 'future';
		cr;
		nextPutAll: '*/';
		close
]

{ #category : 'exporting' }
DSP >> createCmajorPatchNamed: aName [
	"the .cmajorpatch file is always generated "

	CmajorPatch asCmajorPatchFileNamed: aName hasMIDI: false.
	"return true if the .cmajor file has been  generated"
	^ LibFaust uniqueInstance
		  createCMajorFileFromString: self generatedCode
		  withName: aName
]

{ #category : 'exporting - apvts' }
DSP >> createCppAPVTSFilesNamed: aString for: aPluginType [

	self
		writeAsPosixText: (self asPluginProcessorCppAPVTSFor: aPluginType)
		to: (self sourceFolderFor: aString) / 'PluginProcessor.cpp'
]

{ #category : 'export - juce' }
DSP >> createFaustHeaderFileNamed: aName for: aPluginType [
	"Writes Source/Faust<Type>.h, the file PluginProcessor.cpp includes. The export
	 decides both paths; LibFaust, the FFI boundary, only passes them to libfaust.
	 Fails loudly: libfaust can answer true without writing anything."

	| header message |
	header := (self sourceFolderFor: aName) / ('Faust' , aPluginType typeName , '.h').
	header ensureDelete.
	message := LibFaust uniqueInstance
		createFaustHeaderFileFromString: self generatedCode
		architecturePath: aPluginType faustArchitecturePath
		outputPath: header fullName.
	header exists ifFalse: [ self error: 'libfaust did not write ' , header fullName , ': ' , message ].
	^ header
]

{ #category : 'exporting' }
DSP >> createFaustPolySynthFileNamed: aName [

	^ LibFaust uniqueInstance
		  createFaustPolySynthHeaderFileFromString: self generatedCode
		  withName: aName
		
	"return true if the .cpp file has been  generated"
]

{ #category : 'exporting' }
DSP >> createFaustSynthFileNamed: aName [

	^ LibFaust uniqueInstance
		  createFaustSynthHeaderFileFromString: self generatedCode
		  withName: aName
		
	"return true if the .cpp file has been  generated"
]

{ #category : 'exporting' }
DSP >> createFaustSynthHeaderFileNamed: aName [

	^ LibFaust uniqueInstance
		  createFaustSynthHeaderFileFromString: self generatedCode
		  withName: aName
	"return true if the .cpp file has been  generated"
]

{ #category : 'exporting' }
DSP >> createFileNamed: aString [

	| folder destination stream |
	folder := (FileLocator documents / 'PhaustoDSPs')
		          ensureCreateDirectory.
	destination := folder / (aString , '.dsp').
	stream := destination writeStream.
	stream nextPutAll: self generatedCode .
	stream close.
]

{ #category : 'exporting - apvts' }
DSP >> createHeaderAPVTSFilesNamed: aString for: aPluginType [

	self
		writeAsPosixText: (self asPluginProcessorHeaderAPVTSFor: aPluginType)
		to: (self sourceFolderFor: aString) / 'PluginProcessor.h'
]

{ #category : 'exporting' }
DSP >> createHeaderEditorAPVTSFilesNamed: aString for: aPluginType [
    self
        writeAsPosixText: (self asPluginEditorHeaderAPVTSFor: aPluginType)
        to: (self sourceFolderFor: aString) / 'PluginEditor.h'
]

{ #category : 'exporting - apvts' }
DSP >> createJucerFileNamed: aString for: aPluginType [

	self
		writeAsPosixText: (self
				 asJucerFor: (self pluginIdentityNamed: aString)
				 type: aPluginType)
		to: (self projectFolderFor: aString) / (aString , '.jucer')
]

{ #category : 'exporting - apvts' }
DSP >> createPhaustoParamsHeaderNamed: aString [

	self
		writeAsPosixText: self asPhaustoParamsHeader
		to: (self sourceFolderFor: aString) / 'PhaustoParams.h'
]

{ #category : 'exporting' }
DSP >> createPhaustoParamsHeaderNamed: aString for: aPluginType [ 
	| folder |
	folder := self sourceFolderFor: aString.
	self
		writeAsPosixText: (self asPhaustoParamsHeaderFrom: self getJSON for: aPluginType)
		to: folder / 'PhaustoParams.h'
]

{ #category : 'initialize - destroy' }
DSP >> destroy [
	"Destroy the native DSP. Idempotent and safe when several processes destroy the same DSP at
	 once (for instance two handlers reacting to the same event): the DSP is marked as destroyed
	 and unregistered before the native object is freed, inside a critical section, so a second
	 caller finds nothing to do instead of freeing the object twice and corrupting the heap.
	 The caller that really destroyed it announces PhDspDestroyed (outside the critical section,
	 so subscribers may touch the DSP class safely), which closes its UI windows"

	| destroyed |
	destroyed := false.
	self class destroyMutex critical: [
			(self isNull or: [ self isInitialized not ]) ifTrue: [ ^ self ].
			self isInitialized: false.
			self class unregister: self.
			PhaustoDynamicEngine uniqueInstance destroyDSP: self.
			destroyed := true ].
	destroyed ifTrue: [ self announceDestroyed ]
]

{ #category : 'export - c' }
DSP >> export2CWithName: aName [
	"Writes <cExportFolder>/<aName>/<aName>.c, a self-contained C99 file with the functions
	 new<aName>, init<aName>, compute<aName>, buildUserInterface<aName>, delete<aName>...
	 It has no audio driver, MIDI or voices: the host program brings those. Answers the .c file.
	 aName becomes part of C names, and libfaust does not check it, so I do.
	 Fails loudly: libfaust can answer true without writing anything."

	| file message |
	generatedCode ifNil: [ self error: 'This DSP has no Faust code to export' ].
	(self class isValidCIdentifier: aName) ifFalse: [
		self error: aName printString , ' is not a valid C name: use letters, digits and _' ].
	file := self class cExportFolder / aName / (aName , '.c').
	file parent ensureCreateDirectory.
	file ensureDelete.
	message := [
		           LibFaust uniqueInstance
			           createCFileFromString: generatedCode
			           className: aName
			           architecturePath: (PhPluginType architectureFolder / 'faustMinimalInlined.c') fullName
			           outputPath: file fullName ] ifCurtailed: [ file ensureDelete ].
	file exists ifFalse: [ self error: 'libfaust did not write ' , file fullName , ': ' , message ].
	^ file
]

{ #category : 'exporting' }
DSP >> export2JuceWithName: aString type: aPluginType [

	^ self
		  export2JuceWithName: aString
		  type: aPluginType
		  editor: PhGenericEditorExport new
]

{ #category : 'exporting' }
DSP >> export2JuceWithName: aString type: aPluginType editor: anEditorExport [
	"aPluginType is a PhPluginType, anEditorExport a PhEditorExport.
	 aString becomes the CMake target name: plain identifier, no spaces.
	 Both checks run before any file is written."

	self usesSoundfiles ifTrue: [
		self error: 'Exported plugins cannot load soundfiles yet.' ].
	aPluginType checkChannelsOf: self.
	self
		createPhaustoParamsHeaderNamed: aString for: aPluginType;
		createHeaderAPVTSFilesNamed: aString for: aPluginType;
		createCppAPVTSFilesNamed: aString for: aPluginType;
		createChannelAdapterNamed: aString;
		createJucerFileNamed: aString for: aPluginType;
		createCMakeFileNamed: aString for: aPluginType;
		createBuildScriptNamed: aString;
		createFaustHeaderFileNamed: aString for: aPluginType.
	anEditorExport
		exportInto: (self sourceFolderFor: aString)
		pluginType: aPluginType
]

{ #category : 'accessing' }
DSP >> generatedCode [

	^ generatedCode
]

{ #category : 'accessing' }
DSP >> generatedCode: aString [

	generatedCode := aString
]

{ #category : 'API - accessing' }
DSP >> getJSON [
" Retrieve JSON description of the UI"
self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall: #(const char* getJSONDsp (DSP* self))]
]

{ #category : 'API - accessing' }
DSP >> getNumInput [
" Get the number of input ports."
^ PhaustoDynamicEngine uniqueInstance ffiCall: #( int getNumInputsDsp(DSP* self))
]

{ #category : 'API - accessing' }
DSP >> getNumOutput [
" Get the number of output ports."
^ PhaustoDynamicEngine uniqueInstance ffiCall: #( int #getNumOutput(DSP* self))
]

{ #category : 'accessing' }
DSP >> getParamAddress: anIntegerAddress [ 

self isNull ifTrue: [  self class invalidException  ] ifFalse: [  
^ PhaustoDynamicEngine  uniqueInstance ffiCall: #( char* getParamAddressDsp(DSP* self, int anIntegerAddress ))]
]

{ #category : 'API - accessing' }
DSP >> getParamCount [
"  Get the count of parameters in the DSP object"
self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall: #(int getParamsCountDsp (DSP* self))]
]

{ #category : 'accessing' }
DSP >> getParamIndex: aString [

	self isNull
		ifTrue: [ self class invalidException ]
		ifFalse: [ "self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ FaustDynamicEngine uniqueInstance  ffiCall:  #(int getParamIndexDsp(DSP* self, const char* aString))]"" get the index of the parameter with aString name"
			self isMIDI
				ifTrue: [
					^ self getParamIndexWithName: '/Polyphonic/Voices/' , self name , '/' , aString ]
				ifFalse: [
				^ self getParamIndexWithName: '/' , self name , '/' , aString ] ]
]

{ #category : 'accessing' }
DSP >> getParamIndexWithName: aString [.
" get the index of the parameter with aString name"

self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall:  #(int getParamIndexDsp(DSP* self, const char* aString))]
]

{ #category : 'API - accessing' }
DSP >> getParamMax: anIndex [.
" get the maximum of the parameter at anIndex"

self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall:  #(float getParamMaxDsp(DSP* self, int anIndex))]
]

{ #category : 'API - accessing' }
DSP >> getParamMin: anIndex [.
" get the minimum of the parameter at anIndex"

self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall:  #(float getParamMinDsp(DSP* self, int anIndex))]
]

{ #category : 'API - accessing' }
DSP >> getParamValue: aParamAsString [

	| indexInteger |
	indexInteger := self getParamIndex: aParamAsString.self isNull
		ifTrue: [ ^ self class invalidException ]
		ifFalse: [ "ask the value for the parameter with the indexInteger"
			^ self getParamValueIndex: indexInteger ]
]

{ #category : 'API - accessing' }
DSP >> getParamValueIndex: anInteger [

	^  PhaustoDynamicEngine uniqueInstance ffiCall:
				  #( float getParamValueDsp #( DSP * self , int anInteger ) )
]

{ #category : 'ui-building' }
DSP >> getUIButtons [

| uiElements buttons|

uiElements := self getUIItemsLabeledDictionary .
buttons := uiElements select: [ :i | (i at: #type) = 'button' ].
^ buttons
]

{ #category : 'ui-building' }
DSP >> getUIItems [

| dic collectDictionariesWithAddress result |
dic :=  self getUIfromJSON at: #items.
"Recursive function to collect dictionaries containing the key #address"
collectDictionariesWithAddress := [ :anObject :aCollection |
    (anObject isKindOf: Dictionary) ifTrue: [
        "If the dictionary contains the key #address, add it to the collection"
        (anObject includesKey: #address) ifTrue: [
            aCollection add: anObject.
        ].
        "Recursively check all values in the dictionary"
        anObject values do: [ :value |
            collectDictionariesWithAddress value: value value: aCollection.
        ].
    ].

    (anObject isKindOf: Array) ifTrue: [
        "Recursively check all elements in the array"
        anObject do: [ :element |
            collectDictionariesWithAddress value: element value: aCollection.
        ].
    ].
].

"Call the recursive function on your dictionary (mydic)"
result := OrderedCollection new.
collectDictionariesWithAddress value: dic value: result.
	self isMIDI
		ifFalse: [ ^ result ]
		ifTrue: [^ ((self getUIfromJSON at: #items) at: 2) at: #items   ]
]

{ #category : 'ui-building' }
DSP >> getUIItemsLabeledDictionary [
	"returns a Dictionary with the UI items whose keys are the items labels"

	| itemsDictionary |
	itemsDictionary := Dictionary new.
	self getUIItems do: [ :i |
		itemsDictionary at: (i at: 'label') put: i ].
	"we remove the soundfiles UI type from the dictionary as it is actually not a UI eleement"
	itemsDictionary keysAndValuesRemove: [ :k :v |
		v includes: #soundfile ].
	^ itemsDictionary 

	"
	self isMIDI
		ifTrue: [
		^ (((itemsDictionary at: #Voices) at: #items) at: 2) at: #items ]
		ifFalse: [ ^ itemsDictionary ]
		
	"
]

{ #category : 'ui-building' }
DSP >> getUIKnobs [

| uiElements knobs|

uiElements := self getUIItemsLabeledDictionary .
knobs := uiElements select: [ :i | (i at: #type) = 'hslider' ].
^ knobs
]

{ #category : 'ui-building' }
DSP >> getUIfromJSON [

	^ ((STONJSON fromString:
		    self getJSON ) at: #ui) at: 1
]

{ #category : 'API - accessing' }
DSP >> getValueAtAddress: anAddressString [
	"the value of the parameter whose full Faust address is anAddressString; nil on a destroyed DSP or an unknown address (index -1 would crash libfaust)"

	| index |
	(self isNull or: [ self isInitialized not ]) ifTrue: [ ^ nil ].
	index := self getParamIndexWithName: anAddressString.
	index < 0 ifTrue: [ ^ nil ].
	^ self getParamValueIndex: index
]

{ #category : 'testing' }
DSP >> includesParameter: aString [

	^ self allParameters includes: aString 
]

{ #category : 'initialize' }
DSP >> init [

	self isNull ifTrue: [ ^ self class invalidException ].
	RendererType initialize.
	(PhaustoDynamicEngine uniqueInstance
		 initializeDSP: self
		 withRenderer: self class rendererType
		 bufferSize: PhaustoDynamicEngine bufferSize
		 sampleRate: PhaustoDynamicEngine sampleRate )
		ifTrue: [
				self isInitialized: true.
				self class register: self ]
		ifFalse: [
				self isInitialized: false.
				^ self class invalidException ]
]

{ #category : 'inspector' }
DSP >> inspectionParameters: aBuilder [
	"Drive my parameters live from the inspector."

	<inspectorPresentationOrder: -10 title: 'Parameters'>
	^ self parameterStore inspectionParameters: aBuilder
]

{ #category : 'inspector' }
DSP >> inspectionParametersContext: aContext [

	aContext active: self isNull not
]

{ #category : 'accessing' }
DSP >> isInitialized [

	^ isInitialized ifNil: [ isInitialized := false ]
]

{ #category : 'accessing' }
DSP >> isInitialized: anObject [

	isInitialized := anObject
]

{ #category : 'accessing' }
DSP >> isMIDI [

^ isMIDI ifNil: [  ^ false ]
]

{ #category : 'accessing' }
DSP >> isMIDI: aBoolean [

	isMIDI := aBoolean
]

{ #category : 'accessing' }
DSP >> jsonDescription [
	"Faust's description of the compiled program: name, channel counts, ui."

	^ STONJSON fromString: self getJSON
]

{ #category : 'ui-building' }
DSP >> keyBoardFor: aSynthName [

| gate note |

gate := (self getParamIndexWithName: aSynthName , 'Gate') ~= -1.
note := (self getParamIndexWithName: aSynthName , 'Note') ~= -1.

(gate & note) ifTrue: [ ^ KeyboardToPhausto new synthName: aSynthName; dsp: self ] ifFalse: [ Error new signal: 'Parameters do not exist' ]

]

{ #category : 'accessing' }
DSP >> name [

	^ name
]

{ #category : 'accessing' }
DSP >> name: aString [

	name := aString
]

{ #category : 'accessing' }
DSP >> numberOfInputs [

	^ self jsonDescription at: #inputs
]

{ #category : 'accessing' }
DSP >> numberOfOutputs [

	^ self jsonDescription at: #outputs
]

{ #category : 'ui-building' }
DSP >> openButtonFor: aString [

	| button |
	button := self buttonFor: aString.
	button openInWindow
]

{ #category : 'ui-building' }
DSP >> openSliderFor: aString [ 
	| fader |
	
fader := self sliderFor: aString.
fader openInWindow.
]

{ #category : 'accessing' }
DSP >> parameterSet [
	"Every parameter of this DSP, parsed once from its Faust JSON."

	^ PhParameterSet fromJSON: self getJSON
]

{ #category : 'accessing' }
DSP >> parameterStore [

	^ DSPParameterStore from: self
]

{ #category : 'accessing' }
DSP >> parameters [

| paramsDictionary paramIndex |

paramsDictionary := Dictionary new.
paramIndex := 0.
self allParameters do: [ :p | paramsDictionary at: p put: paramIndex. paramIndex := paramIndex + 1 ].
^ paramsDictionary 
]

{ #category : 'playing' }
DSP >> play [
	"if only a DSP is meant to be used, this method do both initialization and start. in addition, it stop and destroy any dspPlaying to avoid crashes"

	| activeDsp |
	activeDsp := PhaustoDynamicEngine dspPlaying.
	activeDsp isInitialized 
		ifNil: [
			self init.
			self start.
			'play' traceCr ]
		ifNotNil: [
			activeDsp stop.
			activeDsp destroy.
			]
]

{ #category : 'start-stop' }
DSP >> playFor: aDuration [

[  self  start . aDuration  wait. self  stop ] fork
]

{ #category : 'API - changes' }
DSP >> playNote: aMidiNN prefix: aString dur: aDuration [
	"Send a gate dur: aDuration in seconds to the parameter named aString, Gate and a MidiNN converted to Hertz to  the parameter named aString , Note"
	
self setValue:  aMidiNN midiNNToFreq   parameter: aString , 'Freq'.
self trig: aString , 'Trigger' for: aDuration  
]

{ #category : 'accessing' }
DSP >> pluginIdentity [ 

^ pluginIdentity 
]

{ #category : 'accessing' }
DSP >> pluginIdentity: aPhPluginIdentity [

	pluginIdentity := aPhPluginIdentity 
]

{ #category : 'helpers' }
DSP >> pluginIdentityNamed: aString [
    "The identity set on this DSP, else one derived from the export name."
    ^ self pluginIdentity ifNil: [ PhPluginIdentity productName: aString ]
]

{ #category : 'printing' }
DSP >> printOn: aStream [

	self getHandle isNull ifTrue: [ aStream nextPutAll: 'an Invalid DSP' ] ifFalse: 
	[aStream nextPutAll: 'a Valid  DSP']
]

{ #category : 'helpers' }
DSP >> projectFolderFor: aString [

	^ (self class juceExportFolder / aString) ensureCreateDirectory
]

{ #category : 'ui-building' }
DSP >> requirePianoKeyboard [
	"if the dsp contains parameter named 'freq' and 'gate' i s considered a Phausto MIDI dsp and hence is UI requires a Piano Keyboard"

	| params |
	params := self getUIItemsLabeledDictionary.
	
		^ (params includesKey: 'freq') & (params includesKey: 'gate') 
]

{ #category : 'API - changes' }
DSP >> setValue: aFloat address: anAddressString [
	"set the parameter whose full Faust address is anAddressString, as in the JSON ui items (e.g. '/osc/env/g'): grouped parameters and same labels in different groups have different addresses. Does nothing on a destroyed DSP or an unknown address (index -1 would crash libfaust)"

	| index |
	(self isNull or: [ self isInitialized not ]) ifTrue: [ ^ self ].
	index := self getParamIndexWithName: anAddressString.
	index < 0 ifTrue: [ ^ self ].
	self setValue: aFloat parameterIndex: index
]

{ #category : 'API - changes' }
DSP >> setValue: aFloat parameter: aParamAsString [
	"  set the value of the parameter named aParamAsString"


	self isNull
		ifTrue: [ ^ self class invalidException ]
		ifFalse: [
			
					self setValue: aFloat parameterIndex: (self parameters at: aParamAsString ).
					]
			
]

{ #category : 'API - changes' }
DSP >> setValue: aFloat parameterIndex: anInteger [
"  set the value of the parameter with index anInteger"

self isNull ifTrue: [^ self class invalidException ] ifFalse: [  

PhaustoDynamicEngine uniqueInstance  ffiCall:  #(void setParamValueDsp(DSP* self, int anInteger, float aFloat))]
]

{ #category : 'ui-building' }
DSP >> sliderFor: aString [
" creates a new slider for the parameter named aString"
| index |

index := self getParamIndex: aString.
"the parameter must exist!!"
(index = -1) ifTrue: [ ^ Error new signal: 'Parameter named ' , aString , ' does not exist!!' ] ifFalse: [^ PhGUISlider   newWithIndex: index forDSP: self  ]


]

{ #category : 'accessing' }
DSP >> soundfiles [

| allItems |
allItems := (((STONJSON fromString: self getJSON) at: #ui) at: 1) at: #items.
^  allItems select: [ :i | i values includes: 'soundfile' ].
]

{ #category : 'accessing' }
DSP >> source [
	^ source.
]

{ #category : 'accessing' }
DSP >> source: aUnitGenerator [
]

{ #category : 'helpers' }
DSP >> sourceFolderFor: aString [
    ^ ((self projectFolderFor: aString) / 'Source') ensureCreateDirectory
]

{ #category : 'start-stop' }
DSP >> start [
	" Start processing audio. It also adds the current dsp to the dspPlaying ordered collection of the FaustDynamicEngine class"

	self isInitialized ifFalse: [ ^ self class uninitializedException  ]
		ifTrue: [
			parameters := self allParameters .
			PhaustoDynamicEngine dspPlaying: self.
			^ PhaustoDynamicEngine uniqueInstance ffiCall:
				  #( bool startDsp #( DSP * self ) ) ]
]

{ #category : 'start-stop' }
DSP >> startSubBeat [

<flag>
"black magic to stop and start the PhSubBeat inside the dsp"
[self  setValue: 0  parameter: 'PhSubBeatStart~checkbox'.
0.01 seconds wait.
self  setValue: 1  parameter: 'PhSubBeatStart~checkbox'.
] fork
]

{ #category : 'start-stop' }
DSP >> stop [
" Stop processing audio."
self isNull ifTrue: [^ self class invalidException] ifFalse: [  
^ PhaustoDynamicEngine uniqueInstance  ffiCall: #(void stopDsp (DSP* self))]
]

{ #category : 'API - changes' }
DSP >> sweepToMfValue: aTargetValue parameter: aParamAsString in: aTimeInseconds [
	"  sweep the value of the selected parameter in a TimeInSeconds - the value is update every 10 milliseconds"

	| startValue currentValue range timeInDeciSec step numberOfSteps stepDelay incrementingProcess decrementingProcess |
	startValue := self getParamValue: aParamAsString.
	range := (startValue max: aTargetValue)
	         - (startValue min: aTargetValue).
	timeInDeciSec := aTimeInseconds * 10.
	step := range / timeInDeciSec.
	stepDelay := Delay forSeconds: 0.1.
	numberOfSteps := timeInDeciSec.
	currentValue := startValue.
	decrementingProcess := [
	                       numberOfSteps timesRepeat: [
		                       currentValue := currentValue - step.
		                       self
			                       setValueMooflod: currentValue
			                       parameter: aParamAsString.
		                       stepDelay wait ] ].
	incrementingProcess := incrementingProcess := [
	                                              numberOfSteps
		                                              timesRepeat: [
			                                              currentValue := currentValue
			                                                              +
			                                                              step.
			                                              self
				                                              setValueMooflod:
				                                              currentValue
				                                              parameter:
				                                              aParamAsString.
			                                              stepDelay wait ] ].
	startValue < aTargetValue
		ifTrue: [ incrementingProcess fork ]
		ifFalse: [ decrementingProcess fork ]
]

{ #category : 'API - changes' }
DSP >> sweepToValue: aTargetValue parameter: aParamAsString in: aTimeInseconds [
	"  sweep the value of the selected parameter in a TimeInSeconds - the value is update every 10 milliseconds"

	| startValue currentValue range timeInDeciSec step numberOfSteps stepDelay incrementingProcess decrementingProcess |
	startValue := self getParamValue: aParamAsString.
	range := (startValue max: aTargetValue)
	         - (startValue min: aTargetValue).
	timeInDeciSec := aTimeInseconds * 10.
	step := range / timeInDeciSec.
	stepDelay := Delay forSeconds: 0.1.
	numberOfSteps := timeInDeciSec.
	currentValue := startValue.
	decrementingProcess := [
	                       numberOfSteps timesRepeat: [
		                       currentValue := currentValue - step.
		                       self
			                       setValue: currentValue
			                       parameter: aParamAsString.
		                       stepDelay wait ] ].
	incrementingProcess := incrementingProcess := [
	                                              numberOfSteps
		                                              timesRepeat: [
			                                              currentValue := currentValue
			                                                              +
			                                                              step.
			                                              self
				                                              setValue:
				                                              currentValue
				                                              parameter:
				                                              aParamAsString.
			                                              stepDelay wait ] ].
	startValue < aTargetValue
		ifTrue: [ incrementingProcess fork ]
		ifFalse: [ decrementingProcess fork ]
]

{ #category : 'start-stop' }
DSP >> syncTrigReset [
" reset SyncTrigger, if any"

self trig: 'SyncTrigReset' for:  0.5
]

{ #category : 'API - accessing' }
DSP >> traceAllParams [
	"show in transcript alla vailable parameters for this DSP"

	self isInitialized
		ifTrue: [
			Transcript open;clear.
			self allParameters do: [ :i | i traceCr ].  ]
		ifFalse: [ Error new signal: 'This DSP is not initialized' ]
]

{ #category : 'API - changes' }
DSP >> trig: aString [
	"send a 10 ms trigger to a Faust parameter, designed to trig envelopes and percussions-like sounds"

	" parameter must exist"

	(self getParamIndex: aString) = -1
		ifTrue: [ ^ self class paramException . Performance uniqueInstance stop.]
		ifFalse: [
				self setValue: 1 parameter: aString.
				[
					10 milliSeconds wait.
					self setValue: 0 parameter: aString ] forkAt: 70 ]
]

{ #category : 'API - changes' }
DSP >> trig: aString for: aDurationInSeconds [
	"send a trigger of  aDurationInSeconds  to a Faust parameter, designed to trig envelopes and percussions-like sounds"

	" parameter must exist"

	(self getParamIndex: aString) = -1
		ifTrue: [ ^ self class paramException . Performance uniqueInstance  stop.]
		ifFalse: [
				[
					self setValue: 1 parameter: aString.
					aDurationInSeconds wait.
					self setValue: 0 parameter: aString ] forkAt: 70 ]
]

{ #category : 'testing' }
DSP >> usesSoundfiles [
	"Exported plugins build their UI with MapUI, whose addSoundfile does nothing,
	 so a soundfile is never loaded and compute reads through an unset pointer."

	^ self getJSON includesSubstring: '"type": "soundfile"'
]

{ #category : 'writing' }
DSP >> writeAsPosixText: aString to: aFileReference [

	aFileReference writePosixText: aString
]
