import SwiftUI
import UIKit

public struct MiniPlayerBar: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let player = AudioPlayerManager.shared

    public var body: some View {
        guard let track = player.currentTrack else { return AnyView(EmptyView()) }
        let palette = SeragPalette.resolve(for: colorScheme)

        return AnyView(
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    artworkView(track: track, palette: palette)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(track.title)
                            .font(SeragFont.headline(14))
                            .foregroundStyle(palette.primaryText)
                            .lineLimit(1)
                        HStack(spacing: 5) {
                            if track.isLive {
                                Circle().fill(palette.emerald).frame(width: 6, height: 6)
                                Text("مباشر")
                                    .font(SeragFont.caption(11))
                                    .foregroundStyle(palette.emerald)
                            }
                            Text(track.subtitle)
                                .font(SeragFont.caption(11))
                                .foregroundStyle(palette.mutedText)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 4)

                    Button {
                        player.togglePlayPause()
                    } label: {
                        if player.isBuffering {
                            ProgressView().tint(palette.gold).frame(width: 34, height: 34)
                        } else {
                            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color(hex: "#1A0E08"))
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(palette.goldGradient))
                        }
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation { player.stop() }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(palette.mutedText)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)

                if !track.isLive && player.duration > 0 {
                    GeometryReader { geo in
                        Rectangle()
                            .fill(palette.gold)
                            .frame(width: geo.size.width * player.progress, height: 2.5)
                    }
                    .frame(height: 2.5)
                }
            }
            .seragGlassCard(cornerRadius: 22, interactive: true)
            .onTapGesture {
                appState.showFullPlayer = true
            }
        )
    }

    @ViewBuilder
    private func artworkView(track: AudioTrack, palette: SeragPalette) -> some View {
        if let asset = track.artworkAssetName, UIImage(named: asset) != nil {
            Image(asset)
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle().fill(palette.gold.opacity(0.20)).frame(width: 40, height: 40)
                Image(systemName: track.isLive ? "dot.radiowaves.left.and.right" : "waveform")
                    .foregroundStyle(palette.gold)
            }
        }
    }
}
