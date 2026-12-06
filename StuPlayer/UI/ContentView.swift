//
//  ContentView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 04/03/2024.
//

import SwiftUI
import StoreKit
import Carbon.HIToolbox
import SFBAudioEngine

struct ContentView: View {
  @Environment(\.appearsActive) var controlActiveState

  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  @ObservedObject var skManager: SKManager
  @ObservedObject var lyricsEditor: LyricsEditor
  @ObservedObject var settingsEditor: SettingsEditor
  @ObservedObject var playerAlert: PlayerAlert

  @State private var textWidth        = CGFloat(0.0)
  @State private var textHeight       = CGFloat(0.0)
  @State private var viewHeight       = CGFloat(0.0)
  @State private var viewHeight2      = CGFloat(0.0)

  @FocusState private var viewFocus: ViewFocus?

  @State private var plvProduct: Product? = nil
  @State private var lvProduct: Product?  = nil
  @State private var tvProduct: Product?  = nil

  var body: some View {
    VStack(alignment: .leading) {
      FolderControlView(model: model, playerSelection: playerSelection,
                        settingsEditor: settingsEditor, textWidth: $textWidth, textHeight: $textHeight)
      Spacer().frame(height: 30)

      if(!playlistViewPurchased()) {
        PlayerControlView(model: model, playerSelection: playerSelection)
        Spacer().frame(height: 20)
      }

      VStack(alignment: .leading, spacing: 0) {
        HStack(spacing: 15) {
          let browserFocus = (viewFocus == .BrowserScrollView)
          let highlighted  = (browserFocus && controlActiveState)
          let strokeCol: Color     = highlighted ? .blue : .gray
          let strokeWidth: CGFloat = highlighted ? 5 : 2
          BrowserView(model: model, playerSelection: playerSelection, viewFocus: $viewFocus, textHeight: textHeight)
            .background() {
              GeometryReader { proxy in
                Color.clear
                  .onAppear {
                    viewHeight = proxy.size.height
                  }
                  .onChange(of: proxy.size.height) { prev, height in
                    viewHeight = height
                  }
              }
            }
            .padding(10)
            .contentShape(Rectangle())
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(strokeCol, lineWidth: strokeWidth).opacity(0.6))
            .onTapGesture() { viewFocus = .BrowserScrollView }
            .onChange(of: trackPlaying() ) { prev, trackPlaying in
              if(!trackPlaying) { viewFocus = .BrowserScrollView }
            }

          let plViewDismissed = playerSelection.dismissedViews.plView || !skManager.canMakePayments
          if(!plViewDismissed && !playlistViewPurchased()) {
            PlaylistPayView(model: model, skManager: skManager, plvProduct: $plvProduct)
              .frame(minWidth: 172, maxWidth: .infinity)
              .frame(height: viewHeight)
              .padding(10)
              .contentShape(Rectangle())
              .overlay(RoundedRectangle(cornerRadius: 8).stroke(.gray, lineWidth: 5).opacity(0.6))
          }

          if(playlistViewPurchased()) {
            let playingFocus = (viewFocus == .PlaylistView)
            let highlighted  = (playingFocus && controlActiveState)
            let strokeCol: Color     = highlighted ? .blue : .gray
            let strokeWidth: CGFloat = highlighted ? 5 : 2
            PlaylistView(model: model, playerSelection: playerSelection,
                         viewFocus: $viewFocus, textHeight: textHeight, viewHeight: viewHeight)
              .frame(minWidth: 172, maxWidth: .infinity)
              .frame(height: viewHeight)
              .padding(10)
              .contentShape(Rectangle())
              .overlay(RoundedRectangle(cornerRadius: 8).stroke(strokeCol, lineWidth: strokeWidth).opacity(0.6))
              .onTapGesture() { if (trackPlaying()) { viewFocus = .PlaylistView } }
          }
        }

        Spacer().frame(height: 20)

        let lViewDismissed = playerSelection.dismissedViews.lView || !skManager.canMakePayments
        if(!lViewDismissed && !skManager.lViewPurchased) {
          LyricsPayView(model: model, skManager: skManager, lvProduct: $lvProduct)
            .frame(minWidth: 632, maxWidth: .infinity, minHeight: 136).padding(.horizontal, 7)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.gray, lineWidth: 5).opacity(0.6))
        }

        if(lyricsViewPurchased()) {
          Spacer().frame(height: 15)

          VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 20) {
              LyricsLeftButtons(model: model, playerSelection: playerSelection,
                                focusState: $viewFocus, lyricsEditor: lyricsEditor)
              LyricsRightButtons(model: model,playerSelection: playerSelection,
                                 focusState: $viewFocus, lyricsEditor: lyricsEditor)
            }

            HStack(spacing: 15) {
              let lyricsInfoFocus = (viewFocus == .LyricsInfoView)
              let liHighlighted   = (lyricsInfoFocus && controlActiveState)
              let liStrkCol: Color     = liHighlighted ? .blue : .gray
              let liStrkWidth: CGFloat = liHighlighted ? 5 : 2
              LyricsInfoView(model: model, playerSelection: playerSelection,
                             hasFocus: lyricsInfoFocus, textHeight: textHeight, viewHeight: viewHeight)
                .frame(minWidth: 172, maxWidth: .infinity, minHeight: 130).padding(7)
                .contentShape(Rectangle())
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(liStrkCol, lineWidth: liStrkWidth).opacity(0.6))
                .onTapGesture() { if (trackPlaying()) { viewFocus = .LyricsInfoView } }

              let lyricsFocus  = (viewFocus == .LyricsScrollView)
              let lHighlighted = (lyricsFocus && controlActiveState)
              let lStrkCol: Color     = lHighlighted ? .blue : .gray
              let lStrkWidth: CGFloat = lHighlighted ? 5 : 2
              LyricsScrollView(model: model, playerSelection: playerSelection, lyricsEditor: lyricsEditor,
                               hasFocus: lyricsFocus, textHeight: textHeight, viewHeight: viewHeight)
                .frame(minWidth: 172, maxWidth: .infinity, minHeight: 130)
                .padding(7)
                .contentShape(Rectangle())
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(lStrkCol, lineWidth: lStrkWidth).opacity(0.6))
                .onTapGesture() { if (trackPlaying()) { viewFocus = .LyricsScrollView } }
            }
          }
        }

        Spacer().frame(height: 30)

        HStack(spacing: 15) {
          if(trackPlaying()) {
            let currentFocus = (viewFocus == .CurrentPlayingView)
            let highlighted  =  (currentFocus && controlActiveState)
            let strokeCol: Color     = highlighted ? .blue : .gray
            let strokeWidth: CGFloat = highlighted ? 5 : 2
            CurrentPlayingView(model: model, playerSelection: playerSelection,
                               focusState: $viewFocus, textWidth: textWidth, tViewPurchased: skManager.tViewPurchased,
                               lyricsEdit: $lyricsEditor.lyricsEdit)
              .padding(10)
              .contentShape(Rectangle())
              .background(RoundedRectangle(cornerRadius: 8).stroke(strokeCol, lineWidth: strokeWidth).opacity(0.6))
              .onTapGesture() { viewFocus = .CurrentPlayingView }
          } else {
            NothingPlayingView(model: model, playerSelection: playerSelection)
              .background() {
                GeometryReader { proxy in
                  Color.clear
                    .onAppear {
                      viewHeight2 = proxy.size.height
                    }
                    .onChange(of: proxy.size.height) { prev, height in
                      viewHeight2 = height
                    }
                }
              }
              .padding(10)
              .overlay(RoundedRectangle(cornerRadius: 8).stroke(.gray, lineWidth: 2).opacity(0.6))
          }

          let tViewDismissed = playerSelection.dismissedViews.tView || !skManager.canMakePayments
          if(!tViewDismissed && !skManager.tViewPurchased) {
            ToolsPayView(model: model, skManager: skManager, tvProduct: $tvProduct)
              .frame(minWidth: 172, maxWidth: .infinity)
              .frame(height: viewHeight2)
              .padding(10)
              .contentShape(Rectangle())
              .overlay(RoundedRectangle(cornerRadius: 8).stroke(.gray, lineWidth: 5).opacity(0.6))
          }

          if(toolsViewPurchased()) {
            let currentFocus = (viewFocus == .ToolsView)
            let highlighted  =  (currentFocus && controlActiveState)
            let strokeCol: Color     = highlighted ? .blue : .gray
            let strokeWidth: CGFloat = highlighted ? 5 : 2
            ToolsView(model: model, playerSelection: playerSelection,
                      focusState: $viewFocus, lyricsEdit: $lyricsEditor.lyricsEdit)
              .frame(height: viewHeight2)
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(10)
              .contentShape(Rectangle())
              .overlay(RoundedRectangle(cornerRadius: 8).stroke(strokeCol, lineWidth: strokeWidth).opacity(0.6))
              .onTapGesture() { if(trackPlaying()) { viewFocus = .ToolsView } }
          }
        }

        Spacer().frame(height: 10)
      }
    }
    .padding()
    .frame(minWidth: 960, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity, alignment: .topLeading)
    .onAppear() {
      handleKeyEvents()
    }
    // .onChange(of: playerSelection.viewFocus, { old, new in viewFocus = new } )
    .alert(playerAlert.alertMessage, isPresented: $playerAlert.alertTriggered) { }
    .alert("Thank you for purchasing! If you change your mind, you can request a refund from the Purchases menu.",
           isPresented: $skManager.purchaseMade) { }
  }

  func trackPlaying() -> Bool { return (playerSelection.playPosition > 0) }
  func playlistViewPurchased() -> Bool { return skManager.plViewPurchased }
  func playlistViewAvailable() -> Bool { return trackPlaying() && playlistViewPurchased() }

  func lyricsViewPurchased() -> Bool { return skManager.lViewPurchased }
  func lyricsViewAvailable() -> Bool { return trackPlaying() && lyricsViewPurchased() }

  func toolsViewPurchased() -> Bool { return skManager.tViewPurchased }
  func toolsViewAvailable() -> Bool { return trackPlaying() && toolsViewPurchased() }

  /* func prevFocusView(_ currentView: ViewFocus) -> ViewFocus {
    switch(currentView) {
    case .BrowserScrollView:
      if(!trackPlaying())      { return .BrowserScrollView }
      if(toolsViewPurchased()) { return .ToolsView }
      return .CurrentPlayingView

    case .PlaylistView:
      return .BrowserScrollView

    case .LyricsInfoView:
      return (playlistViewPurchased()) ? .PlaylistView : .BrowserScrollView

    case .LyricsScrollView:
      return .LyricsInfoView

    case .CurrentPlayingView:
      if(lyricsViewPurchased())   { return .LyricsScrollView }
      if(playlistViewPurchased()) { return .PlaylistView }
      return .BrowserScrollView

    case .ToolsView:
      return .CurrentPlayingView
    }
  }

  func nextFocusView(_ currentView: ViewFocus) -> ViewFocus {
    switch(currentView) {
    case .BrowserScrollView:
      if(!trackPlaying())         { return .BrowserScrollView }
      if(playlistViewPurchased()) { return .PlaylistView }
      if(lyricsViewPurchased())   { return .LyricsInfoView }
      return .CurrentPlayingView

    case .PlaylistView:
      if(lyricsViewPurchased())   { return .LyricsInfoView }
      return .CurrentPlayingView

    case .LyricsInfoView:
      return .LyricsScrollView

    case .LyricsScrollView:
      return .CurrentPlayingView

    case .CurrentPlayingView:
      return toolsViewPurchased() ? .ToolsView : .BrowserScrollView

    case .ToolsView:
      return .BrowserScrollView
    }
  } */

  func handleKeyEvents() {
    print("Handle key events!!!!!")
    NSEvent.addLocalMonitorForEvents(matching: .keyDown) {
      aEvent -> NSEvent? in
      let keyCode = Int(aEvent.keyCode)
      if(keyCode == kVK_ANSI_KeypadEnter) {
        model.togglePause()
        return nil
      }

      // TODO: Why aren't we just using onKeyPress on the views?
      // TODO: Because it requires macOS 14, of course.
      // TODO: Add alerts and in-app purchase here, too.
      // TODO: Ditch macOS 12 and 13, soon!
      if(lyricsEditor.lyricsEdit) { return aEvent }

      // TODO: Move all these to the right handlers
      switch(keyCode) {
      case kVK_Escape:
        if(viewFocus == .BrowserScrollView) {
          // Clear popup first
          model.delayCancel()
          if(playerSelection.browserPopover != -1) {
            playerSelection.browserPopover = -1
            return nil
          }

          // Clear album next
          if(playerSelection.canClearAlbum()) {
            model.clearAlbum()
            return nil
          }

          // Then artist
          if(playerSelection.canClearArtist()) {
            model.clearArtist()
            return nil
          }

          // Then genre
          if(playerSelection.canClearGenre()) {
            model.clearGenre()
            return nil
          }

          // Then selection
          if(playerSelection.browserScrollPos != -1) {
            playerSelection.browserScrollPos = -1
            return nil
          }

          // Finally, filter
          playerSelection.clearFilter(resetMode: false)
          return nil
        } else if(viewFocus == .PlaylistView) {
          // Clear popup first
          model.delayCancel()
          if(playerSelection.playingPopover != -1) {
            playerSelection.playingPopover = -1
            return nil
          }

          // Clear search next
          if(!playerSelection.searchString.isEmpty) {
            playerSelection.clearSearch()
            return nil
          }

          // Finally, clear the selection
          playerSelection.playingScrollPos = -1
          return nil
        } else if(viewFocus == .LyricsInfoView) {
          // Clear popup first
          model.delayCancel()
          if(playerSelection.lyricsInfoPopover != -1) {
            playerSelection.lyricsInfoPopover = -1
            return nil
          }

          // Clear the selection
          playerSelection.lyricsInfoPos = -1
          return nil
        } else if(viewFocus == .LyricsScrollView) {
          // Clear the selection
          playerSelection.lyricsScrollPos = -1
          return nil
        }

      case kVK_Return:
        if((viewFocus == .BrowserScrollView)) {
          let itemIndex = playerSelection.browserScrollPos
          if((itemIndex < 0) && (playerSelection.browserItems.count > 0)) {
            playerSelection.browserScrollPos = 0
            return nil
          } else if(playerSelection.browserScrollPos < 0) { return nil }

          model.browserItemSelected(itemIndex: itemIndex, itemText: playerSelection.browserItems[itemIndex])
        } else if(viewFocus == .PlaylistView) {
          let itemIndex = playerSelection.playingScrollPos
          if(itemIndex < 0) {
            playerSelection.playingScrollPos = 0
            playerSelection.searchIndex      = 0
            return nil
          }

          model.playingItemSelected(itemIndex)
        } else if(viewFocus == .LyricsInfoView) {
          // No op
        } else if(viewFocus == .LyricsScrollView) {
          let itemIndex = playerSelection.lyricsScrollPos
          if(itemIndex < 0) {
            playerSelection.lyricsScrollPos = 0
            return nil
          }

          let updateAllowed = !lyricsEditor.lyricsEdit
          if(playerSelection.lyricsMode == .Navigate) { model.lyricsNavigateSelected(itemIndex) }
          else if(updateAllowed) { model.lyricsUpdateSelected(itemIndex) }
        }

        return nil

      case kVK_F1:
        model.toggleShuffle()
        return nil

      case kVK_F2:
        model.toggleRepeat()
        return nil

      case kVK_F3:
        model.playAll()
        return nil

      case kVK_F5:
        model.toggleFilter()
        return nil

      case kVK_ANSI_Grave:
        if((viewFocus == .BrowserScrollView)) {
          model.toggleBrowserPopup()
        } else if(viewFocus == .PlaylistView) {
          model.togglePlayingPopup()
        } else if(viewFocus == .LyricsInfoView) {
          model.toggleLyricsInfoPopup()
        }

        return nil

      default:
        break
      }

      /* Remove and put key handling back in, but
      do it explicitly when focus changes maybe (and always work based upon the playerSelection.viewFocus).
      Do not use self (only model and playerSelection) */
      /* But still why multiple calls? Need to avoid setting up multiple times, although that's not terrible */
      return aEvent
      /* guard let specialKey = aEvent.specialKey else { return aEvent }
      var nextViewFocus: ViewFocus
      switch(specialKey) {
      case .backTab:
        guard let viewFocus else { return nil }
        nextViewFocus = prevFocusView(viewFocus)

      case .tab:
        // guard let viewFocus else { return nil }
        nextViewFocus = nextFocusView(playerSelection.viewFocus)

      default:
        return aEvent
      }

      if(nextViewFocus != playerSelection.viewFocus) {
        switch(playerSelection.viewFocus) {
        case .BrowserScrollView:
          playerSelection.browserPopover = -1

        case .PlaylistView:
          playerSelection.playingPopover = -1

        case .LyricsInfoView:
          playerSelection.lyricsInfoPopover = -1

        default:
          break
        }

        playerSelection.viewFocus = nextViewFocus
      }

      return nil */
    }
  }
}
