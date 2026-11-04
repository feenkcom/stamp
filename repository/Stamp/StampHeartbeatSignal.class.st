"
The StampHeartbeatSignal is used to log information when a connection is lost, presumably due to heartbeats not being sent when they should.
"
Class {
	#name : #StampHeartbeatSignal,
	#superclass : #StampSignals,
	#instVars : [
		'lastWriteActivity',
		'lastReadActivity',
		'millisecondClockTimestamp',
		'exception'
	],
	#category : #'Stamp-Logging'
}

{ #category : #accessing }
StampHeartbeatSignal >> durationSinceActivity: anActivity [
	"Clock readings are relative milliseconds, not Unix timestamps."
	^ (anActivity isNil or: [ millisecondClockTimestamp isNil ])
		ifTrue: [ nil ]
		ifFalse: [ (millisecondClockTimestamp - anActivity) milliSeconds ]
]

{ #category : #accessing }
StampHeartbeatSignal >> exception [
	^ exception
]

{ #category : #accessing }
StampHeartbeatSignal >> exception: anObject [
	exception := anObject
]

{ #category : #'gt - extensions' }
StampHeartbeatSignal >> gtSummaryFor: aView [
	<gtView>
	"Show heartbeat inactivity as readable durations and reconstructed wall-clock times.
	Selecting a row inspects its underlying value."
	^ aView columnedList
		title: 'Summary';
		priority: 10;
		items: [ self summaryAttributes ];
		column: 'Attribute' text: [ :item | item first ];
		column: 'Value' text: [ :item | item second ];
		send: [ :item | item last ];
		actionUpdateButton
]

{ #category : #initialization }
StampHeartbeatSignal >> initialize [

	super initialize.
	millisecondClockTimestamp := Time millisecondClockValue.
]

{ #category : #accessing }
StampHeartbeatSignal >> lastReadActivity [
	^ lastReadActivity
]

{ #category : #accessing }
StampHeartbeatSignal >> lastReadActivity: anObject [
	lastReadActivity := anObject
]

{ #category : #'gt - extensions' }
StampHeartbeatSignal >> lastReadTime [
	^ self timestampForActivity: lastReadActivity
]

{ #category : #accessing }
StampHeartbeatSignal >> lastWriteActivity [
	^ lastWriteActivity
]

{ #category : #accessing }
StampHeartbeatSignal >> lastWriteActivity: anObject [
	lastWriteActivity := anObject
]

{ #category : #'gt - extensions' }
StampHeartbeatSignal >> lastWriteTime [
	^ self timestampForActivity: lastWriteActivity
]

{ #category : #accessing }
StampHeartbeatSignal >> millisecondClockTimestamp [
	^ millisecondClockTimestamp
]

{ #category : #accessing }
StampHeartbeatSignal >> millisecondClockTimestamp: anObject [
	millisecondClockTimestamp := anObject
]

{ #category : #printing }
StampHeartbeatSignal >> printOneLineContentsOn: stream [
	"hook to be overriden by subclasses"
	| readDelta writeDelta |

	millisecondClockTimestamp ifNil: [ ^ self ].
	lastReadActivity ifNotNil:
		[ readDelta := (millisecondClockTimestamp - lastReadActivity) milliSeconds ].
	lastWriteActivity ifNotNil:
		[ writeDelta := (millisecondClockTimestamp - lastWriteActivity) milliSeconds ].
	stream
		<< 'Read delta: ';
		<< readDelta asString;
		<< ', Write delta: ';
		<< writeDelta asString;
		<< ', exception: ';
		<< exception printString.
]

{ #category : #'gt - extensions' }
StampHeartbeatSignal >> summaryAttributes [
	| readTime writeTime readDelta writeDelta display |
	display := [ :value | value ifNil: [ 'Not available' ] ifNotNil: [ value asString ] ].
	readTime := self lastReadTime.
	writeTime := self lastWriteTime.
	readDelta := self durationSinceActivity: lastReadActivity.
	writeDelta := self durationSinceActivity: lastWriteActivity.
	^ {{'Timestamp'.
			display value: self timestamp.
			self timestamp}.
		{'Process'.
			display value: self processId.
			self processId}.
		{'Last read time'.
			display value: readTime.
			readTime}.
		{'Last write time'.
			display value: writeTime.
			writeTime}.
		{'Time since last read'.
			readDelta
				ifNil: [ 'Not available' ]
				ifNotNil: [ readDelta humanReadablePrintString ].
			readDelta}.
		{'Time since last write'.
			writeDelta
				ifNil: [ 'Not available' ]
				ifNotNil: [ writeDelta humanReadablePrintString ].
			writeDelta}.
		{'Exception'.
			exception ifNil: [ 'None' ] ifNotNil: [ exception printString ].
			exception}}
]

{ #category : #accessing }
StampHeartbeatSignal >> timestampForActivity: anActivity [
	"Reconstruct the wall-clock activity time relative to this signal's timestamp."
	| delta |
	delta := self durationSinceActivity: anActivity.
	^ (delta isNil or: [ self timestamp isNil ])
		ifTrue: [ nil ]
		ifFalse: [ self timestamp - delta ]
]
