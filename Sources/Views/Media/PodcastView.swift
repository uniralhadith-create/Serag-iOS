import SwiftUI

public struct PodcastView: View {
    @Environment(\.colorScheme) private var colorScheme
    private let service = MediaFeedsService.shared
    private let player = AudioPlayerManager.shared

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 14) {
                    VStack(spacing: 8) {
                        Image(systemName: "mic.fill")
                            .font(.largeTitle)
                            .foregroundStyle(palette.gold)
                        Text("سِراج بودكاست — واذكر")
                            .font(SeragFont.title(21))
                            .foregroundStyle(palette.primaryText)
                        Text("حلقات صوتية إيمانية ومعرفية متجددة")
                            .font(SeragFont.caption(13))
                            .foregroundStyle(palette.mutedText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .seragGlassCard(cornerRadius: 24)

                    if service.isLoadingPodcast {
                        ForEach(0..<3, id: \.self) { _ in SeragShimmerView().frame(height: 92) }
                    } else if service.episodes.isEmpty {
                        Text("لا توجد حلقات متاحة حاليًا، اسحب للتحديث.")
                            .font(SeragFont.body(14))
                            .foregroundStyle(palette.mutedText)
                            .padding(24)
                    } else {
                        ForEach(service.episodes) { ep in
                            Button {
                                if let url = URL(string: ep.audioURL) {
                                    let track = AudioTrack(id: ep.id, title: ep.title, subtitle: "سِراج بودكاست", streamURL: url, kind: .podcast, isLive: false)
                                    player.play(track: track)
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: player.currentTrack?.id == ep.id && player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                        .font(.title)
                                        .foregroundStyle(palette.gold)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(ep.title)
                                            .font(SeragFont.headline(15))
                                            .foregroundStyle(palette.primaryText)
                                            .multilineTextAlignment(.leading)
                                        if !ep.duration.isEmpty {
                                            Text("المدة: \(ep.duration)")
                                                .font(SeragFont.caption(11))
                                                .foregroundStyle(palette.gold)
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(14)
                                .seragGlassCard(cornerRadius: 20, interactive: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 140)
            }
            .refreshable { await service.fetchPodcastIfNeeded(force: true) }
        }
        .navigationTitle("سِراج بودكاست")
        .task { await service.fetchPodcastIfNeeded() }
    }
}
