//
//  LyricsPayView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 12/10/2026.
//

import SwiftUI
import StoreKit

struct LyricsPayView : PayView {
  let model: PlayerDataModel
  @ObservedObject var skManager: SKManager
  
  @Binding var lvProduct: Product?
  
  var body: some View {
    VStack() {
      VStack() {
        Text("Lyrics View").font(.headline)
        Spacer().frame(height: 5)
        
        Text("The lyrics view displays information about the current track and the lyrics for the track (if available). Lyrics can be added manually or downloaded from lyrics.ovh. In both cases, timestamps for each line can be added afterwards (although currently this has to be done manually).")
      }.frame(width: 632)
      
      Spacer().frame(height: 25)
      
      HStack(spacing: 30) {
        Button(action: purchaseLV) { (lvProduct == nil) ? Text("Purchase") : Text("Purchase " + lvProduct!.displayPrice) }
          .disabled(lvProduct == nil)
          .onChange(of: skManager.spProducts) {
            Task { lvProduct = skManager.productFromID(lvProductID) }
          }
        
        Button(action: skManager.openInAppHelp) { Text("More information") }
        Button(action: model.dismissLVPurchase) { Text("Dismiss") }
      }
    }
  }

  func purchaseLV() { purchaseProduct(skManager, lvProductID) }
}
