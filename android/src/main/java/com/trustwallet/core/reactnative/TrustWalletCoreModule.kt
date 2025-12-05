package com.trustwallet.core.reactnative

import com.facebook.react.bridge.*
import wallet.core.jni.*
import java.util.UUID

class TrustWalletCoreModule(reactContext: ReactApplicationContext) : ReactContextBaseJavaModule(reactContext) {

    // Object store to hold references to native objects
    private val walletStore = mutableMapOf<String, Any>()

    init {
        // Initialize the library
        System.loadLibrary("TrustWalletCore")
    }

    override fun getName(): String {
        return "TrustWalletCore"
    }

    // Helper to store object and return ID
    private fun storeObject(obj: Any): String {
        val id = UUID.randomUUID().toString()
        walletStore[id] = obj
        return id
    }

    // --- Mnemonic ---

    @ReactMethod
    fun createMnemonic(strength: Int, promise: Promise) {
        try {
            val mnemonic = Mnemonic(strength)
            val id = storeObject(mnemonic)
            promise.resolve(id)
        } catch (e: Exception) {
            promise.reject("CREATE_ERROR", e)
        }
    }

    @ReactMethod
    fun isValidMnemonic(mnemonicStr: String, promise: Promise) {
        try {
            val isValid = Mnemonic.isValid(mnemonicStr)
            promise.resolve(isValid)
        } catch (e: Exception) {
            promise.resolve(false)
        }
    }

    // --- HDWallet ---

    @ReactMethod
    fun createWallet(mnemonicId: String, passphrase: String, promise: Promise) {
        try {
            val mnemonic = walletStore[mnemonicId] as? Mnemonic
            if (mnemonic == null) {
                promise.reject("NOT_FOUND", "Mnemonic not found")
                return
            }
            val wallet = HDWallet(mnemonic, passphrase)
            val id = storeObject(wallet)
            promise.resolve(id)
        } catch (e: Exception) {
            promise.reject("CREATE_ERROR", e)
        }
    }

    @ReactMethod
    fun createWalletFromMnemonicString(mnemonicStr: String, passphrase: String, promise: Promise) {
        try {
           val wallet = HDWallet(mnemonicStr, passphrase)
           val id = storeObject(wallet)
           promise.resolve(id)
        } catch (e: Exception) {
            promise.reject("CREATE_ERROR", e)
        }
    }

    @ReactMethod
    fun getAddressForCoin(walletId: String, coinTypeVal: Int, promise: Promise) {
        try {
            val wallet = walletStore[walletId] as? HDWallet
            if (wallet == null) {
                promise.reject("NOT_FOUND", "Wallet not found")
                return
            }
            // CoinType is an enum, we need to map int to Enum or use createFromValue if available
            // Wallet Core JNI usually exposes static createFromValue
            val coinType = CoinType.createFromValue(coinTypeVal)
            val address = wallet.getAddressForCoin(coinType)
            promise.resolve(address)
        } catch (e: Exception) {
            promise.reject("ADDRESS_ERROR", e)
        }
    }

    // --- AnySigner ---

    @ReactMethod
    fun sign(inputBase64: String, coinTypeVal: Int, promise: Promise) {
        try {
            // Decode base64 input
            val inputBytes = android.util.Base64.decode(inputBase64, android.util.Base64.DEFAULT)
            val coinType = CoinType.createFromValue(coinTypeVal)

            // Call AnySigner
            val outputBytes = AnySigner.sign(inputBytes, coinType)

            // Return base64 output
            val outputBase64 = android.util.Base64.encodeToString(outputBytes, android.util.Base64.NO_WRAP)
            promise.resolve(outputBase64)
        } catch (e: Exception) {
            promise.reject("SIGN_ERROR", e)
        }
    }

    @ReactMethod
    fun releaseObject(id: String) {
        walletStore.remove(id)
    }
}
