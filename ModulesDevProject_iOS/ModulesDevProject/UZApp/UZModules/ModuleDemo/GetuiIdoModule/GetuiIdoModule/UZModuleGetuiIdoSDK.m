

#import "NSDictionaryUtils.h"
#import "UZAppDelegate.h"
#import "UZAppUtils.h"
#import "UZModuleGetuiIdoSDK.h"
#import <UserNotifications/UserNotifications.h>
#import "GTCountSDK.h"
#import <PushKit/PushKit.h>

typedef enum {
    preSetParams,
    startSdk,
    userId,
    registerEventProperties,
    gtcid,
    trackEventBegin,
    trackEventEnd,
    trackCountEvent,
    setProfile
} commonApiType;

@interface UZModuleGetuiIdoSDK ()<GTCountSDKDelegate> {
    NSInteger cbId;
}

@property (copy, nonatomic) NSString *appID;
//@property (copy, nonatomic) NSString *clientId;

@end

@implementation UZModuleGetuiIdoSDK

@synthesize appID = _appID;

+ (void)onAppLaunch:(NSDictionary *)launchOptions {
    // 方法在应用启动时被调用
}

- (id)initWithUZWebView:(UZWebView *)webView_ {
    if (self = [super initWithUZWebView:webView_]) {
        [theApp addAppHandle:self];
    }
    return self;
}

- (void)dispose {
    [theApp removeAppHandle:self];
}


// 模块接口定义
- (void)initialize:(NSDictionary *)paramDict {
    NSLog(@"IDO>>>startsdk");
    
    cbId = [self fetchCbId:paramDict];
    
//    NSDictionary *feature = [self getFeatureByName:@"GetuiIdo"];
//    self.appID = [feature stringValueForKey:@"ios_appid" defaultValue:nil];
//    NSString *channel = [feature stringValueForKey:@"ios_channelid" defaultValue:nil];
//    [GTCountSDK startSDKWithAppId:self.appID withChannelId:channel delegate:self];
}
  

//获取js层的回调函数cbId
- (NSInteger)fetchCbId:(NSDictionary *)paramDict {
    return [paramDict integerValueForKey:@"cbId" defaultValue:-1];
}

//通用的api接口处理 回调bool结果
- (void)commonApiWithBool:(commonApiType)t cbId:(NSDictionary *)paramDict {
    NSInteger cbIdTmp = [self fetchCbId:paramDict];
    NSInteger result = 0;
    NSString *dataStr = nil;
    @try {
        switch (t) {
            case preSetParams: {
                NSString *enableStr = [paramDict stringValueForKey:@"debugEnable" defaultValue:nil];
                if (enableStr) {
                    BOOL enable = [enableStr boolValue];
                    NSLog(@"IDO>>>setDebugEnable %@", @(enable));
                    [GTCountSDK setDebugEnable:enable];
                }
                
                NSString *sessionTime = [paramDict stringValueForKey:@"sessionTime" defaultValue:nil];
                if (sessionTime) {
                    NSLog(@"IDO>>>sessionTime %@", sessionTime);
                    [GTCountSDK sharedInstance].sessionTime = [sessionTime intValue];
                }
                
                NSString *minAppActiveDuration = [paramDict stringValueForKey:@"minAppActiveDuration" defaultValue:nil];
                if (minAppActiveDuration) {
                    NSLog(@"IDO>>>minAppActiveDuration %@", minAppActiveDuration);
                    [GTCountSDK sharedInstance].minAppActiveDuration = [minAppActiveDuration doubleValue];
                }
                
                NSString *maxAppActiveDuration = [paramDict stringValueForKey:@"maxAppActiveDuration" defaultValue:nil];
                if (minAppActiveDuration) {
                    NSLog(@"IDO>>>maxAppActiveDuration %@", maxAppActiveDuration);
                    [GTCountSDK sharedInstance].maxAppActiveDuration = [minAppActiveDuration doubleValue];
                }
                
                NSString *eventUploadInterval = [paramDict stringValueForKey:@"eventUploadInterval" defaultValue:nil];
                if (minAppActiveDuration) {
                    NSLog(@"IDO>>>eventUploadInterval %@", eventUploadInterval);
                    [GTCountSDK sharedInstance].eventUploadInterval = [eventUploadInterval intValue];
                }
                
                NSString *eventForceUploadSize = [paramDict stringValueForKey:@"eventForceUploadSize" defaultValue:nil];
                if (eventForceUploadSize) {
                    NSLog(@"IDO>>>eventForceUploadSize %@", eventForceUploadSize);
                    [GTCountSDK sharedInstance].eventForceUploadSize = [eventForceUploadSize intValue];
                }
                
                NSString *profileUploadInterval = [paramDict stringValueForKey:@"profileUploadInterval" defaultValue:nil];
                if (profileUploadInterval) {
                    NSLog(@"IDO>>>profileUploadInterval %@", profileUploadInterval);
                    [GTCountSDK sharedInstance].profileUploadInterval = [profileUploadInterval intValue];
                }
                
                NSString *profileForceUploadSize = [paramDict stringValueForKey:@"profileForceUploadSize" defaultValue:nil];
                if (profileForceUploadSize) {
                    NSLog(@"IDO>>>profileForceUploadSize %@", profileForceUploadSize);
                    [GTCountSDK sharedInstance].profileForceUploadSize = [profileForceUploadSize intValue];
                }
                
                NSString *userId = [paramDict stringValueForKey:@"userId" defaultValue:nil];
                if (userId) {
                    NSLog(@"IDO>>>userId %@", userId);
                    [GTCountSDK sharedInstance].userId = userId;
                }
                
                NSString *applicationGroupIdentifier = [paramDict stringValueForKey:@"applicationGroupIdentifier" defaultValue:nil];
                if (applicationGroupIdentifier) {
                    NSLog(@"IDO>>>setApplicationGroupIdentifier %@", applicationGroupIdentifier);
                    [GTCountSDK setApplicationGroupIdentifier:applicationGroupIdentifier];
                }
                
                
                NSDictionary *eventProperties = [paramDict dictValueForKey:@"eventProperties" defaultValue:nil];
                if (eventProperties) {
                    NSLog(@"IDO>>>registerEventProperties %@", eventProperties);
                    [GTCountSDK registerEventProperties:eventProperties];
                }
                result = 1;
                
            } break;
                
            case userId: {
                NSString *userId = [paramDict stringValueForKey:@"userId" defaultValue:nil];
                if (userId) {
                    NSLog(@"IDO>>>userId %@", userId);
                    [GTCountSDK sharedInstance].userId = userId;
                    
                    result = 1;
                }
            } break;
                
            case registerEventProperties: {
                NSDictionary *eventProperties = [paramDict dictValueForKey:@"eventProperties" defaultValue:nil];
                if (eventProperties) {
                    NSLog(@"IDO>>>registerEventProperties %@", eventProperties);
                    [GTCountSDK registerEventProperties:eventProperties];
                    result = 1;
                }
            } break;
                
            case gtcid: {
                dataStr = [GTCountSDK gtcid];
                result = 1;
            } break;
                
            //start
            case startSdk: {
                NSString *appid = [paramDict stringValueForKey:@"appId" defaultValue:nil];
                NSString *channel = [paramDict stringValueForKey:@"channel" defaultValue:nil];
                
                if (appid) {
                    NSLog(@"IDO>>>startSdk %@ %@", appid, channel);
                    [GTCountSDK startSDKWithAppId:appid withChannelId:channel delegate:self];
                    result = 1;
                }
            } break;
                
                //事件
            case trackEventBegin: {
                NSString *eventId = [paramDict stringValueForKey:@"eventId" defaultValue:nil];
                
                if (eventId != nil) {
                    NSLog(@"IDO>>>trackEventBegin %@", eventId);
                    [GTCountSDK trackCustomKeyValueEventBegin:eventId];
                    result = 1;
                }
            } break;
            case trackEventEnd: {
                NSString *eventId = [paramDict stringValueForKey:@"eventId" defaultValue:nil];
                
                NSDictionary *args = [paramDict dictValueForKey:@"args" defaultValue:nil];
                
                if (eventId != nil) {
                    NSLog(@"IDO>>>trackEventEnd %@ %@", eventId, args);
                    [GTCountSDK trackCustomKeyValueEventEnd:eventId withArgs:args withExt:nil];
                    result = 1;
                }
            } break;
            case trackCountEvent: {
                NSString *eventId = [paramDict stringValueForKey:@"eventId" defaultValue:nil];
                
                NSDictionary *args = [paramDict dictValueForKey:@"args" defaultValue:nil];
                
                if (eventId != nil) {
                    NSLog(@"IDO>>>trackCountEvent %@ %@", eventId, args);
                    [GTCountSDK trackCountEvent:eventId withArgs:args withExt:nil];
                    result = 1;
                }
            } break;
            case setProfile: {
                NSDictionary *profiles = [paramDict dictValueForKey:@"profiles" defaultValue:nil];
                
                if (profiles != nil) {
                    NSLog(@"IDO>>>setProfile %@", profiles);
                    [GTCountSDK setProfile: profiles];
                    result = 1;
                }
            } break;
                
        }
    }
    @catch (NSException *exception) {
        NSLog(@"%@", [exception description]);
    }
    NSMutableDictionary *ret = @{@"result":@(result)}.mutableCopy;
    if (dataStr) {
        ret[@"data"] = dataStr;
    }
    if (cbIdTmp > -1) {
        [self sendResultEventWithCallbackId:cbIdTmp dataDict:ret errDict:nil doDelete:YES];
    }
}

//MARK: - GTCountSDKDelegate

- (void)GTCountSDKDidReceiveGtcid:(NSString *)gtcid error:(NSError *)error {
    NSLog(@"IDO>>>GTCountSDKDidReceiveGtcid %@",gtcid);
    if (cbId > -1) {
        NSDictionary *ret = @{@"result":@(1),
                              @"type":@"GTCountSDKDidReceiveGtcid",
                              @"gtcid":gtcid?:@""};
        [self sendResultEventWithCallbackId:cbId dataDict:ret errDict:nil doDelete:NO];
    }
}

//MARK: - Methods

- (void)preSetParams:(NSDictionary *)paramDict {
    [self commonApiWithBool:preSetParams cbId:paramDict];
}

- (void)userId:(NSDictionary *)paramDict {
    [self commonApiWithBool:userId cbId:paramDict];
}

- (void)startSdk:(NSDictionary *)paramDict {
    [self commonApiWithBool:startSdk cbId:paramDict];
}

- (void)registerEventProperties:(NSDictionary *)paramDict {
    [self commonApiWithBool:registerEventProperties cbId:paramDict];
}

- (void)gtcid:(NSDictionary *)paramDict {
    [self commonApiWithBool:gtcid cbId:paramDict];
}

- (void)trackEventBegin:(NSDictionary *)paramDict {
    [self commonApiWithBool:trackEventBegin cbId:paramDict];
}

- (void)trackEventEnd:(NSDictionary *)paramDict {
    [self commonApiWithBool:trackEventEnd cbId:paramDict];
}

- (void)trackCountEvent:(NSDictionary *)paramDict {
    [self commonApiWithBool:trackCountEvent cbId:paramDict];
}

- (void)setProfile:(NSDictionary *)paramDict {
    [self commonApiWithBool:setProfile cbId:paramDict];
}

- (void)getVersion:(NSDictionary *)paramDict {
    NSLog(@"IDO>>>getVersion");
    NSInteger cbIdTmp = [self fetchCbId:paramDict];
    if (cbIdTmp > -1) {
        NSDictionary *ret = [NSDictionary dictionaryWithObjectsAndKeys:
                             [NSNumber numberWithInteger:1], @"result",
                             [GTCountSDK sdkVersion], @"version",
                             nil];
        [self sendResultEventWithCallbackId:cbIdTmp dataDict:ret errDict:nil doDelete:YES];
    }
}


@end
