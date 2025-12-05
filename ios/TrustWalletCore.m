#import <React/RCTBridgeModule.h>

@interface RCT_EXTERN_MODULE(TrustWalletCore, NSObject)

RCT_EXTERN_METHOD(createMnemonic:(NSInteger)strength
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(isValidMnemonic:(NSString *)mnemonicStr
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(createWallet:(NSString *)mnemonicId
                  passphrase:(NSString *)passphrase
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(createWalletFromMnemonicString:(NSString *)mnemonicStr
                  passphrase:(NSString *)passphrase
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(getAddressForCoin:(NSString *)walletId
                  coinTypeVal:(NSInteger)coinTypeVal
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(sign:(NSString *)inputBase64
                  coinTypeVal:(NSInteger)coinTypeVal
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(releaseObject:(NSString *)id)

+ (BOOL)requiresMainQueueSetup
{
  return NO;
}

@end
