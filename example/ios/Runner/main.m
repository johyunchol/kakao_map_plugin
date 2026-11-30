#import <Flutter/Flutter.h>
#import <UIKit/UIKit.h>

#import "GeneratedPluginRegistrant.h"

#if __has_include(<Flutter/FlutterSceneDelegate.h>)

@interface AppDelegate : FlutterAppDelegate <FlutterImplicitEngineDelegate>
@end

@implementation AppDelegate
- (void)didInitializeImplicitFlutterEngine:(NSObject<FlutterImplicitEngineBridge> *)engineBridge {
  [GeneratedPluginRegistrant registerWithRegistry:engineBridge.pluginRegistry];
}
@end

@interface ExampleSceneDelegate : FlutterSceneDelegate
@end

@implementation ExampleSceneDelegate
@end

#else

@interface AppDelegate : FlutterAppDelegate
@end

@implementation AppDelegate
@end

// Older Flutter engines find the storyboard's FlutterViewController through
// the app delegate's window. UIKit gives that window to the scene delegate.
@interface ExampleSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow *window;
@end

@implementation ExampleSceneDelegate
- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions {
  AppDelegate *delegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
  delegate.window = self.window;
  [GeneratedPluginRegistrant registerWithRegistry:delegate];
}
@end

#endif

int main(int argc, char *argv[]) {
  @autoreleasepool {
    return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class));
  }
}
