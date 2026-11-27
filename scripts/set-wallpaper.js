ObjC.import("AppKit");

function run([imagePath]) {
    const workspace = $.NSWorkspace.sharedWorkspace;
    const imageURL = $.NSURL.fileURLWithPath(imagePath);
    const screens = $.NSScreen.screens;
    const screenCount = Number(screens.count);

    if (screenCount === 0) {
        throw new Error("No displays are available in this session");
    }

    for (let index = 0; index < screenCount; index++) {
        const screen = screens.objectAtIndex(index);
        const error = Ref();
        if (!workspace.setDesktopImageURLForScreenOptionsError(imageURL, screen, $.NSDictionary.dictionary, error)) {
            throw new Error(ObjC.unwrap(error[0].localizedDescription));
        }
    }
}
