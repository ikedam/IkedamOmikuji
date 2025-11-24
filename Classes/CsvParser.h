//
//  CsvParser.h
//  WordCard
//
//  Created by minidam on 11/01/09.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
@class CsvParser;

@protocol CsvParserDelegate <NSObject>

@optional
-(BOOL)csvDidParseRecord: (CsvParser*)parser values: (NSArray*)values;
-(BOOL)csvDidFinishParse: (CsvParser*)parser;

@end

enum CsvParseState{
	CsvParseStateStartOfRecord, /*レコードの開始点*/
	CsvParseStateStartOfField, /*フィールドの開始点(レコードの開始点以外)*/
	CsvParseStateInFieldWithoutQuote, /*クオートなしのフィールド*/
	CsvParseStateInFieldWithQuote, /*クオートありのフィールド*/
	CsvParseStateInFieldWithQuoteFirstQuote, /*クオートあり、1文字のクオートの後*/
	CsvParseStateInFieldWithQuoteCR, /*クオートありのフィールド、CRの後*/
	CsvParseStateEndOfRecordWithCR, /*CRでレコード終わり*/
	CsvParseStateEndOfFile, /*ファイル終了*/
};

/*状態遷移
  次の状態,出力文字,その他の処理
 　　StartOfRecord
        " -> InFieldWithQuote,null,レコード開始/フィールド開始
        , -> StartOfField,null,レコード開始/フィールド開始/フィールド終了
        ¥r -> EndOfRecordWithCR,null,レコード開始/フィールド開始/フィールド終了/レコード終了
        ¥n -> StartOfRecord,null,レコード開始/フィールド開始/フィールド終了/レコード終了/ライン終了
        EOF -> EndOfFile,null,ファイル終了
        any -> InFieldWithoutQuote,[in],レコード開始/フィールド開始
    StartOfField
        " -> InFieldWithQuote,null,フィールド開始
        , -> StartOfField,null,フィールド開始/フィールド終了
        ¥r -> EndOfRecordWithCR,null,フィールド開始/フィールド終了/レコード終了
        ¥n -> StartOfRecord,null,フィールド開始/フィールド終了/レコード終了/ライン終了
        EOF -> EndOfFile,null,フィールド開始/フィールド終了/レコード終了/ファイル終了
        any -> InFieldWithoutQuote,[in],フィールド開始
    InFieldWithoutQuote
        " -> InFieldWithoutQuote,",
        , -> StartOfField,null,フィールド終了
        ¥r -> EndOfRecordWithCR,null,フィールド終了/レコード終了
        ¥n -> StartOfRecord,null,フィールド終了/レコード終了/ライン終了
        EOF -> EndOfFile,null,フィールド終了/レコード終了/ファイル終了
        any -> InFieldWithoutQuote,[in],
	InFieldWithQuote
		" -> InFieldWithQuoteFirstQuote,null,
        , -> InFieldWithQuote,',',
        ¥r -> InFieldWithQuoteCR,¥r,
        ¥n -> InFieldWithQuote,¥n,ライン終了
        EOF -> EndOfFile,null,エラー/フィールド終了/レコード終了/ファイル終了
        any -> InFieldWithQuote,[in],
    InFieldWithQuoteFirstQuote
        " -> InFieldWithQuote,",
        , -> StartOfField,null,フィールド終了
        ¥r -> EndOfRecordWithCR,null,フィールド終了/レコード終了
        ¥n -> StartOfRecord,null,フィールド終了/レコード終了/ライン終了
        EOF -> EndOfFile,null,フィールド終了/レコード終了/ファイル終了
        any -> InFieldWithQuote,"+[in],エラー
    InFieldWithQuoteCR
        " -> InFieldWithQuoteFirstQuote,null,ライン終了(早期)
        , -> InFieldWithQuote,',',ライン終了(早期)
		¥r -> InFieldWithQuoteCR,¥r,ライン終了(早期)
        ¥n -> InFieldWithQuote,¥n,ライン終了
        EOF -> EndOfFile,null,ライン終了(早期)/エラー/フィールド終了/レコード終了/ファイル終了
		any -> InFieldWithQuote,[in],ライン終了(早期)
    EndOfRecordWithCR
        " -> InFieldWithQuote,null,ライン終了(早期)/レコード開始/フィールド開始
		, -> StartOfField,null,ライン終了(早期)/レコード開始/フィールド開始/フィールド終了
        ¥r -> EndOfRecordWithCR,null,ライン終了(早期)/レコード開始/フィールド開始/フィールド終了/レコード終了
        ¥n -> StartOfRecord,null,ライン終了
        EOF -> EndOfFile,null,ライン終了(早期)/ファイル終了
        any -> InFieldWithoutQuote,[in],ライン終了(早期)/レコード開始
 */

@interface CsvParser : NSObject {
	id<CsvParserDelegate> delegate;
	NSMutableData* curField;
	NSMutableArray* fields;
	int line;
	int record;
	enum CsvParseState state;
	NSStringEncoding encoding;
}

@property(nonatomic,assign) id<CsvParserDelegate> delegate;
@property(nonatomic,retain) NSMutableData* curField;
@property(nonatomic,retain) NSMutableArray* fields;
@property(nonatomic,assign) NSStringEncoding encoding;
@property(nonatomic,readonly) int line;
@property(nonatomic,readonly) int record;

-init;
-(void)dealloc;
-(void)appendData: (NSData*)data;
-(void)finish;

-(void)startRecord;
-(void)startField;
-(void)finishField;
-(void)startAndFinishField;
-(void)finishLine;
-(void)finishRecord;
-(void)startAndFinishRecord;
-(void)finishFile;
-(void)error: (NSString*)message;

@end
