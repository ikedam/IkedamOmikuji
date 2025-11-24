//
//  KujiMessage.m
//  Omikuji2
//
//  Created by minidam on 11/01/12.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "KujiMessage.h"


@implementation KujiMessage

@dynamic message, uri, created;

static NSString* entityName = @"KujiMessage";

+ (KujiMessage*)insertNewObject: (NSManagedObjectContext*)context{
	KujiMessage* message = [NSEntityDescription insertNewObjectForEntityForName: entityName
														 inManagedObjectContext: context

							];
	message.created = [NSDate date];
	return message;
}

+ (NSFetchedResultsController*)fetchAll: (NSManagedObjectContext*)context
							   delegate: (id <NSFetchedResultsControllerDelegate>)delegate{
	// Create the fetch request for the entity.
	NSFetchRequest *fetchRequest = [[[NSFetchRequest alloc] init] autorelease];
	// Edit the entity name as appropriate.
	[fetchRequest setEntity: [NSEntityDescription
							  entityForName:entityName
							  inManagedObjectContext:context
							  ]];
	
	// Set the batch size to a suitable number.
	[fetchRequest setFetchBatchSize:20];
	
	// Edit the sort key as appropriate.
	 NSSortDescriptor *sortDescriptor = [[[NSSortDescriptor alloc] initWithKey:@"created" ascending:YES] autorelease];
	 NSArray *sortDescriptors = [[[NSArray alloc] initWithObjects:sortDescriptor, nil] autorelease];
	 [fetchRequest setSortDescriptors:sortDescriptors];
	
	// Edit the section name key path and cache name if appropriate.
	// nil for section name key path means "no sections".
	NSFetchedResultsController* fetchedResultsController = 
	[[[NSFetchedResultsController alloc]
	 initWithFetchRequest: fetchRequest
	 managedObjectContext: context
	 sectionNameKeyPath:nil
	 cacheName:nil
	 ] autorelease];
	fetchedResultsController.delegate = delegate;
    
    NSError *error = nil;
	if (![fetchedResultsController performFetch:&error]) {
		return nil;
	}
	
	return fetchedResultsController;
}

+ (NSUInteger)getAllMessageCount: (NSManagedObjectContext*)context{
	// Create the fetch request for the entity.
	NSFetchRequest *fetchRequest = [[[NSFetchRequest alloc] init] autorelease];
	// Edit the entity name as appropriate.
	[fetchRequest setEntity: [NSEntityDescription
							  entityForName:entityName
							  inManagedObjectContext:context
							  ]];
	
	
	// Edit the section name key path and cache name if appropriate.
	// nil for section name key path means "no sections".
    
    NSError *error = nil;
	NSUInteger count = [context countForFetchRequest: fetchRequest error: &error];
	
	if (error != nil) {
		return -1;
	}
	
	return count;
}


@end
