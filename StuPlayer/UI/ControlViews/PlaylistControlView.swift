//
//  PlaylistControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 11/10/2026.
//

import SwiftUI

struct PlaylistControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  var viewFocus: FocusState<ViewFocus?>.Binding

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      SearchControlView(model: model, playerSelection: playerSelection, viewFocus: viewFocus)
      PlayerControlView(model: model, playerSelection: playerSelection)
    }
  }
}
