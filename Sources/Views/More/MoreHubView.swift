import SwiftUI

public struct MoreHubView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    sectionCard(title: "المعرفة والعبادة", items: [
                        ("موسوعة الأحاديث", "34,178 حديثًا من الكتب الستة", "text.book.closed.fill", .hadith),
                        ("حصن المسلم", "9 أبواب أذكار بتفاعل لمسي", "hands.sparkles.fill", .hisn),
                        ("المسبحة الإلكترونية", "عداد ذكي بحلقات تقدم", "circle.circle.fill", .tasbih),
                        ("مواقيت الصلاة", "مواقيت دقيقة وتنبيهات أذان", "clock.fill", .prayer),
                        ("بوصلة القبلة", "اتجاه الكعبة المشرفة مباشر", "safari.fill", .qibla)
                    ], palette: palette)

                    sectionCard(title: "الإعلام والذكاء", items: [
                        ("إذاعة القرآن المباشرة", "بث القاهرة والسعودية 24/7", "dot.radiowaves.left.and.right", .radio),
                        ("سِراج بودكاست", "حلقات واذكر الصوتية", "mic.fill", .podcast),
                        ("مكتبة الفيديوهات", "مرئيات ومقاطع قصيرة", "play.rectangle.fill", .videos),
                        ("مساعد سراج الذكي", "استشارات وتفسير وصانع الدعاء", "sparkles", .aiAssistant(initialPrompt: nil))
                    ], palette: palette)

                    sectionCard(title: "مكتبتي والنظام", items: [
                        ("المحفوظات والسجل", "\(SeragArabicFormat.toArabicDigits(appState.favorites.count)) محفوظ", "bookmark.fill", .favorites),
                        ("الإعدادات والمظهر", "الوضع الداكن/العاجي وحجم الخط", "gearshape.fill", .settings),
                        ("عن سراج والمؤسس", "منظمة حديث الإسلامية • د. طارق الفارس", "info.circle.fill", .aboutFounder)
                    ], palette: palette)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("المزيد")
    }

    private func sectionCard(title: String, items: [(String, String, String, SeragDestination)], palette: SeragPalette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(SeragFont.headline(16))
                .foregroundStyle(palette.gold)
                .padding(.horizontal, 4)

            VStack(spacing: 8) {
                ForEach(items, id: \.0) { item in
                    Button {
                        appState.navigate(to: item.3)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.2)
                                .font(.title3)
                                .foregroundStyle(palette.gold)
                                .frame(width: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.0).font(SeragFont.headline(15)).foregroundStyle(palette.primaryText)
                                Text(item.1).font(SeragFont.caption(12)).foregroundStyle(palette.mutedText)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward").font(.caption.bold()).foregroundStyle(palette.mutedText)
                        }
                        .padding(14)
                        .seragGlassCard(cornerRadius: 18, interactive: true)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
