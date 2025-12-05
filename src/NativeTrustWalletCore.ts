import { NativeModules, Platform } from 'react-native';

const LINKING_ERROR =
  `The package 'react-native-trust-wallet-core' doesn't seem to be linked. Make sure: \n\n` +
  Platform.select({ ios: "- You have run 'pod install'\n", default: '' }) +
  '- You rebuilt the app after installing the package\n' +
  '- You are not using Expo Go\n';

// Use 'TrustWalletCore' to match getName() in Android and the @objc name in Swift
const TrustWalletCore = NativeModules.TrustWalletCore
  ? NativeModules.TrustWalletCore
  : new Proxy(
      {},
      {
        get() {
          throw new Error(LINKING_ERROR);
        },
      }
    );

export default TrustWalletCore;
