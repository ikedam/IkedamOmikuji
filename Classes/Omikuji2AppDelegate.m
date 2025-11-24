//
//  Omikuji2AppDelegate.m
//  Omikuji2
//
//  Created by minidam on 10/11/19.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import "Omikuji2AppDelegate.h"
#import "Omikuji2ViewController.h"
#import "KujiMessage.h"

@implementation Omikuji2AppDelegate

@synthesize window;
@synthesize viewController;

#pragma mark -
#pragma mark Application lifecycle

- (void)awakeFromNib {
	// くじデータの初期化
	[self initKujiMessage];
	
	// DB接続をViewControllerへ引き渡す
	Omikuji2ViewController* controller = (Omikuji2ViewController*)viewController;
	controller.managedObjectContext = self.managedObjectContext;
}


/* くじデータの初期化を行う */
- (void)initKujiMessage{
	if([KujiMessage getAllMessageCount: self.managedObjectContext] != 0){
		// 既にデータがある
		return;
	}
	
	// ファイルからデータを取得
	NSFileHandle* hFile = [NSFileHandle fileHandleForReadingAtPath: 
						   [[NSBundle mainBundle] pathForResource: @"KujiMessages" ofType: @"csv" ]
						   ];
	[self importCsvToKujiMessage: hFile];
	[hFile closeFile];
}

- (void)importCsvToKujiMessage: (NSFileHandle*)hFile{
	CsvParser* parser = [[[CsvParser alloc] init] autorelease];
	parser.delegate = self;
	while(YES){
		NSData* data;
		data = [hFile readDataOfLength: 1024];
		if([data length] == 0){
			break;
		}
		[parser appendData: data];
	}
}

-(BOOL)csvDidParseRecord: (CsvParser*)parser values: (NSArray*)values{
	NSString* line = [values objectAtIndex: 0];
	if([line length] <= 0 || [line characterAtIndex: 0] == '#'){
		return YES;
	}
	
	if([values count] != 2){
		NSLog(@"Bad record at Line%d, Record%d: ignored", parser.line, parser.record);
		return YES;
	}
	
	KujiMessage* newMessage = [KujiMessage insertNewObject: self.managedObjectContext];
	NSString* message = [values objectAtIndex: 0];
	NSString* uri = [values objectAtIndex: 1];
	
	newMessage.message = message;
	newMessage.uri = (uri != nil && [uri length] > 0)?uri:nil;
	
	return YES;
}

-(BOOL)csvDidFinishParse: (CsvParser*)parser{
	NSError *error = nil;
	if ([self.managedObjectContext hasChanges] && ![self.managedObjectContext save:&error]) {
		[self doFatalError: error];
		return YES;
    }
	return YES;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {    
    
    // Override point for customization after application launch.

    // Add the view controller's view to the window and display.
    [window addSubview:viewController.view];
    [window makeKeyAndVisible];

    return YES;
}


- (void)applicationWillResignActive:(UIApplication *)application {
    /*
     Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
     Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
     */
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    /*
     Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
     If your application supports background execution, called instead of applicationWillTerminate: when the user quits.
     */
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    /*
     Called as part of  transition from the background to the inactive state: here you can undo many of the changes made on entering the background.
     */
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    /*
     Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     */
}


- (void)applicationWillTerminate:(UIApplication *)application {
    /*
     Called when the application is about to terminate.
     See also applicationDidEnterBackground:.
     */
}

#pragma mark -
#pragma mark Core Data stack

/**
 Returns the managed object context for the application.
 If the context doesn't already exist, it is created and bound to the persistent
 store coordinator for the application.
 */
- (NSManagedObjectContext *)managedObjectContext {    
	if (managedObjectContext_ != nil) {
		return managedObjectContext_;
	}
	
	NSPersistentStoreCoordinator *coordinator = self.persistentStoreCoordinator;
	if (coordinator != nil) {
		managedObjectContext_ = [[NSManagedObjectContext alloc] init];
		[managedObjectContext_ setPersistentStoreCoordinator:coordinator];
	}
	
	return managedObjectContext_;
}

/**
 Returns the managed object model for the application.
 If the model doesn't already exist, it is created from the application's model.
 */
- (NSManagedObjectModel *)managedObjectModel {
	
	if (managedObjectModel_ != nil) {
		return managedObjectModel_;
	}
	NSString *modelPath = [[NSBundle mainBundle] pathForResource:@"Omikuji2" ofType:@"momd"];
	if(modelPath == nil){
		modelPath = [[NSBundle mainBundle] pathForResource:@"Omikuji2" ofType:@"mom"];
	}
	NSURL *modelURL = [NSURL fileURLWithPath:modelPath];
	managedObjectModel_ = [[NSManagedObjectModel alloc] initWithContentsOfURL:modelURL];    
	return managedObjectModel_;
}

/**
 Returns the persistent store coordinator for the application.
 If the coordinator doesn't already exist, it is created and the application's store added to it.
 */
- (NSPersistentStoreCoordinator *)persistentStoreCoordinator {
    
	if (persistentStoreCoordinator_ != nil) {
		return persistentStoreCoordinator_;
	}
	
	NSURL *storeURL = [NSURL fileURLWithPath: [[self applicationDocumentsDirectory] stringByAppendingPathComponent: @"Omikuji2.sqlite"]];
    
	NSError *error = nil;
	persistentStoreCoordinator_ = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:[self managedObjectModel]];
	
	/*
	//　モデルのバージョン管理を行う
	NSDictionary *options = [NSDictionary dictionaryWithObjectsAndKeys:
							 [NSNumber numberWithBool:YES], NSMigratePersistentStoresAutomaticallyOption,
							 [NSNumber numberWithBool:YES], NSInferMappingModelAutomaticallyOption,
							 nil];
	 */
	NSDictionary* options = nil;
	
    if (![persistentStoreCoordinator_ addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:storeURL options:options error:&error]) {
		[self doFatalError: error];
		return nil;
    }    
    
    return persistentStoreCoordinator_;
}

#pragma mark -
#pragma mark Application's Documents directory

/**
 Returns the path to the application's Documents directory.
 */
- (NSString *)applicationDocumentsDirectory {
    return [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
}


#pragma mark -
#pragma mark Memory management

- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application {
    /*
     Free up as much memory as possible by purging cached data objects that can be recreated (or reloaded from disk) later.
     */
}


- (void)dealloc {
	[managedObjectContext_ release];
	[managedObjectModel_ release];
	[persistentStoreCoordinator_ release];
	
    [viewController release];
    [window release];
    [super dealloc];
}


// 致命的エラーの処理
- (void)doFatalError: (NSError*)error{
	//NSLog(@"Unresolved error %@, %@", error, [error userInfo]);
	//abort();
	UIAlertView* alertView = [[UIAlertView alloc] autorelease];
	[alertView initWithTitle: @"致命的エラー"
					 message: [NSString stringWithFormat: @"致命的エラーが発生しました。アプリケーションを再起動してください。再起動してもエラーが続く場合、アプリケーションを一度削除し、再インストールしてください。: %@", [error localizedDescription]]
					delegate: self
		   cancelButtonTitle: @"了解"
		   otherButtonTitles: nil
	 ];
	[alertView show];
}

- (void)alertView:(UIAlertView*)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
	// 「致命的エラー」アラート前提
	// iphoneアプリって終わらせる方法がないらしいよ！
	// abort();
}


@end
