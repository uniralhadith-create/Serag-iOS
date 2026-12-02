import SwiftUI
import UIKit

public struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme

    private let prayerService = PrayerLocationService.shared
    private let audioManager = AudioPlayerManager.shared
    private let mediaService = MediaFeedsService.shared

    private let quickPrompts: [(title: String, prompt: String)] = [
        ("دعاء للسكينة", "صمّم لي دعاءً جامعًا للسكينة وانشراح الصدر والرزق المبارك."),
        ("تفسير آية النور", "اشرح لي معنى قوله تعالى: اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ بأسلوب ميسّر."),
        ("فضل أذكار الصباح", "ما فضل المحافظة على أذكار الصباح والمساء مع ذكر الأحاديث الصحيحة؟")
    ]

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack(alignment: .top) {
            SeragAmbientBackground()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 18) {
                    floatingHeader(palette: palette)
                    nextPrayerHero(palette: palette)
                    quickRadioStrip(palette: palette)

                    VStack(alignment: .leading, spacing: 12) {
                        SeragSectionHeader(title: "استكشف سِراجًا مُنِيرًا", subtitle: "القرآن • السنة • الأذكار • الصوتيات", icon: "sparkles")
                        SeragBentoGrid { moduleID in
                            handleBentoTap(moduleID)
                        }
                    }

                    dailyInspirationCard(palette: palette)
                    aiQuickCard(palette: palette)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, audioManager.currentTrack != nil ? 150 : 100)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func floatingHeader(palette: SeragPalette) -> some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(palette.goldGradient)
                        .frame(width: 40, height: 40)
                    Image(systemName: "sun.and.horizon.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color(hex: "#1A0E08"))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("سِراجًا مُنِيرًا")
                        .font(SeragFont.calligraphicTitle(size: 20))
                        .foregroundStyle(palette.primaryText)
                    Text("منظمة حديث الإسلامية")
                        .font(SeragFont.caption(11))
                        .foregroundStyle(palette.gold)
                }
            }

            Spacer()

            Button {
                appState.toggleAppearanceQuick(currentScheme: colorScheme)
            } label: {
                Image(systemName: palette.isDark ? "sun.max.fill" : "moon.stars.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palette.gold)
                    .frame(width: 38, height: 38)
                    .seragGlassPill(isSelected: false)
            }
            .buttonStyle(.plain)

            Button {
                appState.navigate(to: .aiAssistant(initialPrompt: nil))
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 13, weight: .bold))
                    Text("سِراج الذكي")
                        .font(SeragFont.caption(12))
                }
                .foregroundStyle(Color(hex: "#1A0E08"))
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(Capsule().fill(palette.goldGradient))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .seragGlassCard(cornerRadius: 24)
    }

    private func nextPrayerHero(palette: SeragPalette) -> some View {
        Button {
            appState.navigate(to: .prayer)
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label(prayerService.cityName, systemImage: "location.fill")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.secondaryText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .seragGlassPill(isSelected: false)
                    Spacer()
                    Text(prayerService.hijriDateString.isEmpty ? prayerService.gregorianDateString : prayerService.hijriDateString)
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.gold)
                        .lineLimit(1)
                }

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("الصلاة القادمة")
                            .font(SeragFont.caption(12))
                            .foregroundStyle(palette.mutedText)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(prayerService.nextPrayer?.nameArabic ?? "الفجر")
                                .font(SeragFont.display(30))
                                .foregroundStyle(palette.primaryText)
                            if let t = prayerService.nextPrayer?.timeString {
                                Text(t)
                                    .font(SeragFont.subheadline(14))
                                    .foregroundStyle(palette.gold)
                            }
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("المتبقي")
                            .font(SeragFont.caption(10))
                            .foregroundStyle(palette.mutedText)
                        Text(prayerService.countdownString)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.gold)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .seragGlassPill(isSelected: true)
                }

                HStack(spacing: 6) {
                    Image(systemName: "safari.fill")
                        .foregroundStyle(palette.emerald)
                    Text("عرض جدول المواقيت واتجاه القبلة")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.secondaryText)
                    Spacer()
                    Image(systemName: "chevron.forward")
                        .font(.caption.bold())
                        .foregroundStyle(palette.gold)
                }
            }
            .padding(18)
            .seragGlassCard(cornerRadius: 26, interactive: true)
        }
        .buttonStyle(.plain)
    }

    private func quickRadioStrip(palette: SeragPalette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("بث مباشر لإذاعة القرآن الكريم", systemImage: "dot.radiowaves.left.and.right")
                    .font(SeragFont.callout(13))
                    .foregroundStyle(palette.primaryText)
                Spacer()
                Button("كل الإذاعات") {
                    appState.navigate(to: .radio)
                }
                .font(SeragFont.caption(12))
                .foregroundStyle(palette.gold)
            }

            HStack(spacing: 10) {
                ForEach(mediaService.radioStations) { station in
                    Button {
                        if let url = URL(string: station.streamURL) {
                            let track = AudioTrack(id: station.id, title: station.name, subtitle: station.subtitle, streamURL: url, kind: .radio, isLive: true)
                            audioManager.play(track: track)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: audioManager.currentTrack?.id == station.id && audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title3)
                                .foregroundStyle(station.id.contains("cairo") ? palette.gold : palette.emerald)
                            Text("إذاعة \(station.badge)")
                                .font(SeragFont.callout(13))
                                .foregroundStyle(palette.primaryText)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .seragGlassPill(isSelected: audioManager.currentTrack?.id == station.id)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .seragGlassCard(cornerRadius: 22)
    }

    private func dailyInspirationCard(palette: SeragPalette) -> some View {
        let ayahText = "اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ ۚ مَثَلُ نُورِهِ كَمِشْكَاةٍ فِيهَا مِصْبَاحٌ"
        let bookmark = BookmarkItem(id: "daily-ayah-24-35", kind: "ayah", title: "سورة النور — آية ٣٥", subtitle: "آية اليوم", content: ayahText)
        let saved = appState.isFavorite(id: bookmark.id)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("إشراقة اليوم", systemImage: "book.closed.fill")
                    .font(SeragFont.caption(12))
                    .foregroundStyle(palette.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .seragGlassPill(isSelected: true)
                Spacer()
                Text("سورة النور • ٣٥")
                    .font(SeragFont.caption(12))
                    .foregroundStyle(palette.mutedText)
            }

            Text("﴿\(ayahText)﴾")
                .font(SeragFont.quran(size: 21 * appState.arabicFontScale))
                .foregroundStyle(palette.primaryText)
                .lineSpacing(8)

            HStack(spacing: 10) {
                Button {
                    appState.toggleFavorite(bookmark)
                } label: {
                    Label(saved ? "محفوظة" : "حفظ", systemImage: saved ? "bookmark.fill" : "bookmark")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(saved ? palette.gold : palette.secondaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .seragGlassPill(isSelected: saved)
                }
                .buttonStyle(.plain)

                ShareLink(item: "﴿\(ayahText)﴾ — سورة النور\nعبر تطبيق سِراجًا منيرًا") {
                    Label("مشاركة", systemImage: "square.and.arrow.up")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.secondaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .seragGlassPill(isSelected: false)
                }
            }
        }
        .padding(18)
        .seragGlassCard(cornerRadius: 24)
    }

    private func aiQuickCard(palette: SeragPalette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SeragSectionHeader(title: "مساعد سِراج الذكي", subtitle: "اسأل عن التفسير أو صمّم دعاءً مأثورًا", icon: "sparkles")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickPrompts, id: \.title) { item in
                        Button {
                            appState.navigate(to: .aiAssistant(initialPrompt: item.prompt))
                        } label: {
                            Text(item.title)
                                .font(SeragFont.caption(12))
                                .foregroundStyle(palette.primaryText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .seragGlassPill(isSelected: false)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(16)
        .seragGlassCard(cornerRadius: 24)
    }

    private func handleBentoTap(_ id: String) {
        switch id {
        case "quran": appState.selectedTab = .quran
        case "recitations": appState.selectedTab = .recitations
        case "hadith": appState.navigate(to: .hadith)
        case "hisn": appState.navigate(to: .hisn)
        case "prayer": appState.navigate(to: .prayer)
        case "radio": appState.navigate(to: .radio)
        case "podcast": appState.navigate(to: .podcast)
        case "videos": appState.navigate(to: .videos)
        default: break
        }
    }
}
