import SwiftUI
import UIKit

public struct HisnView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedMode = 0 // 0 = Hisn, 1 = Tasbih
    @State private var selectedCategoryID: String = HisnDataCatalog.categories.first?.id ?? "morning"
    @State private var remainingCounts: [String: Int] = [:]

    private var currentCategory: HisnCategory {
        HisnDataCatalog.categories.first { $0.id == selectedCategoryID } ?? HisnDataCatalog.categories[0]
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    modeButton(title: "حصن المسلم", idx: 0, palette: palette)
                    modeButton(title: "المسبحة الإلكترونية", idx: 1, palette: palette)
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)

                if selectedMode == 1 {
                    TasbihView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(HisnDataCatalog.categories) { cat in
                                        let active = cat.id == selectedCategoryID
                                        Button {
                                            withAnimation(.spring(response: 0.3)) { selectedCategoryID = cat.id }
                                        } label: {
                                            Label(cat.title, systemImage: cat.iconName)
                                                .font(SeragFont.callout(13))
                                                .foregroundStyle(active ? palette.gold : palette.secondaryText)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 8)
                                                .seragGlassPill(isSelected: active)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            ForEach(currentCategory.adhkar) { dhikr in
                                let rem = remainingCounts[dhikr.id] ?? dhikr.repeatCount
                                let done = rem == 0
                                let progress = Double(dhikr.repeatCount - rem) / Double(max(1, dhikr.repeatCount))

                                Button {
                                    guard rem > 0 else { return }
                                    let next = rem - 1
                                    remainingCounts[dhikr.id] = next
                                    if next == 0 {
                                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                                    } else {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text(dhikr.text)
                                            .font(SeragFont.hadith(size: 19 * appState.arabicFontScale))
                                            .foregroundStyle(done ? palette.mutedText : palette.primaryText)
                                            .lineSpacing(8)
                                            .multilineTextAlignment(.leading)

                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(dhikr.countLabel)
                                                    .font(SeragFont.caption(12))
                                                    .foregroundStyle(palette.gold)
                                                Text(dhikr.reference)
                                                    .font(SeragFont.caption(11))
                                                    .foregroundStyle(palette.mutedText)
                                            }

                                            Spacer()

                                            if done {
                                                Button {
                                                    remainingCounts[dhikr.id] = dhikr.repeatCount
                                                } label: {
                                                    Image(systemName: "arrow.counterclockwise")
                                                        .font(.caption.bold())
                                                        .foregroundStyle(palette.secondaryText)
                                                        .padding(8)
                                                        .seragGlassPill(isSelected: false)
                                                }
                                                .buttonStyle(.plain)
                                            }

                                            ZStack {
                                                Circle()
                                                    .stroke(palette.gold.opacity(0.22), lineWidth: 4)
                                                Circle()
                                                    .trim(from: 0, to: progress)
                                                    .stroke(done ? palette.emerald : palette.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                                    .rotationEffect(.degrees(-90))
                                                if done {
                                                    Image(systemName: "checkmark")
                                                        .font(.caption.bold())
                                                        .foregroundStyle(palette.emerald)
                                                } else {
                                                    Text(SeragArabicFormat.toArabicDigits(rem))
                                                        .font(SeragFont.headline(14))
                                                        .foregroundStyle(palette.primaryText)
                                                }
                                            }
                                            .frame(width: 44, height: 44)
                                        }
                                    }
                                    .padding(16)
                                    .seragGlassCard(cornerRadius: 22, interactive: true)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 140)
                    }
                }
            }
        }
        .navigationTitle("حصن المسلم")
    }

    private func modeButton(title: String, idx: Int, palette: SeragPalette) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) { selectedMode = idx }
        } label: {
            Text(title)
                .font(SeragFont.callout(14))
                .foregroundStyle(selectedMode == idx ? palette.gold : palette.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .seragGlassPill(isSelected: selectedMode == idx)
        }
        .buttonStyle(.plain)
    }
}
