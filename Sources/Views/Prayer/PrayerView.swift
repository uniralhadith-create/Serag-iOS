import SwiftUI

public struct PrayerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = PrayerLocationService.shared

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        HStack {
                            Label(service.cityName, systemImage: "location.fill")
                                .font(SeragFont.callout(13))
                                .foregroundStyle(palette.primaryText)
                            Spacer()
                            Button {
                                service.requestLocation()
                            } label: {
                                Label("تحديث الموقع", systemImage: "arrow.clockwise")
                                    .font(SeragFont.caption(12))
                                    .foregroundStyle(palette.gold)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .seragGlassPill(isSelected: false)
                            }
                            .buttonStyle(.plain)
                        }

                        Text(service.nextPrayer?.nameArabic ?? "الفجر")
                            .font(SeragFont.display(34))
                            .foregroundStyle(palette.gold)

                        Text(service.countdownString)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primaryText)

                        Text("\(service.hijriDateString) • \(service.gregorianDateString)")
                            .font(SeragFont.caption(12))
                            .foregroundStyle(palette.mutedText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .seragGlassCard(cornerRadius: 26)

                    Button {
                        appState.navigate(to: .qibla)
                    } label: {
                        HStack {
                            Image(systemName: "safari.fill")
                                .font(.title2)
                                .foregroundStyle(palette.emerald)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("بوصلة القبلة الحية")
                                    .font(SeragFont.headline(16))
                                    .foregroundStyle(palette.primaryText)
                                Text("اتجاه الكعبة: \(Int(service.qiblaBearing))° • المسافة: \(Int(service.distanceToKaabaKm)) كم")
                                    .font(SeragFont.caption(12))
                                    .foregroundStyle(palette.mutedText)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward").foregroundStyle(palette.gold)
                        }
                        .padding(16)
                        .seragGlassCard(cornerRadius: 20, interactive: true)
                    }
                    .buttonStyle(.plain)

                    VStack(spacing: 10) {
                        ForEach(service.prayers) { prayer in
                            let isNext = service.nextPrayer?.kind == prayer.kind
                            HStack(spacing: 14) {
                                Image(systemName: prayer.iconName)
                                    .font(.title3)
                                    .foregroundStyle(isNext ? palette.gold : palette.secondaryText)
                                    .frame(width: 30)

                                Text(prayer.nameArabic)
                                    .font(SeragFont.headline(16))
                                    .foregroundStyle(isNext ? palette.gold : palette.primaryText)

                                Spacer()

                                Text(prayer.timeString)
                                    .font(SeragFont.headline(16))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.primaryText)

                                Button {
                                    Task { await service.toggleNotification(for: prayer.kind) }
                                } label: {
                                    Image(systemName: prayer.isNotificationEnabled ? "bell.fill" : "bell.slash")
                                        .foregroundStyle(prayer.isNotificationEnabled ? palette.gold : palette.mutedText)
                                        .padding(8)
                                        .seragGlassPill(isSelected: prayer.isNotificationEnabled)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            .seragGlassCard(cornerRadius: 18)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("مواقيت الصلاة")
    }
}
