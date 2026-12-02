import SwiftUI
import UIKit

public struct FullAudioPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    private let player = AudioPlayerManager.shared
    @State private var sliderValue: Double = 0
    @State private var isDragging = false

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            VStack(spacing: 22) {
                Capsule()
                    .fill(palette.mutedText.opacity(0.4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                HStack {
                    Text(player.currentTrack?.kind.arabicLabel ?? "المشغل الصوتي")
                        .font(SeragFont.callout(13))
                        .foregroundStyle(palette.gold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .seragGlassPill(isSelected: true)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.headline)
                            .foregroundStyle(palette.primaryText)
                            .frame(width: 36, height: 36)
                            .seragGlassPill(isSelected: false)
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                artworkHero(palette: palette)

                VStack(spacing: 6) {
                    Text(player.currentTrack?.title ?? "لا يوجد مقطع قيد التشغيل")
                        .font(SeragFont.title(22))
                        .foregroundStyle(palette.primaryText)
                        .multilineTextAlignment(.center)
                    Text(player.currentTrack?.subtitle ?? "")
                        .font(SeragFont.subheadline(15))
                        .foregroundStyle(palette.secondaryText)
                }

                if let err = player.errorMessage {
                    Text(err)
                        .font(SeragFont.caption(12))
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                if player.currentTrack?.isLive == true {
                    HStack(spacing: 8) {
                        Circle().fill(palette.emerald).frame(width: 8, height: 8)
                        Text("بث إذاعي مباشر متواصل")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(palette.emerald)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .seragGlassPill(isSelected: false)
                } else {
                    VStack(spacing: 6) {
                        Slider(
                            value: Binding(
                                get: { isDragging ? sliderValue : player.currentTime },
                                set: { sliderValue = $0 }
                            ),
                            in: 0...max(player.duration, 1),
                            onEditingChanged: { editing in
                                isDragging = editing
                                if !editing { player.seek(to: sliderValue) }
                            }
                        )
                        .tint(palette.gold)

                        HStack {
                            Text(AudioPlayerManager.formatTime(isDragging ? sliderValue : player.currentTime))
                            Spacer()
                            Text(AudioPlayerManager.formatTime(player.duration))
                        }
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(palette.mutedText)
                    }
                }

                HStack(spacing: 22) {
                    Button { player.playPrevious() } label: {
                        Image(systemName: "forward.end.fill").font(.title3)
                    }
                    .disabled(!player.hasPrevious && (player.currentTrack?.isLive ?? true))

                    Button { player.skipBackward(15) } label: {
                        Image(systemName: "gobackward.15").font(.title2)
                    }
                    .disabled(player.currentTrack?.isLive ?? true)

                    Button { player.togglePlayPause() } label: {
                        ZStack {
                            Circle()
                                .fill(palette.goldGradient)
                                .frame(width: 70, height: 70)
                                .shadow(color: palette.gold.opacity(0.4), radius: 14, y: 6)
                            if player.isBuffering {
                                ProgressView().tint(Color(hex: "#1A0E08"))
                            } else {
                                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                    .font(.title.bold())
                                    .foregroundStyle(Color(hex: "#1A0E08"))
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Button { player.skipForward(15) } label: {
                        Image(systemName: "goforward.15").font(.title2)
                    }
                    .disabled(player.currentTrack?.isLive ?? true)

                    Button { player.playNext() } label: {
                        Image(systemName: "backward.end.fill").font(.title3)
                    }
                    .disabled(!player.hasNext)
                }
                .foregroundStyle(palette.primaryText)

                HStack(spacing: 12) {
                    Menu {
                        ForEach(AudioPlayerManager.supportedRates, id: \.self) { rate in
                            Button("\(String(format: "%.2gx", rate))") {
                                player.setPlaybackRate(rate)
                            }
                        }
                    } label: {
                        Label("\(String(format: "%.2gx", player.playbackRate))", systemImage: "speedometer")
                            .font(SeragFont.caption(12))
                            .foregroundStyle(palette.primaryText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .seragGlassPill(isSelected: player.playbackRate != 1.0)
                    }
                    .disabled(player.currentTrack?.isLive ?? true)

                    Menu {
                        Button("إيقاف المؤقت") { player.setSleepTimer(minutes: nil) }
                        ForEach(AudioPlayerManager.sleepTimerPresets, id: \.self) { mins in
                            Button("بعد \(mins) دقيقة") { player.setSleepTimer(minutes: mins) }
                        }
                    } label: {
                        Label(
                            player.sleepTimerRemaining.map { AudioPlayerManager.formatTime(Double($0)) } ?? "مؤقت النوم",
                            systemImage: "moon.zzz.fill"
                        )
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.primaryText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .seragGlassPill(isSelected: player.sleepTimerMinutes != nil)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
    }

    @ViewBuilder
    private func artworkHero(palette: SeragPalette) -> some View {
        ZStack {
            if let asset = player.currentTrack?.artworkAssetName, UIImage(named: asset) != nil {
                Image(asset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 220, height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(palette.gold.opacity(0.18))
                    .frame(width: 220, height: 220)
                    .overlay(
                        Image(systemName: player.currentTrack?.isLive == true ? "dot.radiowaves.left.and.right" : "waveform")
                            .font(.system(size: 64, weight: .semibold))
                            .foregroundStyle(palette.goldGradient)
                    )
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .strokeBorder(palette.gold.opacity(0.45), lineWidth: 1.2)
        )
        .shadow(color: palette.shadowColor, radius: 22, y: 12)
        .scaleEffect(player.isPlaying ? 1.0 : 0.94)
        .animation(.spring(response: 0.45, dampingFraction: 0.78), value: player.isPlaying)
    }
}
