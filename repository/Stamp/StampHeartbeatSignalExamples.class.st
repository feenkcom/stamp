"
Examples for readable heartbeat summaries and missing activity data.
"
Class {
	#name : #StampHeartbeatSignalExamples,
	#superclass : #Object,
	#category : #'Stamp-Examples'
}

{ #category : #examples }
StampHeartbeatSignalExamples >> heartbeatWithActivity [
	<gtExample>
	| signal rows |
	signal := StampHeartbeatSignal new
		timestamp: (DateAndTime fromString: '2026-11-04T09:04:36.998962+01:00');
		millisecondClockTimestamp: 2453422;
		lastReadActivity: 2436705;
		lastWriteActivity: 2452422;
		exception: (Error new messageText: 'Connection lost');
		yourself.
	self assert: (signal durationSinceActivity: signal lastReadActivity) equals: 16717 milliSeconds.
	self assert: (signal timestampForActivity: signal lastReadActivity)
		equals: signal timestamp - 16717 milliSeconds.
	rows := signal summaryAttributes.
	self assert: (rows at: 3) last equals: signal timestamp - 16717 milliSeconds.
	self assert: (rows at: 6) second equals: (1000 milliSeconds) humanReadablePrintString.
	self assert: rows last last equals: signal exception.
	^ signal
]

{ #category : #examples }
StampHeartbeatSignalExamples >> heartbeatWithoutActivity [
	<gtExample>
	| signal rows |
	signal := StampHeartbeatSignal new.
	rows := signal summaryAttributes.
	self assert: (rows at: 3) second equals: 'Not available'.
	self assert: (rows at: 5) second equals: 'Not available'.
	self assert: rows last second equals: 'None'.
	signal lastReadActivity: 100; millisecondClockTimestamp: nil.
	self assert: (signal durationSinceActivity: 100) isNil.
	self assert: (signal timestampForActivity: 100) isNil.
	^ signal
]
