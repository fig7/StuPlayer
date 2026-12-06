//
//  BrowserControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 16/10/2026.
//

import SwiftUI

struct BrowserControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  var viewFocus: FocusState<ViewFocus?>.Binding

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      FilterControlView(model: model, playerSelection: playerSelection, viewFocus: viewFocus)
      DepthControlView(model: model, playerSelection: playerSelection)
    }
  }
}
