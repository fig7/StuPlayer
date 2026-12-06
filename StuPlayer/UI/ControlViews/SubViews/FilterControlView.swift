//
//  FilterControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 03/11/2026.
//

import SwiftUI

struct FilterControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  var viewFocus: FocusState<ViewFocus?>.Binding
  
  var body: some View {
    HStack {
      let filterImage = "line.3.horizontal.decrease"
      Text("      ").font(.title2)
        .background(Image(systemName: filterImage).resizable().aspectRatio(contentMode: .fit), alignment: .leading)

      Button(action: playerSelection.toggleFilterMode) {
        switch(playerSelection.filterMode) {
        case FilterMode.Artist:
          Text("Artist").frame(width: 40).padding(.horizontal, 10).padding(.vertical, 2)
          
        case FilterMode.Album:
          Text("Album").frame(width: 40).padding(.horizontal, 10).padding(.vertical, 2)
          
        case FilterMode.Track:
          Text("Track").frame(width: 40).padding(.horizontal, 10).padding(.vertical, 2)
        }
      }
      
      Spacer().frame(width: 10)
      
      let filterPrompt = switch(playerSelection.filterMode) {
      case FilterMode.Artist:
        "artist"
        
      case FilterMode.Album:
        "album"
        
      case FilterMode.Track:
        "track"
      }
      
      TextField(filterPrompt, text: $playerSelection.filterString).frame(width: 120)
        .autocorrectionDisabled()
        .textSelection(.disabled)
        .textFieldStyle(.roundedBorder)
        .focused(viewFocus, equals: .BrowserScrollView)
      
      Spacer().frame(width: 10)
      
      Button(action: { playerSelection.clearFilter(resetMode: false) }) {
        Text("✖")
      }
    }
  }
}
