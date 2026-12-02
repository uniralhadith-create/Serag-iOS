import SwiftUI
import UIKit

public struct SurahReaderView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = QuranService.shared
    private let player = AudioPlayerManager.shared

    public let surahNumber: Int
    public let surahName: String

    @State private var ayahs: [Ayah] = []
    @State private var isLoading = true
    @State private var selectedAyah: Ayah?
    @State private var selectedReciter: AyahReciter = QuranService.shared.selectedAyahReciter

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 14) {
                    VStack(spacing: 10) {
                        Text(surahName)
                            .font(SeragFont.calligraphicTitle(size: 26))
                            .foregroundStyle(palette.gold)

                        if surahNumber != 9 {
                            Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                                .font(SeragFont.quran(size: 22))
                                .foregroundStyle(palette.primaryText)
                        }

                        HStack(spacing: 12) {
                            Button {
                                if let reciter = RecitersCatalog.reciter(id: "mishary"),
                                   let track = RecitersCatalog.track(for: reciter, surahNumber: surahNumber) {
                                    player.play(track: track)
                                }
                            } label: {
                                Label("استماع للسورة", systemImage: "play.fill")
                                    .font(SeragFont.caption(12))
                                    .foregroundStyle(Color(hex: "#1A0E08"))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(palette.goldGradient))
                            }
                            .buttonStyle(.plain)

                            Button { appState.arabicFontScale = max(0.85, appState.arabicFontScale - 0.1) } label: {
                                Text("أ-").font(SeragFont.headline(14)).foregroundStyle(palette.primaryText)
                                    .padding(.horizontal, 12).padding(.vertical, 6).seragGlassPill(isSelected: false)
                            }
                            .buttonStyle(.plain)

                            Button { appState.arabicFontScale = min(1.6, appState.arabicFontScale + 0.1) } label: {
                                Text("أ+").font(SeragFont.headline(14)).foregroundStyle(palette.primaryText)
                                    .padding(.horizontal, 12).padding(.vertical, 6).seragGlassPill(isSelected: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .seragGlassCard(cornerRadius: 24)

                    if isLoading {
                        ForEach(0..<4, id: \.self) { _ in
                            SeragShimmerView().frame(height: 110)
                        }
                    } else {
                        ForEach(ayahs) { ayah in
                            Button {
                                selectedAyah = ayah
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("آية \(ayah.arabicNumberInSurah)")
                                            .font(SeragFont.caption(12))
                                            .foregroundStyle(palette.gold)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .seragGlassPill(isSelected: true)
                                        Spacer()
                                        Text("الجزء \(SeragArabicFormat.toArabicDigits(ayah.juz))")
                                            .font(SeragFont.caption(11))
                                            .foregroundStyle(palette.mutedText)
                                    }

                                    Text(ayah.text)
                                        .font(SeragFont.quran(size: 22 * appState.arabicFontScale))
                                        .foregroundStyle(palette.primaryText)
                                        .lineSpacing(10)
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding(16)
                                .seragGlassCard(cornerRadius: 20, interactive: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle(surahName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            isLoading = true
            ayahs = await service.fetchAyahs(for: surahNumber)
            isLoading = false
        }
        .sheet(item: $selectedAyah) { ayah in
            ayahSheet(ayah: ayah, palette: palette)
                .presentationDetents([.medium, .large])
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private func ayahSheet(ayah: Ayah, palette: SeragPalette) -> some View {
        let bookmark = BookmarkItem(id: "ayah-\(surahNumber)-\(ayah.numberInSurah)", kind: "ayah", title: "\(surahName) — آية \(ayah.arabicNumberInSurah)", subtitle: "القرآن الكريم", content: ayah.text)
        let isSaved = appState.isFavorite(id: bookmark.id)

        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("﴿\(ayah.text)﴾")
                        .font(SeragFont.quran(size: 22))
                        .foregroundStyle(palette.primaryText)
                        .lineSpacing(9)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .seragGlassCard(cornerRadius: 20)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("تلاوة الآية بصوت:")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(palette.gold)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(service.ayahReciters) { rec in
                                    Button {
                                        selectedReciter = rec
                                        if let url = rec.ayahAudioURL(surah: surahNumber, ayah: ayah.numberInSurah) {
                                            let track = AudioTrack(id: "ayah-\(rec.id)-\(surahNumber)-\(ayah.numberInSurah)", title: "\(surahName) — آية \(ayah.arabicNumberInSurah)", subtitle: rec.name, streamURL: url, kind: .ayah, isLive: false)
                                            player.play(track: track)
                                        }
                                    } label: {
                                        Label(rec.name, systemImage: "play.fill")
                                            .font(SeragFont.caption(12))
                                            .foregroundStyle(palette.primaryText)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .seragGlassPill(isSelected: selectedReciter.id == rec.id)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    if let tafsir = ayah.tafsirText, !tafsir.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("التفسير الميسّر", systemImage: "text.book.closed.fill")
                                .font(SeragFont.headline(15))
                                .foregroundStyle(palette.gold)
                            Text(tafsir)
                                .font(SeragFont.body(15))
                                .foregroundStyle(palette.secondaryText)
                                .lineSpacing(6)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .seragGlassCard(cornerRadius: 20)
                    }

                    HStack(spacing: 10) {
                        Button {
                            appState.toggleFavorite(bookmark)
                        } label: {
                            Label(isSaved ? "محفوظة" : "حفظ", systemImage: isSaved ? "bookmark.fill" : "bookmark")
                                .font(SeragFont.caption(12))
                                .foregroundStyle(palette.primaryText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .seragGlassPill(isSelected: isSaved)
                        }
                        .buttonStyle(.plain)

                        Button {
                            UIPasteboard.general.string = "﴿\(ayah.text)﴾ — \(surahName) (\(ayah.numberInSurah))"
                            appState.showToast("تم نسخ الآية")
                        } label: {
                            Label("نسخ", systemImage: "doc.on.doc")
                                .font(SeragFont.caption(12))
                                .foregroundStyle(palette.primaryText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .seragGlassPill(isSelected: false)
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedAyah = nil
                            appState.navigate(to: .aiAssistant(initialPrompt: "اشرح لي تدبر وتفسير قوله تعالى: ﴿\(ayah.text)﴾ من \(surahName) آية \(ayah.numberInSurah)"))
                        } label: {
                            Label("تدبر بالذكاء", systemImage: "sparkles")
                                .font(SeragFont.caption(12))
                                .foregroundStyle(Color(hex: "#1A0E08"))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(palette.goldGradient))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(SeragAmbientBackground())
            .navigationTitle("آية \(ayah.arabicNumberInSurah)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
