//
//  DepthControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 03/11/2026.
//

import SwiftUI

struct DepthControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection

  var body: some View {
    HStack(spacing: 4) {
      let homeImage = "house.fill"
      Text("      ").font(.title2)
        .background(Image(systemName: homeImage).resizable().aspectRatio(contentMode: .fit), alignment: .leading)
        .onTapGesture { model.clearGenre() }

      if(playerSelection.browserHome()) {
        Text("All music")
          .lineLimit(1)
          .font(.headline)
          .onTapGesture() { model.playAll() }
      } else {
        Text(playerSelection.genre)
          .lineLimit(1)
          .font(.headline)
          .onTapGesture() { model.genreClicked() }
          .foregroundStyle(playerSelection.canClickGenre() ? Color.primary : Color.gray)
          .disabled(!playerSelection.canClickGenre()) // TODO: Yes, unless click would result in a play (and there's nothing to play: artist list is empty, album list is empty or all albums are empty)

        if(!playerSelection.artist.isEmpty) {
          Text("/").font(.headline)

          Text(playerSelection.artist)
            .lineLimit(1)
            .font(.headline)
            .onTapGesture() { model.artistClicked() }
            .foregroundStyle(playerSelection.canClickArtist() ? Color.primary : Color.gray)
            .disabled(!playerSelection.canClickArtist()) // TODO: Yes, unless click would result in a play (and there's nothing to play: album list is empty or all albums are empty)
        }

        if(!playerSelection.album.isEmpty) {
          Text("/").font(.headline)

          Text(playerSelection.album)
            .lineLimit(1)
            .font(.headline)
            .onTapGesture() { model.playAll() }
            .foregroundStyle(playerSelection.canPlayAlbum() ? Color.primary : Color.gray)
            .disabled(!playerSelection.canPlayAlbum())
        }
      }
    }
  }
}
