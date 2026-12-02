import SwiftUI

public struct RadioView: View {
    @Environment(\.colorScheme) private var colorScheme
    private let service = MediaFeedsService.shared
    private let player = AudioPlayerManager.shared

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 16) {
                    ForEach(service.radioStations) { station in
                        let isPlayingThis = player.currentTrack?.id == station.id && player.isPlaying
                        Button {
                            if isPlayingThis {
                                player.togglePlayPause()
                            } else if let url = URL(string: station.streamURL) {
                                player.play(track: AudioTrack(id: station.id, title: station.name, subtitle: station.subtitle, streamURL: url, kind: .radio, isLive: true))
                            }
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill((isPlayingThis ? palette.emerald : palette.gold).opacity(0.20))
                                        .frame(width: 56, height: 56)
                                    Image(systemName: station.iconName)
                                        .font(.title2)
                                        .foregroundStyle(isPlayingThis ? palette.emerald : palette.gold)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Circle().fill(palette.emerald).frame(width: 7, height: 7)
                                        Text("بث مباشر • \(station.badge)")
                                            .font(SeragFont.caption(11))
                                            .foregroundStyle(palette.emerald)
                                    }
                                    Text(station.name)
                                        .font(SeragFont.headline(16))
                                        .foregroundStyle(palette.primaryText)
                                    Text(station.subtitle)
                                        .font(SeragFont.caption(12))
                                        .foregroundStyle(palette.mutedText)
                                }

                                Spacer()

                                Image(systemName: isPlayingThis ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(palette.gold)
                            }
                            .padding(16)
                            .seragGlassCard(cornerRadius: 24, interactive: true)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
                .padding(.bottom, 120)
            }
        }
        .navigationTitle("إذاعة القرآن المباشرة")
    }
}
