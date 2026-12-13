/*
 Scene delegate (UIScene life cycle)

 Copyright 2013 Thincast Technologies GmbH, Author: Martin Fleisz

 This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
 If a copy of the MPL was not distributed with this file, You can obtain one at
 http://mozilla.org/MPL/2.0/.
 */

#import "SceneDelegate.h"

#import "AboutController.h"
#import "BookmarkListController.h"
#import "AppSettingsController.h"
#import "MainTabBarController.h"

@implementation SceneDelegate

@synthesize window = _window;

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions
{
	if (![scene isKindOfClass:[UIWindowScene class]])
		return;

	UIWindowScene *windowScene = (UIWindowScene *)scene;
	_window = [[UIWindow alloc] initWithWindowScene:windowScene];

	MainTabBarController *tabBarController = [[[MainTabBarController alloc] init] autorelease];

	// create bookmark view and navigation controller
	BookmarkListController *bookmarkListController =
	    [[[BookmarkListController alloc] initWithNibName:@"BookmarkListView"
	                                              bundle:nil] autorelease];
	UINavigationController *bookmarkNavigationController = [[[UINavigationController alloc]
	    initWithRootViewController:bookmarkListController] autorelease];

	// create app settings view and navigation controller
	AppSettingsController *appSettingsController =
	    [[[AppSettingsController alloc] initWithStyle:UITableViewStyleInsetGrouped] autorelease];
	UINavigationController *appSettingsNavigationController = [[[UINavigationController alloc]
	    initWithRootViewController:appSettingsController] autorelease];

	// create about view controller
	AboutController *aboutViewController =
	    [[[AboutController alloc] initWithNibName:nil bundle:nil] autorelease];

	// add tab-bar controller to the main window and display everything
	NSArray *tabItems =
	    [NSArray arrayWithObjects:bookmarkNavigationController, appSettingsNavigationController,
	                              aboutViewController, nil];
	[tabBarController setViewControllers:tabItems];

	[_window setRootViewController:tabBarController];
	[_window makeKeyAndVisible];

	if ([[connectionOptions URLContexts] count] > 0)
	{
		NSSet<UIOpenURLContext *> *contexts = [connectionOptions URLContexts];
		dispatch_async(dispatch_get_main_queue(), ^{
			[self scene:scene openURLContexts:contexts];
		});
	}
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts
{
	for (UIOpenURLContext *context in URLContexts)
	{
		NSURL *url = [context URL];
		if (![url isFileURL] || ![[[url pathExtension] lowercaseString] isEqualToString:@"rdp"])
			continue;

		MainTabBarController *tabs = (MainTabBarController *)[_window rootViewController];
		UINavigationController *navigation = (UINavigationController *)[[tabs viewControllers] firstObject];
		BookmarkListController *bookmarks = (BookmarkListController *)[[navigation viewControllers] firstObject];
		if (!bookmarks)
			return;

		[tabs setSelectedViewController:navigation];
		UIViewController *presenter = [navigation visibleViewController];
		while ([presenter presentedViewController])
			presenter = [presenter presentedViewController];

		if (presenter == bookmarks)
		{
			[bookmarks openConnectionFileAtURL:url];
		}
		else if (presenter && ![presenter isKindOfClass:[UIAlertController class]])
		{
			UIAlertController *alert = [UIAlertController
			    alertControllerWithTitle:NSLocalizedString(@"RDP File Ready to Open", nil)
			                     message:NSLocalizedString(@"Return to the connections list, then open the RDP file again.", nil)
			              preferredStyle:UIAlertControllerStyleAlert];
			[alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil)
			                                         style:UIAlertActionStyleDefault
			                                       handler:nil]];
			[presenter presentViewController:alert animated:YES completion:nil];
		}
		return;
	}
}

- (void)dealloc
{
	[_window release];
	[super dealloc];
}

@end
