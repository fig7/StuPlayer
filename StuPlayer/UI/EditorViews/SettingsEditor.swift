//
//  SettingsEditor.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 06/12/2026.
//

import Foundation

class SettingsEditor : ObservableObject {
  @Published var settingsEdit = false

  @Published var dataFrom = DataFrom.Folders

  @Published var filterMode = FilterMode.Artist
  @Published var filterString = ""

  @Published var orderTracks = OrderMode.M3U
  @Published var repeatTracks  = RepeatMode.None

  @Published var lyricsMode = LyricsMode.Navigate

  @Published var countdownMode = CountDownMode.Elapsed
  @Published var trackRate = 1.0

  func editSettings(_ settingsData: SettingsData) {
    /* guard let trackURL else { return }

    let splURL = trackURL.deletingPathExtension().appendingPathExtension("spl")
    let lyricsData = NSData(contentsOf: splURL)

    lyricsTrack   = trackURL
    lyricsContent = (lyricsData != nil) ? String(decoding: lyricsData!, as: UTF8.self) : ""

    lyricsText = lyricsContent */
    settingsEdit = true
  }
}
