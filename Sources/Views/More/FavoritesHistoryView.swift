import SwiftUI
import UIKit

public struct FavoritesHistoryView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var tab = 0

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Button { tab = 0 } label: {
                        Text("المحفوظات (\(appState.favorites.count))")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(tab == 0 ? palette.gold : palette.secondaryText)
                            .frame(maxWidth: .infinity).padding(.vertical, 9)
                            .seragGlassPill(isSelected: tab == 0)
                    }.buttonStyle(.plain)

                    Button { tab = 1 } label: {
                        Text("سجل التصفح (\(appState.recentHistory.count))")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(tab == 1 ? palette.gold : palette.secondaryText)
                            .frame(maxWidth: .infinity).padding(.vertical, 9)
                            .seragGlassPill(isSelected: tab == 1)
                    }.buttonStyle(.plain)
                }
                .padding(.horizontal, 16)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if tab == 0 {
                            if appState.favorites.isEmpty {
                                Text("لا توجد عناصر محفوظة بعد.").font(SeragFont.body(14)).foregroundStyle(palette.mutedText).padding(32)
                            } else {
                                ForEach(appState.favorites) { fav in
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(fav.title).font(SeragFont.headline(15)).foregroundStyle(palette.gold)
                                            Spacer()
                                            Button { appState.toggleFavorite(fav) } label: {
                                                Image(systemName: "trash").foregroundStyle(.red)
                                            }
                                        }
                                        Text(fav.content).font(SeragFont.body(14)).foregroundStyle(palette.primaryText).lineLimit(4)
                                    }
                                    .padding(14)
                                    .seragGlassCard(cornerRadius: 18)
                                }
                            }
                        } else {
                            if appState.recentHistory.isEmpty {
                                Text("سجل التصفح فارغ.").font(SeragFont.body(14)).foregroundStyle(palette.mutedText).padding(32)
                            } else {
                                ForEach(appState.recentHistory) { h in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(h.title).font(SeragFont.headline(15)).foregroundStyle(palette.primaryText)
                                            Text(h.subtitle).font(SeragFont.caption(12)).foregroundStyle(palette.mutedText)
                                        }
                                        Spacer()
                                        Text(SeragArabicFormat.relativeDate(h.timestamp)).font(SeragFont.caption(11)).foregroundStyle(palette.gold)
                                    }
                                    .padding(14)
                                    .seragGlassCard(cornerRadius: 18)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 140)
                }
            }
        }
        .navigationTitle("مكتبتي")
        .toolbar {
            if tab == 1 && !appState.recentHistory.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("مسح السجل") { appState.clearHistory() }.foregroundStyle(palette.gold)
                }
            }
        }
    }
}
