//
//  Omikuji2AppDelegate.h
//  Omikuji2
//
//  Created by minidam on 10/11/19.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import "CsvParser.h"

@class Omikuji2ViewController;

@interface Omikuji2AppDelegate : NSObject <UIApplicationDelegate, CsvParserDelegate> {
    UIWindow *window;
    Omikuji2ViewController *viewController;

@private
    NSManagedObjectContext *managedObjectContext_;
    NSManagedObjectModel *managedObjectModel_;
    NSPersistentStoreCoordinator *persistentStoreCoordinator_;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) IBOutlet Omikuji2ViewController *viewController;

@property (nonatomic, retain, readonly) NSManagedObjectContext *managedObjectContext;
@property (nonatomic, retain, readonly) NSManagedObjectModel *managedObjectModel;
@property (nonatomic, retain, readonly) NSPersistentStoreCoordinator *persistentStoreCoordinator;

- (NSString *)applicationDocumentsDirectory;
- (void)initKujiMessage;
- (void)importCsvToKujiMessage: (NSFileHandle*)hFile;
- (void)doFatalError: (NSError*)error;

@end

