// Render each given .app bundle's icon (as macOS draws it) to <outdir>/<name>.png, skipping existing ones.
// Usage: osascript -l JavaScript app-icons.js <outdir> <app>...
ObjC.import('AppKit');
function run(argv) {
	const out = argv[0];
	const fm = $.NSFileManager.defaultManager;
	for (const p of argv.slice(1)) {
		const name = p.split('/').pop().replace(/\.app$/, '');
		const dest = out + '/' + name + '.png';
		if (fm.fileExistsAtPath(dest)) continue;
		const icon = $.NSWorkspace.sharedWorkspace.iconForFile(p);
		const rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
			null, 256, 256, 8, 4, true, false, $.NSDeviceRGBColorSpace, 0, 0);
		$.NSGraphicsContext.saveGraphicsState;
		$.NSGraphicsContext.setCurrentContext($.NSGraphicsContext.graphicsContextWithBitmapImageRep(rep));
		icon.drawInRectFromRectOperationFraction($.NSMakeRect(0, 0, 256, 256), $.NSZeroRect, $.NSCompositingOperationSourceOver, 1.0);
		$.NSGraphicsContext.restoreGraphicsState;
		rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $()).writeToFileAtomically(dest, true);
	}
}
