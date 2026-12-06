//
//  SettingsEditor.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 06/12/2026.
//

import Foundation

class SettingsEditor : ObservableObject {
  @Published var settingsEdit = false

  @Published var lyricsTrack: URL? = nil
  @Published var lyricsContent = ""
  @Published var lyricsText    = ""

  func editSettings() {
    /* guard let trackURL else { return }

    let splURL = trackURL.deletingPathExtension().appendingPathExtension("spl")
    let lyricsData = NSData(contentsOf: splURL)

    lyricsTrack   = trackURL
    lyricsContent = (lyricsData != nil) ? String(decoding: lyricsData!, as: UTF8.self) : ""

    lyricsText = lyricsContent */
    settingsEdit = true
  }
}
