import SwiftUI

public struct QuranHomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = QuranService.shared

    @State private var searchText = ""
    @State private var filter: String = "الكل"
    private let filters = ["الكل", "مكية", "مدنية"]

    private var filteredSurahs: [Surah] {
        let q = SeragArabicFormat.normalizeArabic(searchText)
        return service.surahs.filter { surah in
            let matchesFilter: Bool
            switch filter {
            case "مكية": matchesFilter = surah.isMeccan
            case "مدنية": matchesFilter = !surah.isMeccan
            default: matchesFilter = true
            }
            if q.isEmpty { return matchesFilter }
            return matchesFilter && (
                SeragArabicFormat.normalizeArabic(surah.name).contains(q)
                || surah.englishName.lowercased().contains(q.lowercased())
                || "\(surah.number)" == q
            )
        }
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(palette.gold)
                        TextField("ابحث باسم السورة أو رقمها...", text: $searchText)
                            .font(SeragFont.body(15))
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(palette.mutedText)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .seragGlassPill(isSelected: false)

                    HStack(spacing: 10) {
                        ForEach(filters, id: \.self) { f in
                            Button {
                                withAnimation(.spring(response: 0.3)) { filter = f }
                            } label: {
                                Text(f)
                                    .font(SeragFont.callout(13))
                                    .foregroundStyle(filter == f ? palette.gold : palette.secondaryText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .seragGlassPill(isSelected: filter == f)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }

                    ForEach(filteredSurahs) { surah in
                        Button {
                            appState.addHistory(HistoryEntry(id: "surah-\(surah.number)", title: surah.name, subtitle: surah.revelationArabic, kind: "surah"))
                            appState.navigate(to: .surahReader(surahNumber: surah.number, surahName: surah.name))
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(palette.gold.opacity(0.16))
                                        .frame(width: 42, height: 42)
                                        .rotationEffect(.degrees(45))
                                    Text(surah.arabicNumber)
                                        .font(SeragFont.headline(14))
                                        .foregroundStyle(palette.gold)
                                }
                                .frame(width: 48, height: 48)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(surah.name)
                                        .font(SeragFont.calligraphicTitle(size: 19))
                                        .foregroundStyle(palette.primaryText)
                                    Text("\(surah.revelationArabic)\(surah.numberOfAyahs > 0 ? " • \(surah.ayahCountArabic)" : "")")
                                        .font(SeragFont.caption(12))
                                        .foregroundStyle(palette.mutedText)
                                }

                                Spacer()

                                Image(systemName: "chevron.forward")
                                    .font(.caption.bold())
                                    .foregroundStyle(palette.gold)
                            }
                            .padding(14)
                            .seragGlassCard(cornerRadius: 20, interactive: true)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 130)
            }
        }
        .navigationTitle("القرآن والتفسير")
        .task { await service.fetchSurahsIfNeeded() }
    }
}
