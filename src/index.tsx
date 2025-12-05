import TrustWalletCore from './NativeTrustWalletCore';

// Enum mirroring Trust Wallet Core CoinType
// This is a small subset for demonstration. In a full implementation, this should be exhaustive.
export enum CoinType {
  Bitcoin = 0,
  Ethereum = 60,
  Binance = 714,
  Cosmos = 118,
  Solana = 501,
  // ... add others as needed
}

export class Mnemonic {
  id: string;

  private constructor(id: string) {
    this.id = id;
  }

  static async create(strength: number = 128): Promise<Mnemonic> {
    const id = await TrustWalletCore.createMnemonic(strength);
    return new Mnemonic(id);
  }

  static async isValid(mnemonic: string): Promise<boolean> {
    return await TrustWalletCore.isValidMnemonic(mnemonic);
  }

  // Need to be careful: If we create a Mnemonic wrapper, we might want to release it natively eventually.
  // For now, we rely on the JS user to call release if they are done, or let it live.
  release() {
    TrustWalletCore.releaseObject(this.id);
  }
}

export class HDWallet {
  id: string;

  private constructor(id: string) {
    this.id = id;
  }

  static async create(mnemonic: Mnemonic, passphrase: string = ""): Promise<HDWallet> {
    const id = await TrustWalletCore.createWallet(mnemonic.id, passphrase);
    return new HDWallet(id);
  }

  static async createFromMnemonic(mnemonicStr: string, passphrase: string = ""): Promise<HDWallet> {
     const id = await TrustWalletCore.createWalletFromMnemonicString(mnemonicStr, passphrase);
     return new HDWallet(id);
  }

  async getAddressForCoin(coin: CoinType): Promise<string> {
    return await TrustWalletCore.getAddressForCoin(this.id, coin);
  }

  release() {
    TrustWalletCore.releaseObject(this.id);
  }
}

export class AnySigner {
  static async sign(inputBase64: string, coin: CoinType): Promise<string> {
    return await TrustWalletCore.sign(inputBase64, coin);
  }
}
