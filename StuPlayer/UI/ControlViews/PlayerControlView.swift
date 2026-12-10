//
//  PlayerSetupView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 16/10/2026.
//

import SwiftUI

struct PlayerControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection

  var body: some View {
    HStack {
      Button(action: model.toggleShuffle) {
        switch(playerSelection.orderTracks) {
        case .M3U:
          Text("Order: from m3u").frame(width: 110).padding(.horizontal, 10).padding(.vertical, 2)
        case .Random:
          Text("Order: random").frame(width: 110).padding(.horizontal, 10).padding(.vertical, 2)
        }
      }
      
      Spacer().frame(width: 20)
      
      Button(action: model.toggleRepeat) {
        switch(playerSelection.repeatTracks) {
        case RepeatMode.None:
          Text("Repeat: none").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
          
        case RepeatMode.Track:
          Text("Repeat: track").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
          
        case RepeatMode.All:
          Text("Repeat: all").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
        }
      }

      Spacer().frame(width: 20)

      Button(action: model.reshuffleAll) {
        Text("Reshuffle").frame(width: 80).padding(.horizontal, 10).padding(.vertical, 2)
      }.disabled(!trackPlaying() || (playerSelection.orderTracks == .M3U))
    }
  }

  func trackPlaying() -> Bool { return (playerSelection.playPosition > 0) }
}
