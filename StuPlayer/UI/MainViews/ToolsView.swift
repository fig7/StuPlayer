//
//  ToolsView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 28/03/2025.
//

import SwiftUI
import Carbon.HIToolbox

struct ToolsView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  @FocusState.Binding var focusState: ViewFocus?

  // TODO: Remove once keyboard handling is done properly
  @Binding var lyricsEdit: Bool

  @State private var loopStartHover = false
  @State private var loopEndHover   = false

  var body : some View {
    VStack(alignment: .leading, spacing: 15.0) {
      HStack {
        // TODO Hacked colors, fix if poss.
        let isFocused = (focusState == .ToolsView)
        let strokeCol: Color   = isFocused ? Color(red: 0.227, green: 0.412, blue: 0.573) : .gray
        let strokeOpa: CGFloat = isFocused ? 1.0 : 0.1
        let strokeWth: CGFloat = isFocused ? 4 : 1

        Toggle("Set playback rate", isOn: $playerSelection.adjustRate).toggleStyle(.checkbox)
          .frame(width: 140, alignment: .leading)

        Slider(value: $playerSelection.trackRate, in: 0.5...2.0)
          .frame(width:170, alignment:.leading)
          .focusable(trackPlaying())
          .focused($focusState, equals: .ToolsView)
          .focusEffectDisabled()
          .padding(.vertical, 6).padding(.horizontal, 9)
          .overlay(RoundedRectangle(cornerRadius: 7).stroke(strokeCol, lineWidth: strokeWth).opacity(strokeOpa))

        Text("\(playerSelection.trackRate, specifier: "%.2f")").monospacedDigit()
          .frame(width: 42, alignment: .trailing).padding(.horizontal, 6)
      }

      HStack(spacing: 20) {
        Toggle("Loop for Luke™", isOn: $playerSelection.loopTrack).toggleStyle(.checkbox)
          .frame(width: 125, alignment: .leading)
          .disabled(playerSelection.loopTrackDisabled)

        Button(action: model.setLoopStart) { Text("Loop start:")
          .frame(width: 75).padding(.horizontal, 10).padding(.vertical, 2) }
          .disabled(playerSelection.loopStartDisabled || !trackPlaying())

        Text("\(playerSelection.loopStart)").monospacedDigit()
          .frame(width: 108, alignment: .trailing)
          .onHover { hovering in
            loopStartHover = hovering
          }
          .onTapGesture {
            if(!playerSelection.loopTrackDisabled) { model.seekToLoopStart() }
          }
      }

      HStack(spacing: 20) {
        Toggle("Loop for Luke™", isOn: $playerSelection.loopTrack).toggleStyle(.checkbox)
          .frame(width: 125, alignment: .leading)
          .disabled(playerSelection.loopTrackDisabled).hidden()

        Button(action: model.setLoopEnd) {
          Text("Loop end:").frame(width: 75).padding(.horizontal, 10).padding(.vertical, 2)
        }
          .disabled(playerSelection.loopEndDisabled || !trackPlaying())

        Text("\(playerSelection.loopEnd)").monospacedDigit()
          .frame(width: 108, alignment: .trailing)
          .onHover { hovering in
            loopEndHover = hovering
          }
      }
    }
    .onAppear() {
      handleKeyEvents()
      handleWheelEvents()
    }
  }

  // TODO: Have a StuPlayerView base class with model and player selection and functions
  func trackPlaying() -> Bool { return (playerSelection.playPosition > 0) }

  func handleKeyEvents() {
    NSEvent.addLocalMonitorForEvents(matching: .keyDown) { aEvent -> NSEvent? in
      if(focusState != .ToolsView) { return aEvent }
      if(lyricsEdit) { return aEvent }

      let keyCode = Int(aEvent.keyCode)
      switch(keyCode) {

      case kVK_Space:
        model.togglePause()
        return nil

      case kVK_UpArrow:
        playerSelection.adjustRate.toggle()
        return nil

      case kVK_DownArrow:
        playerSelection.loopTrack.toggle()
        return nil

      case kVK_ANSI_LeftBracket:
        if(playerSelection.loopStartDisabled) { return nil }

        model.setLoopStart()
        return nil

      case kVK_ANSI_RightBracket:
        if(playerSelection.loopEndDisabled) { return nil }

        model.setLoopEnd()
        return nil

      default:
        break
      }

      return aEvent
    }
  }

  func handleWheelEvents() {
    NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { event in
      if(playerSelection.loopTrackDisabled) { return event }

      if(loopStartHover) {
        model.adjustLoopStart(event.scrollingDeltaY)
      }

      if(loopEndHover) {
        model.adjustLoopEnd(event.scrollingDeltaY)
      }

      return event
    }
  }
}
