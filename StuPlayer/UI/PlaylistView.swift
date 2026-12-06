//
//  PlaylistView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 10/01/2025.
//

import SwiftUI

struct PlaylistView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  var viewFocus: FocusState<ViewFocus?>.Binding

  let textHeight: CGFloat
  let viewHeight: CGFloat

  var body : some View {
    VStack(alignment: .leading) {
      PlaylistControlView(model: model, playerSelection: playerSelection, viewFocus: viewFocus)

      let hasFocus = (viewFocus.wrappedValue == .PlaylistView)
      PlaylistScrollView(model: model, playerSelection: playerSelection, hasFocus: hasFocus, textHeight: textHeight, viewHeight: viewHeight)
    }
  }
}
