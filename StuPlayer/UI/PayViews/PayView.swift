//
//  PayView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 11/10/2026.
//

import SwiftUI
import StoreKit

protocol PayView: View { }
extension PayView {
  @MainActor func purchaseProduct(_ skManager: SKManager, _ productID: String) {
    let product = skManager.productFromID(productID)
    guard let product else { print("Error product is nil"); return }

    Task {
      let displayName = product.displayName

      do {
        let transaction = try await skManager.purchaseProduct(product)
        if(transaction == nil) { print("Purchase of " + displayName + ": no result (transaction cancelled?)"); return }

        print(displayName + " purchased: " + (transaction?.debugDescription ?? "No debug info"))
      } catch {
        print("Error making purchase of " + displayName + ": " + error.localizedDescription)
        return
      }
    }
  }
}
