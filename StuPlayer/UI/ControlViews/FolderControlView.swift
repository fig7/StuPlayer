//
//  FolderControlView.swift
//  StuPlayer
//
//  Created by Stuart Fisher on 16/10/2026.
//

import SwiftUI

struct FolderControlView : View {
  let model: PlayerDataModel
  @ObservedObject var playerSelection: PlayerSelection
  @ObservedObject var settingsEditor: SettingsEditor

  @Binding var textWidth: CGFloat
  @Binding var textHeight: CGFloat

  var body: some View {
    HStack {
      Picker("Format: ", selection: $playerSelection.format) {
        ForEach(playerSelection.formatList, id: \.self) {
          Text($0)
        }
      }
      .pickerStyle(.menu)
      .frame(width: 190)

      Spacer().frame(width: 25)

      Button(action: model.setRootFolder) {
        Text("Home folder: ").padding(.horizontal, 10).background() {
          GeometryReader {
            proxy in Color.clear.onAppear {
              textWidth = proxy.size.width / 12.0; textHeight = proxy.size.height
            }
          }
        }.padding(.vertical, 2)
      }

      Text((playerSelection.rootPath == "/") ? "Not set" : playerSelection.rootPath).padding(.horizontal, 10).padding(.vertical, 2)

      Spacer().frame(width: 20)

      Button(action: model.scanFolders) {
        Text("Rescan").padding(.horizontal, 10).padding(.vertical, 2)
      }

#if PLAYBACK_TEST
      Spacer().frame(width: 20)

      Button(action: model.testPlay) {
        Text("Test").padding(.horizontal, 10).padding(.vertical, 2)
      }
#endif

      Spacer()

      Button(action: settingsEditor.editSettings) {
        Text("Settings").padding(.horizontal, 10).padding(.vertical, 2)
      }
    }
  }
}
