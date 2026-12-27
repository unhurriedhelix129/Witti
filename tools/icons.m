#import <Cocoa/Cocoa.h>

static void render(int size, NSImage *image, NSString *file) {
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL
        pixelsWide:size pixelsHigh:size bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES
        isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    NSGraphicsContext.currentContext.imageInterpolation = NSImageInterpolationHigh;
    [image drawInRect:NSMakeRect(0,0,size,size)];
    [NSGraphicsContext restoreGraphicsState];
    if (![[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:file atomically:YES]) exit(1);
}
int main(void) {
    @autoreleasepool {
        NSImage *image = [[NSImage alloc] initWithContentsOfFile:@"docs/icon.svg"];
        if (!image.valid) { NSLog(@"Cannot load docs/icon.svg"); return 1; }
        // Keep just the glyph for the menu bar. AppKit tints its alpha mask.
        NSXMLDocument *svg = [[NSXMLDocument alloc] initWithContentsOfURL:
            [NSURL fileURLWithPath:@"docs/icon.svg"] options:0 error:nil];
        NSXMLElement *background = [svg.rootElement elementsForName:@"rect"].firstObject;
        if (!background) { NSLog(@"Missing icon background"); return 1; }
        [background detach];
        NSImage *menuIcon = [[NSImage alloc] initWithData:svg.XMLData];
        if (!menuIcon.valid) { NSLog(@"Cannot load menu icon"); return 1; }
        for (int scale=1;scale<=2;scale++) {
            NSString *suffix = scale == 1 ? @"" : @"@2x";
            render(18*scale,menuIcon,[NSString stringWithFormat:@"build/Witti.app/Contents/Resources/Witch%@.png",suffix]);
            for (NSNumber *n in @[@16,@32,@128,@256,@512])
                render(n.intValue*scale,image,[NSString stringWithFormat:@"build/Witti.iconset/icon_%@x%@%@.png",n,n,suffix]);
        }
    }
}
