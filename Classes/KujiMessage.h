//
//  KujiMessage.h
//  Omikuji2
//
//  Created by minidam on 11/01/12.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@interface KujiMessage : NSManagedObject {

}

@property(nonatomic,copy) NSString* message;
@property(nonatomic,copy) NSString* uri;
@property(nonatomic,copy) NSDate* created;

+ (KujiMessage*)insertNewObject: (NSManagedObjectContext*)context;
+ (NSFetchedResultsController*)fetchAll: (NSManagedObjectContext*)context
							   delegate: (id <NSFetchedResultsControllerDelegate>)delegate;
+ (NSUInteger)getAllMessageCount: (NSManagedObjectContext*)context;

@end
