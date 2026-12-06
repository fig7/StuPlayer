//
//  ToolsPayView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 11/10/2026.
//

import SwiftUI
import StoreKit

struct ToolsPayView : PayView {
  let model: PlayerDataModel
  @ObservedObject var skManager: SKManager

  @Binding var tvProduct: Product?

  var body: some View {
    VStack {
      VStack {
        Text("Tools View").font(.headline)
        Spacer().frame(height: 5)

        Text("The tools view provides tools for adjusting playback. Currently, it is possible to adjust the playback rate and loop part of a track.")
      }.padding(.horizontal, 12)

      Spacer().frame(height: 25)

      HStack(spacing: 30) {
        Button(action: purchaseTV) { (tvProduct == nil) ? Text("Purchase") : Text("Purchase " + tvProduct!.displayPrice) }
          .disabled(tvProduct == nil)
          .onChange(of: skManager.spProducts) {
            Task { tvProduct = skManager.productFromID(tvProductID) }
          }

        Button(action: skManager.openInAppHelp)  { Text("More information") }
        Button(action: model.dismissTVPurchase) { Text("Dismiss") }
      }
    }
  }

  func purchaseTV() { purchaseProduct(skManager, tvProductID) }
}
