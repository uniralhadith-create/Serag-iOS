import SwiftUI
import UIKit

public struct TasbihView: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("serag.tasbih.dailyTotal") private var dailyTotal: Int = 0
    @State private var count: Int = 0
    @State private var target: Int = 33
    @State private var selectedPhrase: String = HisnDataCatalog.tasbihPhrases[0]
    @State private var pulse = false

    private let targets = [33, 99, 100, 0]

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)
        let progress = target > 0 ? min(1.0, Double(count) / Double(target)) : 0

        ScrollView {
            VStack(spacing: 22) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(HisnDataCatalog.tasbihPhrases, id: \.self) { phrase in
                            Button {
                                selectedPhrase = phrase
                                count = 0
                            } label: {
                                Text(phrase)
                                    .font(SeragFont.callout(13))
                                    .foregroundStyle(selectedPhrase == phrase ? palette.gold : palette.secondaryText)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .seragGlassPill(isSelected: selectedPhrase == phrase)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(spacing: 8) {
                    Text(selectedPhrase)
                        .font(SeragFont.calligraphicTitle(size: 24))
                        .foregroundStyle(palette.primaryText)
                        .multilineTextAlignment(.center)
                    Text("مجموع اليوم: \(SeragArabicFormat.toArabicDigits(dailyTotal))")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.gold)
                }

                Button {
                    count += 1
                    dailyTotal += 1
                    pulse = true
                    if target > 0 && count == target {
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    } else {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { pulse = false }
                } label: {
                    ZStack {
                        Circle()
                            .stroke(palette.gold.opacity(0.22), lineWidth: 10)
                            .frame(width: 220, height: 220)
                        if target > 0 {
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(palette.goldGradient, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .frame(width: 220, height: 220)
                                .animation(.spring(response: 0.3), value: progress)
                        }
                        VStack(spacing: 6) {
                            Text(SeragArabicFormat.toArabicDigits(count))
                                .font(.system(size: 56, weight: .bold, design: .rounded))
                                .foregroundStyle(palette.primaryText)
                            Text(target > 0 ? "الهدف: \(SeragArabicFormat.toArabicDigits(target))" : "عداد مفتوح")
                                .font(SeragFont.caption(13))
                                .foregroundStyle(palette.gold)
                        }
                        .frame(width: 192, height: 192)
                        .seragGlassCard(cornerRadius: 96, interactive: true)
                    }
                    .scaleEffect(pulse ? 0.96 : 1.0)
                    .animation(.spring(response: 0.2), value: pulse)
                }
                .buttonStyle(.plain)

                HStack(spacing: 10) {
                    ForEach(targets, id: \.self) { t in
                        Button {
                            target = t
                            count = 0
                        } label: {
                            Text(t == 0 ? "مفتوح" : SeragArabicFormat.toArabicDigits(t))
                                .font(SeragFont.callout(13))
                                .foregroundStyle(target == t ? palette.gold : palette.secondaryText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .seragGlassPill(isSelected: target == t)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button {
                    count = 0
                } label: {
                    Label("تصفير العداد", systemImage: "arrow.counterclockwise")
                        .font(SeragFont.callout(13))
                        .foregroundStyle(palette.secondaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .seragGlassPill(isSelected: false)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 140)
        }
        .background(SeragAmbientBackground())
        .navigationTitle("المسبحة الإلكترونية")
    }
}
