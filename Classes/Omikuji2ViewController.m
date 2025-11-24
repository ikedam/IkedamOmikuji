//
//  Omikuji2ViewController.m
//  Omikuji2
//
//  Created by minidam on 10/11/19.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import "Omikuji2ViewController.h"
#import "UIEventWindow.h"

@implementation Omikuji2ViewController

@synthesize state=state_;
@synthesize managedObjectContext=managedObjectContext_;
@synthesize fetchedResultsController=fetchedResultsController_;
@synthesize accessOrder = accessOrder_;
@synthesize shakemeTimer=shakemeTimer_;
@synthesize shakemeState=shakemeState_;


/*
// The designated initializer. Override to perform setup that is required before the view is loaded.
- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    if ((self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil])) {
        // Custom initialization
    }
    return self;
}
*/

/*
// Implement loadView to create a view hierarchy programmatically, without using a nib.
- (void)loadView {
}
*/


// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad {
    [super viewDidLoad];
	origCenter = kujiImageView.center;
	self.state =  OmikujiStateBoxWaitTurn;
	
	// スクロールを無効にする
	for(id subview in webView.subviews){
		if([[subview class] isSubclassOfClass: [UIScrollView class]]){
			UIScrollView* scrollView = subview;
			scrollView.bounces = NO;
		}
	}
}

-(void)viewWillAppear:(BOOL)animated{
	[super viewWillAppear: animated];
	self.fetchedResultsController =
		[KujiMessage fetchAll: self.managedObjectContext
					 delegate: nil
		];
	[self initRandomOrder];
	
	// バージョン情報の表示
	NSString* version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleVersion"];
	versionLabel.text = version;
}

- (void)viewDidAppear:(BOOL)animated {
	[super viewDidAppear:animated];
	
	UIEventWindow* window = (UIEventWindow*)self.view.window;
	window.motionEventDelegate = self;
	window.touchesEventDelegate = self;
	
	// ３秒後に「振ってね」を表示
	[self startShakemeTimer: 3.0];
}

// シェイクイベントを受け取ったよ！
// 実際の処理はshakedで行う。
- (void)window:(UIWindow*)window motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event{
	[self shaked];
}

// タッチイベントを受け取ったよ！
- (void)window:(UIWindow*)window touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event{
	if(self.state == OmikujiStateBoxWaitTurn || self.state == OmikujiStateBoxWaitShake){
		[self showShakeme];
	}
}


/*
// Override to allow orientations other than the default portrait orientation.
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait);
}
*/

- (void)didReceiveMemoryWarning {
	// Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
	
	// Release any cached data, images, etc that aren't in use.
}

- (void)viewWillDisappear:(BOOL)animated {
	[self hideShakemeImmediate];
	UIEventWindow* window = (UIEventWindow*)self.view.window;
	window.motionEventDelegate = nil;
	window.touchesEventDelegate = nil;
	
	[super viewWillDisappear:animated];
}

- (void)viewDidUnload {
	// Release any retained subviews of the main view.
	// e.g. self.myOutlet = nil;
}


- (void)dealloc {
	self.accessOrder = nil;
	self.managedObjectContext = nil;
	self.fetchedResultsController = nil;
	self.shakemeTimer = nil;
	
	// IBOutlet
	[drawView release];
	[kujiImageView release];
	[resultView release];
	[shakemeImageView release];
	webView.delegate = nil;
	[webView release];
	[backButton release];
	[versionView release];
	[versionLabel release];
	
    [super dealloc];
}

// メッセージをランダムに並べる
- (void)initRandomOrder{
	id <NSFetchedResultsSectionInfo> sectionInfo =
	[[self.fetchedResultsController sections] objectAtIndex: 0];
	int objNum = [sectionInfo numberOfObjects];
	
	self.accessOrder = [[[NSMutableArray alloc] initWithCapacity: objNum] autorelease];
	for(int i = 0; i < objNum; ++i){
		[self.accessOrder addObject: [NSNumber numberWithInt: i]];
	}
	for(int pos1 = 0; pos1 < objNum; ++pos1){
		int pos2 = (arc4random() % (objNum - pos1)) + pos1;
		[self.accessOrder exchangeObjectAtIndex: pos1
							  withObjectAtIndex: pos2
		 ];
	}
	randomIndex = 0;
}

// 次のくじの結果を取得する
- (KujiMessage*)getMessageAtRandom {
	if(++randomIndex >= [self.accessOrder count]){
		randomIndex = 0;
		if([self.accessOrder count] == 0){
			return nil;
		}
	}
	int pos = [[self.accessOrder objectAtIndex: randomIndex] intValue];
	NSIndexPath* indexPath = [NSIndexPath indexPathForRow: pos inSection: 0];
	
	return [self.fetchedResultsController objectAtIndexPath:indexPath];
}

// 吉の表示
struct LuckyDistribution{
	NSString* luckyName;
	NSInteger weight;
};

struct LuckyDistribution luckyDistribution[] = {
	{@"吉", 100},
	{@"小吉", 100},
	{@"末吉", 100},
	{@"大吉", 10},
	{@"中吉", 40},
	{@"吉凶糾える縄の如し", 1},
};

static NSInteger totalWeight = 0;

- (NSString*)getLuckyAtRandom: (KujiMessage*)message{
	if(totalWeight == 0){
		for(int i = 0; i < sizeof(luckyDistribution) / sizeof(luckyDistribution[0]); ++i){
			totalWeight += luckyDistribution[i].weight;
		}
	}
	NSInteger pos = arc4random() % totalWeight;
	for(int i = 0; i < sizeof(luckyDistribution) / sizeof(luckyDistribution[0]); ++i){
		pos -= luckyDistribution[i].weight;
		if(pos < 0){
			return luckyDistribution[i].luckyName;
		}
	}
	
	return @"吉";
}


// シェイクイベントを受け取ったよ！
// 実際のイベント受け取りはmotionEndedで行っている
- (void)shaked{
	// シェイクイベントっていま受け付けてたっけ？
	if(
	   self.state != OmikujiStateBoxWaitTurn &&	// 未実装なのでシェイク待ちと同じ扱い
	   self.state != OmikujiStateBoxWaitShake
	   ){
		return;
	}
	
	self.state = OmikujiStateBoxDrawing;
	
	KujiMessage* message = [self getMessageAtRandom];
	[self setMessage: message];
	
	// くじのアニメーション
	[ UIView beginAnimations: @"outer" context:nil ];
		// アニメーションが終わったらanimationFinishedを呼ぶよ！
		[ UIView setAnimationDelegate: self ];
		[ UIView setAnimationDidStopSelector: @selector(animationDidStop:finished:context:)];
		[ UIView setAnimationDuration: 5 ];
		
		CGPoint center = kujiImageView.center;
		center.y -= 400;
		kujiImageView.center = center;
		[ UIView beginAnimations: nil context:nil ];
			[ UIView setAnimationDelay: 2];
			[ UIView setAnimationDuration: 2 ];
			
			drawView.alpha = 0;
			//resultView.alpha = 1;
		[ UIView commitAnimations];
	[ UIView commitAnimations];
	
	// 1秒後にボタンを有効にする
	[self performSelector: @selector(enableBackButton)
			   withObject: nil
			   afterDelay: 3
	 ];
}

- (void)enableBackButton{
	if(self.state != OmikujiStateBoxDrawing){
		return;
	}
	backButton.enabled = YES;
}

// アニメーション終了
- (void)animationDidStop:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context{
	if(![finished boolValue]){
		// アニメーションが正常終了していない。
		// 「もう一回」でキャンセルされたと思われる。
		return;
	}
	if(self.state != OmikujiStateBoxDrawing){
		return;
	}
	self.state = OmikujiStateResultView;
}

// メッセージ表示
- (void)setMessage: (KujiMessage*)message{
	NSString* messageStr = 
		[NSString stringWithFormat: @"%@<span style=\"font-weight: bold; color: magenta;\">%@</span>", message.message, [self getLuckyAtRandom: message]];
	if(message.uri != nil){
		messageStr = [NSString stringWithFormat: @"<a href=\"%@\">%@</a>", message.uri, messageStr];
	}
	NSString* source = [NSString stringWithFormat: @"<span style=\"font-size: xx-large\">%@</span>", messageStr];
	[webView loadHTMLString: source baseURL: nil];
}

// ページ内のURLをクリックしたときの挙動
- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType{
	if(navigationType == UIWebViewNavigationTypeOther){
		return YES;
	}
	if(navigationType != UIWebViewNavigationTypeLinkClicked){
		return NO;
	}
	
	[[UIApplication sharedApplication] openURL: [request URL]];
	return NO;
}

- (void)setState: (enum OmikujiState)newState{
	//NSLog(@"%d -> %d\n", state_, newState);
	switch(newState){
		case OmikujiStateBoxWaitTurn:
		case OmikujiStateBoxWaitShake:
			// おみくじビューを表示
			// くじの位置は初期位置へ
			kujiImageView.center = origCenter;
			drawView.hidden = FALSE;
			drawView.alpha = 1;
			
			// 結果ビューは表示しない
			resultView.hidden = TRUE;
			resultView.alpha = 0;
			backButton.enabled = FALSE;
			
			// 10秒後に「振ってね」を表示
			[self startShakemeTimer: 10];
			
			break;
		case OmikujiStateBoxDrawing:
			[self hideShakemeImmediate];
			// おみくじビューを表示(これから透明になる)
			// くじの位置は初期位置へ
			kujiImageView.center = origCenter;
			drawView.alpha = 1;
			drawView.hidden = FALSE;
			
			// 結果ビューも表示
			backButton.enabled = FALSE;
			resultView.alpha = 1;
			resultView.hidden = FALSE;
			
			break;
		case OmikujiStateResultView:
			if(state_ != OmikujiStateBoxDrawing){
				// おみくじのアニメーション中でない場合は無視
				return;
			}
			// おみくじビューは非表示
			drawView.hidden = TRUE;
			drawView.alpha = 0;
			
			// 結果ビューを表示
			resultView.hidden = FALSE;
			resultView.alpha = 1;
			backButton.enabled = TRUE;
			break;
			
	}
	state_ = newState;
}



// 「戻る」ボタン押下
- (IBAction)backButtonPressed: (id)sender{
	if(
	   self.state != OmikujiStateBoxDrawing &&
	   self.state != OmikujiStateResultView
	){
		return;
	}
	self.state = OmikujiStateBoxWaitTurn;
}

// 新しいタイマーが設定されたら、古いタイマーは停止させる
- (void)setShakemeTimer:(NSTimer *)timer{
	if(shakemeTimer_ == timer){
		return;
	}
	[shakemeTimer_ invalidate];
	[shakemeTimer_ release];
	shakemeTimer_ = [timer retain];
}

// 「振ってね」メッセージの状態。
// 排他処理用にatomicなプロパティとして実現。
// おかしな状態遷移は拒否する。
- (void)setShakemeState:(enum ShakemeState)newShakemeState{
	switch(newShakemeState){
		case ShakemeStateShowing:
			if(shakemeState_ != ShakemeStateHidden){
				return;
			}
			break;
		case ShakemeStateShown:
			if(shakemeState_ != ShakemeStateShowing){
				return;
			}
			break;
		case ShakemeStateHiding:
			if(shakemeState_ != ShakemeStateShown){
				return;
			}
			break;
		default:
			break;
	}
	shakemeState_ = newShakemeState;
}

// 「振ってね」の表示状態の変更。
// 排他処理で状態遷移に失敗するとNOを返す。
- (BOOL)changeShakemeState: (enum ShakemeState)newShakemeState{
	if(self.shakemeState == newShakemeState){
		return NO;
	}
	self.shakemeState = newShakemeState;
	return self.shakemeState == newShakemeState;
}

// 指定された秒数後に「振ってね」を表示する(タイマーをセット)
- (void)startShakemeTimer: (NSTimeInterval)interval{
	self.shakemeTimer = [NSTimer scheduledTimerWithTimeInterval: interval
														 target: self
													   selector: @selector(didShakemeTimerFired:)
													   userInfo: nil
														repeats: NO
						 ];
}

- (void)didShakemeTimerFired: (NSTimer*)timer{
	if(timer == self.shakemeTimer){
		self.shakemeTimer = nil;
	}
	[self showShakeme];
}

// 「振ってね」を表示する(アニメーション)
- (void)showShakeme{
	if(![self changeShakemeState: ShakemeStateShowing]){
		// 既に表示中だったら処理は行わない
		return;
	}
	self.shakemeTimer = nil;	// タイマーが動作していたら停止する
	shakemeImageView.alpha = 0;
	shakemeImageView.hidden = NO;
	[UIView beginAnimations: nil context: nil];
		[UIView setAnimationCurve: UIViewAnimationCurveEaseOut];
		[UIView setAnimationDuration: 2];
		[UIView setAnimationDelegate: self];
		[UIView setAnimationDidStopSelector: @selector(shakemeDidShow:finished:context:)];
		shakemeImageView.alpha = 1;
	[UIView commitAnimations];
}

// 表示アニメーション完了
- (void)shakemeDidShow:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context{
	if(![finished boolValue]){
		// アニメーションが中断された。
		// おそらく、hideShowmeImmediateが呼ばれたと思われるので、
		// 一切の処理を行わない。
		return;
	}
	if(![self changeShakemeState: ShakemeStateShown]){
		return;
	}
	[self hideShakeme];
}

// 「振ってね」を消す(アニメーション)
// 消去後、１０秒後に再度表示される。
- (void)hideShakeme{
	if(![self changeShakemeState: ShakemeStateHiding]){
		return;
	}
	
	shakemeImageView.alpha = 1;
	shakemeImageView.hidden = NO;
	[UIView beginAnimations: nil context: nil];
		[UIView setAnimationCurve: UIViewAnimationCurveEaseIn];
		[UIView setAnimationDuration: 2];
		[UIView setAnimationDelegate: self];
		[UIView setAnimationDidStopSelector: @selector(shakemeDidHide:finished:context:)];
		shakemeImageView.alpha = 0;
	[UIView commitAnimations];
}

// 「振ってね」の表示を即座に消す。
// 明示的に表示を指示しない限り、二度と表示しない。
- (void)hideShakemeImmediate{
	[self changeShakemeState: ShakemeStateHidden];
	self.shakemeTimer = nil;
	shakemeImageView.alpha = 0;
}

// 「振ってね」の表示が消えた。
// 10秒後に再表示の設定を行う。
- (void)shakemeDidHide:(NSString *)animationID finished:(NSNumber *)finished context:(void *)context{
	if(![finished boolValue]){
		// アニメーションが中断された。
		// hideShakemeImmediateで割り込まれたと思われるので、
		// 処理を行わない。
		return;
	}
	if(![self changeShakemeState: ShakemeStateHidden]){
		return;
	}
	[self startShakemeTimer: 10];
}

@end
