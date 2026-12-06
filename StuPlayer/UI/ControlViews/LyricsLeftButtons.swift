//
//  LyricsButtons.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 13/04/2025.
//

import SwiftUI

struct LyricsLeftButtons : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  @FocusState.Binding var focusState: ViewFocus?

  @ObservedObject var lyricsEditor: LyricsEditor

  var body : some View {
    HStack(spacing: 20) {
      Button(action: model.fetchLyrics) {
        Text("Fetch from lyrics.ovh").frame(width: 140).padding(.horizontal, 10).padding(.vertical, 2)
      }.disabled(!trackPlaying() || !playerSelection.playingLyrics.isEmpty)

      // Dummy text field to hold focus
      TextField("", text: $playerSelection.dummyString).frame(width: 0)
       .autocorrectionDisabled(/*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
       .textSelection(.disabled)
       .focused($focusState, equals: .LyricsInfoView)
       .focusable(trackPlaying())
       .opacity(0.0)
    }.frame(minWidth: 150, maxWidth: .infinity, alignment: .leading)
  }

  // TODO: Have a StuPlayerView base class with model and player selection and functions
  func trackPlaying() -> Bool { return (playerSelection.playPosition > 0) }
}
