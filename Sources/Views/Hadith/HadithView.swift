import SwiftUI
import UIKit

public struct HadithView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = HadithService.shared
    @State private var queryText = ""

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 14) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(palette.gold)
                        TextField("ابحث في 34,178 حديثًا نبويًا...", text: $queryText)
                            .font(SeragFont.body(15))
                            .submitLabel(.search)
                            .onSubmit {
                                Task { await service.performSearch(queryText) }
                            }
                        if !queryText.isEmpty {
                            Button {
                                queryText = ""
                                Task { await service.performSearch("") }
                            } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(palette.mutedText)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .seragGlassPill(isSelected: false)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            bookPill(title: "الكل", key: nil, palette: palette)
                            ForEach(HadithService.canonicalBooks) { book in
                                bookPill(title: book.title, key: book.id, palette: palette)
                            }
                        }
                    }

                    if service.isLoading {
                        ForEach(0..<3, id: \.self) { _ in
                            SeragShimmerView().frame(height: 150)
                        }
                    } else {
                        ForEach(service.hadiths) { item in
                            hadithCard(item: item, palette: palette)
                        }

                        if service.hasMore {
                            Button {
                                Task { await service.loadMore() }
                            } label: {
                                if service.isLoadingMore {
                                    ProgressView().tint(palette.gold)
                                } else {
                                    Text("تحميل المزيد من الأحاديث")
                                        .font(SeragFont.callout(14))
                                        .foregroundStyle(palette.gold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .seragGlassPill(isSelected: false)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("موسوعة الأحاديث")
        .task { await service.loadIfNeeded() }
    }

    private func bookPill(title: String, key: String?, palette: SeragPalette) -> some View {
        let selected = service.selectedBookKey == key
        return Button {
            Task { await service.selectBook(key) }
        } label: {
            Text(title)
                .font(SeragFont.callout(13))
                .foregroundStyle(selected ? palette.gold : palette.secondaryText)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .seragGlassPill(isSelected: selected)
        }
        .buttonStyle(.plain)
    }

    private func hadithCard(item: HadithItem, palette: SeragPalette) -> some View {
        let bookmark = BookmarkItem(id: item.id, kind: "hadith", title: "\(item.bookTitle) • \(item.hadithNumber)", subtitle: item.chapter ?? "حديث نبوي", content: item.arabText)
        let saved = appState.isFavorite(id: item.id)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(item.bookTitle)
                    .font(SeragFont.caption(12))
                    .foregroundStyle(palette.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .seragGlassPill(isSelected: true)
                Spacer()
                Text("حديث \(item.hadithNumber)")
                    .font(SeragFont.caption(11))
                    .foregroundStyle(palette.mutedText)
            }

            Text(item.arabText)
                .font(SeragFont.hadith(size: 18 * appState.arabicFontScale))
                .foregroundStyle(palette.primaryText)
                .lineSpacing(8)

            HStack(spacing: 8) {
                Button {
                    appState.toggleFavorite(bookmark)
                } label: {
                    Image(systemName: saved ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(saved ? palette.gold : palette.secondaryText)
                        .padding(8)
                        .seragGlassPill(isSelected: saved)
                }
                .buttonStyle(.plain)

                Button {
                    UIPasteboard.general.string = item.shareText
                    appState.showToast("تم نسخ الحديث")
                } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundStyle(palette.secondaryText)
                        .padding(8)
                        .seragGlassPill(isSelected: false)
                }
                .buttonStyle(.plain)

                ShareLink(item: item.shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(palette.secondaryText)
                        .padding(8)
                        .seragGlassPill(isSelected: false)
                }

                Spacer()

                Button {
                    appState.navigate(to: .aiAssistant(initialPrompt: "اشرح لي هذا الحديث النبوي وفوائده:\n\(item.arabText)"))
                } label: {
                    Label("شرح ذكي", systemImage: "sparkles")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(Color(hex: "#1A0E08"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(palette.goldGradient))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .seragGlassCard(cornerRadius: 22)
    }
}
