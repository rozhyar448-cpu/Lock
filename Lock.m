#import <UIKit/UIKit.h>

static NSString *const kPassword = @"HAMA_ViP_NUMBER_ONE";   // پاسۆردەکەت لێرە بگۆڕە
static UIWindow *lockWindow;
static BOOL unlocked = NO;

static void showPrompt(void) {
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"پاسۆرد"
        message:@"تکایە پاسۆرد بنووسە"
        preferredStyle:UIAlertControllerStyleAlert];

    [alert addTextFieldWithConfigurationHandler:^(UITextField *f) {
        f.secureTextEntry = YES;
    }];

    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:@"چوونەژوورەوە"
        style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        if ([weakAlert.textFields.firstObject.text isEqualToString:kPassword]) {
            unlocked = YES;
            lockWindow.hidden = YES;
            lockWindow = nil;
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{ showPrompt(); });
        }
    }]];

    [lockWindow.rootViewController presentViewController:alert animated:YES completion:nil];
}

static void lockApp(void) {
    if (unlocked || lockWindow) return;

    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:UIWindowScene.class]) {
            lockWindow = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
            break;
        }
    }
    if (!lockWindow) return;

    lockWindow.windowLevel = UIWindowLevelAlert + 1;
    lockWindow.rootViewController = [UIViewController new];
    lockWindow.rootViewController.view.backgroundColor = UIColor.blackColor;
    [lockWindow makeKeyAndVisible];
    showPrompt();
}

__attribute__((constructor)) static void setup(void) {
    [NSNotificationCenter.defaultCenter
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *n) { lockApp(); }];
}
