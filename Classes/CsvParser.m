//
//  CsvParser.m
//  WordCard
//
//  Created by minidam on 11/01/09.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CsvParser.h"


@implementation CsvParser

@synthesize delegate,curField,fields,encoding,line,record;

-init{
	[super init];
	line = 1;
	record = 0;
	encoding = NSShiftJISStringEncoding;
	return self;
}

-(void)dealloc{
	if(state != CsvParseStateEndOfFile){
		[self finish];
	}
	self.curField = nil;
	self.fields = nil;
	self.delegate = nil;
	[super dealloc];
}

-(void)appendData: (NSData*)data{
	int length = [data length];
	if(length == 0){
		return;
	}
	const char* bytes = [data bytes];
	
	for(int i = 0; i < length; ++i){
		char byte = bytes[i];
		switch (byte) {
			case '"':
				switch(state){
					case CsvParseStateEndOfRecordWithCR:
						[self finishLine];
					case CsvParseStateStartOfRecord:
						[self startRecord];
					case CsvParseStateStartOfField:
						[self startField];
						state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateInFieldWithoutQuote:
						[curField appendBytes: "\"" length: 1];
						//state = CsvParseStateInFieldWithoutQuote;
						break;
					case CsvParseStateInFieldWithQuoteFirstQuote:
						[curField appendBytes: "\"" length: 1];
						state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateInFieldWithQuoteCR:
						[self finishLine];
					case CsvParseStateInFieldWithQuote:
						state = CsvParseStateInFieldWithQuoteFirstQuote;
						break;
				}
				break;
			case ',':
				switch(state){
					case CsvParseStateEndOfRecordWithCR:
						[self finishLine];
					case CsvParseStateStartOfRecord:
						[self startRecord];
					case CsvParseStateStartOfField:
						[self startAndFinishField];
						state = CsvParseStateStartOfField;
						break;
					case CsvParseStateInFieldWithoutQuote:
						[self finishField];
						state = CsvParseStateStartOfField;
						break;
					case CsvParseStateInFieldWithQuote:
						[curField appendBytes: "," length: 1];
						//state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateInFieldWithQuoteFirstQuote:
						[self finishField];
						state = CsvParseStateStartOfField;
						break;
					case CsvParseStateInFieldWithQuoteCR:
						[self finishLine];
						[curField appendBytes: "," length: 1];
						state = CsvParseStateInFieldWithQuote;
						break;
				}
				break;
			case '\r':
				switch(state){
					case CsvParseStateStartOfRecord:
						[self startAndFinishRecord];
						state = CsvParseStateEndOfRecordWithCR;
						break;
					case CsvParseStateStartOfField:
						[self startAndFinishField];
						[self finishRecord];
						state = CsvParseStateEndOfRecordWithCR;
						break;
					case CsvParseStateInFieldWithoutQuote:
						[self finishField];
						[self finishRecord];
						state = CsvParseStateEndOfRecordWithCR;
						break;
					case CsvParseStateInFieldWithQuote:
						[curField appendBytes: "\r" length: 1];
						state = CsvParseStateInFieldWithQuoteCR;
						break;
					case CsvParseStateInFieldWithQuoteFirstQuote:
						[self finishField];
						[self finishRecord];
						state = CsvParseStateEndOfRecordWithCR;
						break;
					case CsvParseStateInFieldWithQuoteCR:
						[self finishLine];
						[curField appendBytes: "\r" length: 1];
						//state = CsvParseStateInFieldWithQuoteCR;
						break;
					case CsvParseStateEndOfRecordWithCR:
						[self finishLine];
						[self startAndFinishRecord];
						//state = CsvParseStateEndOfRecordWithCR;
						break;
				}
				break;
			case '\n':
				switch(state){
					case CsvParseStateStartOfRecord:
						[self startAndFinishRecord];
						[self finishLine];
						//state = CsvParseStateStartOfRecord;
						break;
					case CsvParseStateStartOfField:
						[self startAndFinishField];
						[self finishRecord];
						[self finishLine];
						state = CsvParseStateStartOfRecord;
						break;
					case CsvParseStateInFieldWithoutQuote:
					case CsvParseStateInFieldWithQuoteFirstQuote:
						[self finishField];
						[self finishRecord];
						[self finishLine];
						state = CsvParseStateStartOfRecord;
						break;
					case CsvParseStateInFieldWithQuote:
					case CsvParseStateInFieldWithQuoteCR:
						[curField appendBytes: "\n" length: 1];
						[self finishLine];
						state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateEndOfRecordWithCR:
						[self finishLine];
						state = CsvParseStateStartOfRecord;
						break;
				}
				break;
			default:
				switch(state){
					case CsvParseStateStartOfRecord:
						[self startRecord];
					case CsvParseStateStartOfField:
						[self startField];
						[curField appendBytes: &byte length: 1];
						state = CsvParseStateInFieldWithoutQuote;
						break;
					case CsvParseStateInFieldWithoutQuote:
					case CsvParseStateInFieldWithQuote:
						[curField appendBytes: &byte length: 1];
						//state = CsvParseStateInFieldWithoutQuote;
						//state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateInFieldWithQuoteFirstQuote:
						[self error: @"illegal double quote escaping"];
						[curField appendBytes: "\"" length: 1];
						[curField appendBytes: &byte length: 1];
						state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateInFieldWithQuoteCR:
						[self finishLine];
						[curField appendBytes: &byte length: 1];
						state = CsvParseStateInFieldWithQuote;
						break;
					case CsvParseStateEndOfRecordWithCR:
						[self finishLine];
						state = CsvParseStateStartOfRecord;
						break;
				}
				break;
		}
	}
}

-(void)finish{
	switch (state) {
		case CsvParseStateEndOfRecordWithCR:
			[self finishLine];
		case CsvParseStateStartOfRecord:
			[self finishFile];
			state = CsvParseStateEndOfFile;
			break;
		case CsvParseStateStartOfField:
			[self startAndFinishField];
			[self finishRecord];
			[self finishFile];
			state = CsvParseStateEndOfFile;
			break;
		case CsvParseStateInFieldWithQuoteCR:
			[self finishLine];
		case CsvParseStateInFieldWithQuote:
			[self error: @"end of file reached"];
		case CsvParseStateInFieldWithoutQuote:
		case CsvParseStateInFieldWithQuoteFirstQuote:
			[self finishField];
			[self finishRecord];
			[self finishFile];
			state = CsvParseStateEndOfFile;
			break;
	}
}

-(void)startRecord{
	++record;
	self.fields = [[[NSMutableArray alloc] init] autorelease];
}

-(void)startField{
	self.curField = [[[NSMutableData alloc] init] autorelease];
}

-(void)finishField{
	NSString* str = [[[NSString alloc] initWithData: curField encoding: encoding] autorelease];
	[fields addObject: str];
	self.curField = nil;
}

-(void)startAndFinishField{
	[fields addObject: @""];
}

-(void)finishLine{
	++line;
}

-(void)finishRecord{
	if([delegate respondsToSelector: @selector(csvDidParseRecord:values:)]){
		[delegate csvDidParseRecord: self values: fields];
	}
	self.fields = nil;
}

-(void)startAndFinishRecord{
	++record;
}

-(void)finishFile{
	if([delegate respondsToSelector: @selector(csvDidFinishParse:)]){
		[delegate csvDidFinishParse: self];
	}
}

-(void)error: (NSString*)message{
	NSLog(@"record %d, line %d: %@", record, line, message);
}
@end
