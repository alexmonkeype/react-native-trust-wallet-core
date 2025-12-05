import Foundation
import WalletCore

@objc(TrustWalletCore)
class TrustWalletCore: NSObject {

    // Object store to hold references to native objects
    // Using a simple dictionary with string keys
    private var walletStore: [String: Any] = [:]

    // Helper to store object and return ID
    private func storeObject(_ obj: Any) -> String {
        let id = UUID().uuidString
        walletStore[id] = obj
        return id
    }

    // --- Mnemonic ---

    @objc(createMnemonic:withResolver:withRejecter:)
    func createMnemonic(strength: Int, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        if let mnemonic = Mnemonic(strength: Int32(strength)) {
            let id = storeObject(mnemonic)
            resolve(id)
        } else {
            reject("CREATE_ERROR", "Failed to create mnemonic", nil)
        }
    }

    @objc(isValidMnemonic:withResolver:withRejecter:)
    func isValidMnemonic(mnemonicStr: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        let isValid = Mnemonic.isValid(mnemonic: mnemonicStr)
        resolve(isValid)
    }

    // --- HDWallet ---

    @objc(createWallet:passphrase:withResolver:withRejecter:)
    func createWallet(mnemonicId: String, passphrase: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        guard let mnemonic = walletStore[mnemonicId] as? Mnemonic else {
            reject("NOT_FOUND", "Mnemonic not found", nil)
            return
        }

        let wallet = HDWallet(mnemonic: mnemonic, passphrase: passphrase)
        let id = storeObject(wallet)
        resolve(id)
    }

    @objc(createWalletFromMnemonicString:passphrase:withResolver:withRejecter:)
    func createWalletFromMnemonicString(mnemonicStr: String, passphrase: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        guard let wallet = HDWallet(mnemonic: mnemonicStr, passphrase: passphrase) else {
            reject("CREATE_ERROR", "Failed to create wallet from mnemonic string", nil)
            return
        }
        let id = storeObject(wallet)
        resolve(id)
    }


    @objc(getAddressForCoin:coinTypeVal:withResolver:withRejecter:)
    func getAddressForCoin(walletId: String, coinTypeVal: Int, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        guard let wallet = walletStore[walletId] as? HDWallet else {
            reject("NOT_FOUND", "Wallet not found", nil)
            return
        }

        // CoinType is an enum in Swift, usually backed by UInt32 or Int
        // Check if CoinType(rawValue:) exists or similar
        guard let coinType = CoinType(rawValue: UInt32(coinTypeVal)) else {
             reject("INVALID_COIN", "Invalid coin type", nil)
             return
        }

        let address = wallet.getAddressForCoin(coinType: coinType)
        resolve(address)
    }

    // --- AnySigner ---

    @objc(sign:coinTypeVal:withResolver:withRejecter:)
    func sign(inputBase64: String, coinTypeVal: Int, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
        guard let inputData = Data(base64Encoded: inputBase64) else {
            reject("INVALID_INPUT", "Invalid base64 input", nil)
            return
        }

        guard let coinType = CoinType(rawValue: UInt32(coinTypeVal)) else {
             reject("INVALID_COIN", "Invalid coin type", nil)
             return
        }

        let outputData = AnySigner.sign(input: inputData, coin: coinType)
        let outputBase64 = outputData.base64EncodedString()
        resolve(outputBase64)
    }

    @objc(releaseObject:)
    func releaseObject(id: String) {
        walletStore.removeValue(forKey: id)
    }
}
