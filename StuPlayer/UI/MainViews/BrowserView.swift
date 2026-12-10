//
//  BrowserView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 06/10/2026.
//

import SwiftUI

struct BrowserView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection

  var viewFocus: FocusState<ViewFocus?>.Binding
  let textHeight: CGFloat

  var body : some View {
    VStack(alignment: .leading) {
      BrowserControlView(model: model, playerSelection: playerSelection, viewFocus: viewFocus)
      Spacer().frame(height: 10)

      HStack(alignment: .top,  spacing: 0) {
        Text("         ")

        let browserFocus = (viewFocus.wrappedValue == .BrowserScrollView)
        BrowserScrollView(model: model, playerSelection: playerSelection, hasFocus: browserFocus, textHeight: textHeight)
          .frame(minWidth: 172, maxWidth: .infinity, minHeight: 120, maxHeight: .infinity)
      }
    }
  }
}
