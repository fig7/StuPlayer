//
//  SKManager.swift
//  
//
//  Created by Stuart Fisher on 01/01/2025.
//

import Foundation

import OSLog
import StoreKit

let plvProductID = "com.fig7.spplv"
let lvProductID  = "com.fig7.splv"
let tvProductID  = "com.fig7.sptv"

enum StoreError: Error { case failedVerification }

@MainActor
class SKManager : ObservableObject {
  @Published var spProducts : [Product] = []
  @Published var purchasedProducts: [Product] = []
  @Published var canMakePayments = false

  @Published var plViewPurchased = false
  @Published var lViewPurchased  = false
  @Published var tViewPurchased  = false
  @Published var purchaseMade    = false

  @Published var inAppHelpTriggered = false

  private let productDict : [String : String]
  private var updateListenerTask: Task<Void, Never>? = nil

  init() {
    canMakePayments = AppStore.canMakePayments

    let plistPath = Bundle.main.path(forResource: "SPSKPL", ofType: "plist")
    if (plistPath == nil) {
      productDict = [:]

      let logger = Logger()
      logger.error("Product dictionary not found!")
      return
    }

    let plist = FileManager.default.contents(atPath: plistPath!)
    if( plist == nil) {
      productDict = [:]

      let logger = Logger()
      logger.error("Product dictionary failed to open!")
      return
    }

    productDict = (try? PropertyListSerialization.propertyList(from: plist!, format: nil) as? [String : String]) ?? [:]
    if(productDict.isEmpty) {
      let logger = Logger()
      logger.error("Product dictionary is empty!")
    }

    updateListenerTask = listenForTransactions()

    Task {
      await requestProducts()
      await updateCustomerProductStatus(intializing: true)
    }
  }

  deinit {
    updateListenerTask?.cancel()
  }

  func requestProducts() async {
    if(productDict.count == 0) {
      let logger = Logger()
      logger.error("Cannot request products, productDict is empty")
      return
    }

    do {
      spProducts = try await Product.products(for: productDict.values)
      if(spProducts.count < productDict.count) {
        let logger = Logger()
        let invalidIDs = spProducts.map { $0.id }
        logger.error("Store products are invalid, spIDs: \(invalidIDs, privacy: .public)")
        return
      }
    } catch {
      let logger = Logger()
      logger.error("Error retrieving store products: \(error.localizedDescription)")
      print("")
    }
  }

  func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
    switch result {
    case .unverified:
      throw StoreError.failedVerification

    case .verified(let transaction):
      return transaction
    }
  }

  func updateCustomerProductStatus(intializing: Bool = false) async {
    var entitledIDs = Set<String>()
    for await result in Transaction.currentEntitlements {
      do {
        let transaction = try checkVerified(result)
        entitledIDs.insert(transaction.productID)
      } catch {
        let logger = Logger()
        logger.error("Product failed validation, product ID: \(result.unsafePayloadValue.id)")
      }
    }

    // Ensure we have Product objects for all entitled IDs
    let knownIDs = Set(spProducts.map(\.id))
    let missingIDs = entitledIDs.subtracting(knownIDs)

    if(!missingIDs.isEmpty) {
      do {
        let fetched = try await Product.products(for: missingIDs)

        // Merge fetched products into spProducts without duplicates
        let fetchedIDs = Set(fetched.map(\.id))
        let existingWithoutFetched = spProducts.filter { !fetchedIDs.contains($0.id) }
        spProducts = existingWithoutFetched + fetched
      } catch {
        let logger = Logger()
        logger.error("Failed to fetch missing products for entitlements: \(error.localizedDescription)")
      }
    }

    let previousIDs      = Set(self.purchasedProducts.map(\.id))
    let currentProducts  = spProducts.filter { entitledIDs.contains($0.id) }
    let currentIDs       = Set(currentProducts.map(\.id))
    let newlyPurchased   = currentIDs.subtracting(previousIDs)
    let productPurchased = !intializing && !newlyPurchased.isEmpty

    // This stuff just doesn't work.
    // Hours I've spent trying to make it work.
    // Something's wrong in XCode's payment simualator,
    // or some permission is missing or something bizarre.
    // Maybe Claude is the last chance hotel, if you decide to pay for it
    self.purchasedProducts = currentProducts
    self.plViewPurchased = entitledIDs.contains(plvProductID)
    self.lViewPurchased  = entitledIDs.contains(lvProductID)
    self.tViewPurchased  = entitledIDs.contains(tvProductID)
    self.purchaseMade    = productPurchased
  }

  func purchaseProduct(_ product: Product) async throws -> Transaction? {
    let result = try await product.purchase()

    switch result {
    case .success(let verificationResult):
      let transaction = try checkVerified(verificationResult)
      await updateCustomerProductStatus()

      await transaction.finish()
      return transaction

    case .pending:
      return nil

    case .userCancelled:
      return nil

    default:
      return nil
    }
  }

  func productFromID(_ productID: String) -> Product? {
    return spProducts.first { product in return (product.id == productID) }
  }

  func isPurchased(_ product: Product?) -> Bool {
    guard let product else { return false }
    return purchasedProducts.contains(product)
  }

  func isPurchased(_ productID: String) -> Bool {
    let product = self.productFromID(productID)
    return isPurchased(product)
  }

  func listenForTransactions() -> Task<Void, Never> {
    Task.detached(priority: .background) { [weak self] in
      guard let self else { return }
      for await result in Transaction.updates {
        do {
          let transaction = try await self.checkVerified(result)

          await transaction.finish()
          await self.updateCustomerProductStatus()
        } catch {
          print("Transaction failed verification")
        }
      }

      print("Startup listener exit.")
    }
  }

  func sync() {
    Task {
      try? await AppStore.sync()
      Task { @MainActor in
        self.canMakePayments = AppStore.canMakePayments
      }
    }
  }

  func openInAppHelp() {
    if #available(macOS 13.0, *) {
      inAppHelpTriggered = true
    } else {
      let locBookName = Bundle.main.object(forInfoDictionaryKey: "CFBundleHelpBookName") as! NSHelpManager.BookName?
      NSHelpManager.shared.openHelpAnchor("SP_INAPP",  inBook: locBookName)
    }
  }
}

