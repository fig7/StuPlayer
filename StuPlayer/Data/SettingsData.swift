//
//  SettingsData.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 10/12/2026.
//

enum DataFrom    { case Folders, Metadata }
enum FilterMode  { case Artist, Album, Track }
enum OrderMode   { case M3U, Random }
enum RepeatMode  { case None, Track, All }
enum LyricsMode  { case Navigate, Update }

struct SettingsData: Codable {
  var dataFrom = DataFrom.Folders

  var filterMode = FilterMode.Artist
  var filterString = ""

  var orderTracks = OrderMode.M3U
  var repeatTracks  = RepeatMode.None

  var lyricsMode = LyricsMode.Navigate

  var countdownMode = CountDownMode.Elapsed
  var trackRate = 1.0
}


