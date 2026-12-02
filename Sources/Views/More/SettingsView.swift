import SwiftUI

public struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var groqKey: String = PersistenceManager.loadCustomGroqKey()

    public var body: some View {
        @Bindable var state = appState
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("المظهر ونظام Liquid Glass")
                            .font(SeragFont.headline(16))
                            .foregroundStyle(palette.gold)

                        ForEach(AppAppearance.allCases) { mode in
                            Button {
                                state.appearance = mode
                            } label: {
                                HStack {
                                    Image(systemName: mode.iconName).foregroundStyle(palette.gold)
                                    Text(mode.displayName).font(SeragFont.body(15)).foregroundStyle(palette.primaryText)
                                    Spacer()
                                    if state.appearance == mode {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(palette.gold)
                                    }
                                }
                                .padding(12)
                                .seragGlassPill(isSelected: state.appearance == mode)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                    .seragGlassCard(cornerRadius: 22)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("حجم الخط القرآني والحديثي")
                            .font(SeragFont.headline(16))
                            .foregroundStyle(palette.gold)

                        Slider(value: $state.arabicFontScale, in: 0.85...1.6, step: 0.05)
                            .tint(palette.gold)

                        Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                            .font(SeragFont.quran(size: 22 * state.arabicFontScale))
                            .foregroundStyle(palette.primaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .padding(16)
                    .seragGlassCard(cornerRadius: 22)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("مفتاح Groq API (اختياري)")
                            .font(SeragFont.headline(15))
                            .foregroundStyle(palette.gold)
                        SecureField("gsk_...", text: $groqKey)
                            .padding(12)
                            .seragGlassPill(isSelected: false)
                        Button("حفظ المفتاح") {
                            PersistenceManager.saveCustomGroqKey(groqKey)
                            appState.showToast("تم حفظ إعدادات الذكاء الاصطناعي")
                        }
                        .font(SeragFont.callout(13))
                        .foregroundStyle(Color(hex: "#1A0E08"))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(palette.goldGradient))
                    }
                    .padding(16)
                    .seragGlassCard(cornerRadius: 22)

                    Text("تطبيق سِراجًا مُنِيرًا — الإصدار 1.0.0 (Liquid Glass iOS 26/27)")
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.mutedText)
                }
                .padding(16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("الإعدادات")
    }
}
