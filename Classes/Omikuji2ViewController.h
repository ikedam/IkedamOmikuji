//
//  Omikuji2ViewController.h
//  Omikuji2
//
//  Created by minidam on 10/11/19.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import "KujiMessage.h"
#import "UIWindowMotionEventDelegate.h"
#import "UIWindowTouchesEventDelegate.h"

enum OmikujiState{
	OmikujiStateBoxWaitTurn,	// ひっくり返し待ち(未実装)
	OmikujiStateBoxWaitShake,	// シェイク待ち
	OmikujiStateBoxDrawing,		// くじを引いている
	OmikujiStateResultView,		//　結果画面
};

enum ShakemeState{
	ShakemeStateHidden,	// 表示されていない
	ShakemeStateShowing, // フェードイン中
	ShakemeStateShown,  // 表示中
	ShakemeStateHiding,	// フェードアウト中
};

@interface Omikuji2ViewController : UIViewController<UIWebViewDelegate, UIWindowMotionEventDelegate, UIWindowTouchesEventDelegate> {
@private
	IBOutlet UIView *drawView;
	IBOutlet UIImageView *kujiImageView;
	IBOutlet UIImageView* shakemeImageView;
	
	IBOutlet UIView *resultView;
	IBOutlet UIWebView* webView;
	IBOutlet UIButton *backButton;
	
	IBOutlet UIView* versionView;
	IBOutlet UILabel* versionLabel;
	
	enum OmikujiState state_;	//状態
	
	CGPoint origCenter;	//kujiImageViewの初期位置
	
	NSMutableArray* accessOrder_;	//ランダム配列されたインデックス
	int randomIndex;	// 上記の中での現在のインデックス
	
	// DBアクセス用
	NSManagedObjectContext* managedObjectContext_;
	NSFetchedResultsController* fetchedResultsController_;
	
	NSTimer* shakemeTimer_;
	enum ShakemeState shakemeState_;
}

@property(assign) enum OmikujiState state;
@property(nonatomic,retain) NSManagedObjectContext* managedObjectContext;
@property(nonatomic,retain) NSFetchedResultsController* fetchedResultsController;
@property(nonatomic,retain) NSMutableArray* accessOrder;
@property(retain) NSTimer* shakemeTimer;
@property(assign) enum ShakemeState shakemeState;

- (void)initRandomOrder;
- (KujiMessage*)getMessageAtRandom;
- (NSString*)getLuckyAtRandom: (KujiMessage*)message;

- (void)shaked;
- (void)enableBackButton;
- (void)animationDidStop:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context;
- (void)setMessage:(KujiMessage *)message;

- (IBAction)backButtonPressed: (id) sender;

- (void)startShakemeTimer: (NSTimeInterval)interval;
- (void)didShakemeTimerFired: (NSTimer*)timer;
- (void)showShakeme;
- (void)shakemeDidShow:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context;
- (void)hideShakeme;
- (void)hideShakemeImmediate;
- (void)shakemeDidHide:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context;

@end

