//
//  RDPSessionToolbar.m
//  iFreeRDP
//
//  Created by byungho on 6/21/26.
//

#import "RDPSessionToolbar.h"

@implementation RDPSessionToolbar

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event
{
	// A finger touch reports an empty button mask. Pointer events must reach the session
	// even when the system cursor is over a control.
	if (event && ([event type] == UIEventTypeHover || [event buttonMask] != 0))
		return nil;

	UIView *hit = [super hitTest:point withEvent:event];
	return hit == self ? nil : hit;
}

@end
