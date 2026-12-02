import SwiftUI
import UIKit

public struct RecitersView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchText = ""
    @State private var selectedSchool: ReciterSchool = .all

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    private var filtered: [Reciter] {
        let q = SeragArabicFormat.normalizeArabic(searchText)
        return RecitersCatalog.all.filter { r in
            let schoolOK = selectedSchool == .all || r.school == selectedSchool
            if q.isEmpty { return schoolOK }
            return schoolOK && (
                SeragArabicFormat.normalizeArabic(r.name).contains(q)
                || SeragArabicFormat.normalizeArabic(r.country).contains(q)
            )
        }
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(palette.gold)
                        TextField("ابحث عن قارئ أو دولة...", text: $searchText)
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

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ReciterSchool.allCases) { school in
                                Button {
                                    withAnimation(.spring(response: 0.3)) { selectedSchool = school }
                                } label: {
                                    Label(school.rawValue, systemImage: school.iconName)
                                        .font(SeragFont.callout(13))
                                        .foregroundStyle(selectedSchool == school ? palette.gold : palette.secondaryText)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .seragGlassPill(isSelected: selectedSchool == school)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(filtered) { reciter in
                            Button {
                                appState.navigate(to: .reciterDetail(reciterKey: reciter.id))
                            } label: {
                                VStack(spacing: 10) {
                                    if UIImage(named: reciter.photoAssetName) != nil {
                                        Image(reciter.photoAssetName)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 82, height: 82)
                                            .clipShape(Circle())
                                            .overlay(Circle().strokeBorder(palette.goldGradient, lineWidth: 2))
                                    } else {
                                        Circle()
                                            .fill(palette.gold.opacity(0.2))
                                            .frame(width: 82, height: 82)
                                            .overlay(Image(systemName: "person.wave.2.fill").font(.title).foregroundStyle(palette.gold))
                                    }

                                    VStack(spacing: 3) {
                                        Text(reciter.name)
                                            .font(SeragFont.headline(14))
                                            .foregroundStyle(palette.primaryText)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                        Text("\(reciter.country) • \(SeragArabicFormat.toArabicDigits(reciter.surahCount)) سورة")
                                            .font(SeragFont.caption(11))
                                            .foregroundStyle(palette.mutedText)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(14)
                                .seragGlassCard(cornerRadius: 22, interactive: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("التلاوات القرآنية")
    }
}
