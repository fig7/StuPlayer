//
//  SearchControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 03/11/2026.
//

import SwiftUI

struct SearchControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  var viewFocus: FocusState<ViewFocus?>.Binding

  var body: some View {
    HStack {
      Text("      ").font(.title2)
        .background(Image(systemName: "magnifyingglass").resizable().aspectRatio(contentMode: .fit),
                    alignment: .leading)

      Spacer().frame(width: 10)

      TextField("track", text: $playerSelection.searchString).frame(width: 120)
        .disabled(!trackPlaying())
        .autocorrectionDisabled(/*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
        .textSelection(.disabled)
        .textFieldStyle(.roundedBorder)
        .focused(viewFocus, equals: .PlaylistView)

      Spacer().frame(width: 10)

      Button(action: { _ = playerSelection.searchPrev() }) {
        Text("▲")
      }.disabled(!playerSelection.searchUpAllowed)

      Button(action: { _ = playerSelection.searchNext() }) {
        Text("▼")
      }.disabled(!playerSelection.searchDownAllowed)

      Button(action: playerSelection.clearSearch) {
        Text("✖")
      }
    }
  }

  func trackPlaying() -> Bool { return (playerSelection.playPosition > 0) }
}
