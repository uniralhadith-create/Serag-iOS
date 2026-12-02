import SwiftUI

public struct SeragBentoItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let isEmerald: Bool
}

public struct SeragBentoGrid: View {
    @Environment(\.colorScheme) private var colorScheme
    public let onSelect: (String) -> Void

    private let items: [SeragBentoItem] = [
        SeragBentoItem(id: "quran", title: "القرآن والتفسير", subtitle: "114 سورة ومصحف تفاعلي", iconName: "book.closed.fill", isEmerald: false),
        SeragBentoItem(id: "recitations", title: "التلاوات القرآنية", subtitle: "18 قارئًا بأعذب الأصوات", iconName: "waveform", isEmerald: true),
        SeragBentoItem(id: "hadith", title: "موسوعة الأحاديث", subtitle: "34,178 حديثًا • الكتب الستة", iconName: "text.book.closed.fill", isEmerald: false),
        SeragBentoItem(id: "hisn", title: "حصن المسلم", subtitle: "9 أبواب والمسبحة الذكية", iconName: "hands.sparkles.fill", isEmerald: true),
        SeragBentoItem(id: "prayer", title: "الصلاة والقبلة", subtitle: "مواقيت دقيقة وبوصلة حية", iconName: "safari.fill", isEmerald: false),
        SeragBentoItem(id: "radio", title: "إذاعة القرآن", subtitle: "بث مباشر القاهرة والسعودية", iconName: "dot.radiowaves.left.and.right", isEmerald: true),
        SeragBentoItem(id: "podcast", title: "سِراج بودكاست", subtitle: "حلقات إيمانية ومعرفية", iconName: "mic.fill", isEmerald: false),
        SeragBentoItem(id: "videos", title: "مكتبة الفيديوهات", subtitle: "مرئيات ومقاطع قصيرة", iconName: "play.rectangle.fill", isEmerald: true)
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        SeragGlassContainer(spacing: 12) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(items) { item in
                    Button {
                        onSelect(item.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill((item.isEmerald ? palette.emerald : palette.gold).opacity(0.18))
                                    .frame(width: 40, height: 40)
                                Image(systemName: item.iconName)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(item.isEmerald ? palette.emerald : palette.gold)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(SeragFont.headline(15))
                                    .foregroundStyle(palette.primaryText)
                                    .lineLimit(1)
                                Text(item.subtitle)
                                    .font(SeragFont.caption(11))
                                    .foregroundStyle(palette.mutedText)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .seragGlassCard(cornerRadius: 20, interactive: true)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
