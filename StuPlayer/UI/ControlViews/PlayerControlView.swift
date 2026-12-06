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
        switch(playerSelection.shuffleTracks) {
        case false:
          Text("Order: from m3u").frame(width: 110).padding(.horizontal, 10).padding(.vertical, 2)
        case true:
          Text("Order: random").frame(width: 110).padding(.horizontal, 10).padding(.vertical, 2)
        }
      }
      
      Spacer().frame(width: 20)
      
      Button(action: model.toggleRepeat) {
        switch(playerSelection.repeatTracks) {
        case RepeatState.None:
          Text("Repeat: none").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
          
        case RepeatState.Track:
          Text("Repeat: track").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
          
        case RepeatState.All:
          Text("Repeat: all").frame(width: 90).padding(.horizontal, 10).padding(.vertical, 2)
        }
      }

      Spacer().frame(width: 20)

      Button(action: model.reshuffleAll) {
        Text("Reshuffle").frame(width: 80).padding(.horizontal, 10).padding(.vertical, 2)
      }.disabled((playerSelection.playbackState == .stopped) || !playerSelection.shuffleTracks)
    }
  }
}
