import SwiftUI
import UIKit

public struct ReciterDetailView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let player = AudioPlayerManager.shared

    public let reciter: Reciter
    @State private var searchText = ""

    private var availableSurahs: [Int] {
        let list = RecitersCatalog.availableSurahNumbers(for: reciter)
        let q = SeragArabicFormat.normalizeArabic(searchText)
        guard !q.isEmpty else { return list }
        return list.filter { num in
            SeragArabicFormat.normalizeArabic(RecitersCatalog.surahName(for: num)).contains(q) || "\(num)" == q
        }
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 14) {
                    VStack(spacing: 12) {
                        if UIImage(named: reciter.photoAssetName) != nil {
                            Image(reciter.photoAssetName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 108, height: 108)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(palette.goldGradient, lineWidth: 2.5))
                        }

                        Text(reciter.name)
                            .font(SeragFont.title(22))
                            .foregroundStyle(palette.primaryText)

                        Text("\(reciter.country) • \(reciter.school.rawValue) • \(SeragArabicFormat.toArabicDigits(reciter.surahCount)) سورة")
                            .font(SeragFont.caption(12))
                            .foregroundStyle(palette.gold)

                        Text(reciter.bio)
                            .font(SeragFont.body(14))
                            .foregroundStyle(palette.secondaryText)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)

                        Button {
                            let queue = RecitersCatalog.queue(for: reciter)
                            if let first = queue.first {
                                player.play(track: first, queue: queue)
                            }
                        } label: {
                            Label("تشغيل المصحف كاملًا", systemImage: "play.fill")
                                .font(SeragFont.headline(14))
                                .foregroundStyle(Color(hex: "#1A0E08"))
                                .padding(.horizontal, 22)
                                .padding(.vertical, 11)
                                .background(Capsule().fill(palette.goldGradient))
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .seragGlassCard(cornerRadius: 24)

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(palette.gold)
                        TextField("ابحث في سور المصحف...", text: $searchText)
                            .font(SeragFont.body(14))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .seragGlassPill(isSelected: false)

                    ForEach(availableSurahs, id: \.self) { num in
                        let name = RecitersCatalog.surahName(for: num)
                        let trackID = "recitation_\(reciter.id)_\(num)"
                        let isCurrent = player.currentTrack?.id == trackID

                        Button {
                            let queue = RecitersCatalog.queue(for: reciter)
                            if let track = RecitersCatalog.track(for: reciter, surahNumber: num) {
                                player.play(track: track, queue: queue)
                                appState.addHistory(HistoryEntry(id: trackID, title: "سورة \(name)", subtitle: reciter.name, kind: "recitation"))
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Text(SeragArabicFormat.toArabicDigits(num))
                                    .font(SeragFont.callout(13))
                                    .foregroundStyle(palette.gold)
                                    .frame(width: 34, height: 34)
                                    .background(Circle().fill(palette.gold.opacity(0.15)))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("سورة \(name)")
                                        .font(SeragFont.headline(16))
                                        .foregroundStyle(isCurrent ? palette.gold : palette.primaryText)
                                    Text(reciter.name)
                                        .font(SeragFont.caption(11))
                                        .foregroundStyle(palette.mutedText)
                                }

                                Spacer()

                                Image(systemName: isCurrent && player.isPlaying ? "waveform" : "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(isCurrent ? palette.emerald : palette.gold)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .seragGlassCard(cornerRadius: 18, interactive: true)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle(reciter.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
