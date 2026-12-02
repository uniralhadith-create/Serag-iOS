import AVFoundation
import SwiftUI
import UIKit

@main
struct SeragApp: App {
    @State private var appState = AppState()

    init() {
        UIView.appearance().semanticContentAttribute = .forceRightToLeft
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.allowAirPlay, .allowBluetoothA2DP])
        } catch {}
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(appState)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .preferredColorScheme(appState.appearance.colorScheme)
                .onOpenURL { url in
                    appState.openDeepLink(url)
                }
        }
    }
}
