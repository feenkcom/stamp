Class {
	#name : #StampFrameExamples,
	#superclass : #Object,
	#category : #'Stamp-Examples'
}

{ #category : #examples }
StampFrameExamples >> persistentFrames [
	"The persistent header is text: set from a Boolean, or read from the wire"

	<gtExample>
	<return: #StampMessageFrame>
	| bytes frame |
	self
		assert: (StampSendFrame new
				persistent: true;
				yourself) persistent.
	self
		assert: (StampSubscribeFrame new
				persistent: true;
				yourself) persistent.
	self
		assert: (StampSendFrame new
				persistent: false;
				yourself) persistent not.
	self assert: StampSendFrame new persistent not.
	bytes := ByteArray
			streamContents: [ :out | 
				out
					nextPutAll: ('MESSAGE' , String lf , 'destination:/queue/a' , String lf , 'persistent:true'
							, String lf , 'message-id:1' , String lf , 'subscription:0' , String lf
							, 'content-type:text/plain' , String lf , 'content-length:5' , String lf
							, String lf , 'hello') asByteArray;
					nextPut: 0 ].
	frame := StampFrame readFrom: (StampMedium on: bytes readStream).
	self assert: frame class equals: StampMessageFrame.
	self assert: frame persistent.
	^ frame
]

{ #category : #examples }
StampFrameExamples >> subscribeAckModes [
	"The ack mode can be given as a String or as a Symbol (#clientIndividualAck).
	The first value of a header wins, so each mode is set on its own frame"

	<gtExample>
	<return: #StampSubscribeFrame>
	| frame refused |
	frame := StampSubscribeFrame new.
	frame ack: 'client'.
	self assert: (frame headerAt: #ack) equals: 'client'.
	self
		assert: (StampSubscribeFrame new
				clientIndividualAck;
				headerAt: #ack) asString
		equals: 'client-individual'.
	refused := [ StampSubscribeFrame new ack: 'none'.
		false ] on: AssertionFailure do: [ :anError | anError return: true ].
	self assert: refused.
	^ frame
]
