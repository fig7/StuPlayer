//
//  PlaylistPayView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 11/10/2026.
//

import SwiftUI
import StoreKit

struct PlaylistPayView : PayView {
  let model: PlayerDataModel
  @ObservedObject var skManager: SKManager

  @Binding var plvProduct: Product?

  var body: some View {
    VStack {
      VStack {
        Text("Playlist View").font(.headline)
        Spacer().frame(height: 5)

        Text("The playlist view displays a list of the currently queued tracks. You can use it to see the tracks that have been played and which tracks will be playing next. You can also use it to select another track from the playlist (without changing the playlist).")
      }.padding(.horizontal, 12)
      
      Spacer().frame(height: 25)
      
      HStack(spacing: 30) {
        Button(action: purchasePLV) { (plvProduct == nil) ? Text("Purchase") : Text("Purchase " + plvProduct!.displayPrice) }
          .disabled(plvProduct == nil)
          .onChange(of: skManager.spProducts) {
            Task { plvProduct = skManager.productFromID(plvProductID) }
          }
        
        Button(action: skManager.openInAppHelp)  { Text("More information") }
        Button(action: model.dismissPLVPurchase) { Text("Dismiss") }
      }
    }
  }

  func purchasePLV() { purchaseProduct(skManager, plvProductID) }
}
