//
//  NothingPlayingView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 13/04/2025.
//

import SwiftUI

struct NothingPlayingView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection

  var body : some View {
    VStack(alignment: .leading) {
      HStack {
        Text("Playing: ").frame(width: 142, alignment: .leading)

        // Needed to keep the height of the HStack the same
        Slider(value: $playerSelection.trackPos, in: 0...1).frame(width: 230, alignment: .leading)
          .padding(.vertical, 6).padding(.horizontal, 9).hidden()
        Spacer().frame(width: 15).hidden()
        Text(playerSelection.trackPosStr).monospacedDigit().frame(width: 42, alignment: .trailing).hidden()
      }

      HStack {
        VStack(alignment: .leading, spacing: 0) {
          Text("Album playlist:").padding(.vertical, 2)
          Text(" ").padding(.vertical, 2)
        }

        Spacer().frame(width: 20)

        VStack(alignment: .leading, spacing: 0) {
          Text("Track:").padding(.vertical, 2)
          Text(" ").padding(.vertical, 2)
        }

        Spacer()
      }

      Spacer().frame(height: 15)

      HStack {
        Button(action: model.playAll) {
          switch(playerSelection.playbackState) {
          case .stopped:
            Label("Resume", systemImage: "play.fill").labelStyle(.iconOnly).scaleEffect(1.25)
              .frame(width: 50, height: 24)

          case .playing:
            Label("Pause", systemImage: "pause.fill").labelStyle(.iconOnly).scaleEffect(1.25)
              .frame(width: 50, height: 24)

          case .paused:
            Label("Resume", systemImage: "play.fill").labelStyle(.iconOnly).scaleEffect(1.25)
              .frame(width: 50, height: 24)

          @unknown default:
            Text("??????").frame(width: 50).padding(.horizontal, 10).padding(.vertical, 2)
          }
        }.disabled(playerSelection.playbackState != .stopped)

        Spacer().frame(width: 16)

        Button(action: model.stopAll) {
          Label("Stop", systemImage: "stop.fill").labelStyle(.iconOnly).scaleEffect(1.25)
            .frame(width: 50, height: 24)
        }.disabled(true)

        Spacer().frame(width: 17)

        Button(action: model.playPreviousTrack) {
          Label("Previous", systemImage: "chevron.backward").labelStyle(.iconOnly).scaleEffect(1.25)
            .frame(width: 50, height: 24)
        }.disabled(true)

        Spacer().frame(width: 16)

        Button(action: model.playNextTrack) {
          Label("Next", systemImage: "chevron.forward").labelStyle(.iconOnly).scaleEffect(1.25)
            .frame(width: 50, height: 24)
        }.disabled(true)

        Spacer().frame(width: 16)

        Button(action: model.restartAll) {
          Label("Restart", systemImage: "chevron.backward.2").labelStyle(.iconOnly).scaleEffect(1.25)
            .frame(width: 50, height: 24)
        }.disabled(true)
      }
    }
  }
}
