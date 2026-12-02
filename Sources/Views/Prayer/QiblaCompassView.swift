import SwiftUI
import UIKit

public struct QiblaCompassView: View {
    @Environment(\.colorScheme) private var colorScheme
    private let service = PrayerLocationService.shared

    private var relativeAngle: Double {
        let diff = (service.qiblaBearing - service.deviceHeading).truncatingRemainder(dividingBy: 360)
        return diff < 0 ? diff + 360 : diff
    }

    private var isAligned: Bool {
        relativeAngle <= 4 || relativeAngle >= 356
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            VStack(spacing: 24) {
                VStack(spacing: 6) {
                    Text(isAligned ? "أنت تتجه نحو القبلة الشريفة" : "أدِر الهاتف حتى يتطابق السهم الذهبي")
                        .font(SeragFont.headline(17))
                        .foregroundStyle(isAligned ? palette.emerald : palette.primaryText)
                    Text("\(service.cityName) • \(Int(service.distanceToKaabaKm)) كم إلى مكة المكرمة")
                        .font(SeragFont.caption(13))
                        .foregroundStyle(palette.mutedText)
                }
                .padding(.top, 16)

                ZStack {
                    Circle()
                        .stroke(isAligned ? palette.emerald : palette.gold.opacity(0.35), lineWidth: 3)
                        .frame(width: 270, height: 270)
                        .seragGlassCard(cornerRadius: 135)

                    // Cardinal markers rotating with compass
                    ZStack {
                        Text("ش").font(SeragFont.headline(14)).foregroundStyle(palette.gold).offset(y: -108)
                        Text("ج").font(SeragFont.caption(12)).foregroundStyle(palette.mutedText).offset(y: 108)
                        Text("ق").font(SeragFont.caption(12)).foregroundStyle(palette.mutedText).offset(x: 108)
                        Text("غ").font(SeragFont.caption(12)).foregroundStyle(palette.mutedText).offset(x: -108)
                    }
                    .rotationEffect(.degrees(-service.deviceHeading))
                    .animation(.easeOut(duration: 0.2), value: service.deviceHeading)

                    // Golden Kaaba Needle
                    VStack(spacing: 6) {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.title)
                            .foregroundStyle(isAligned ? palette.emerald : palette.gold)
                        Image(systemName: "cube.fill")
                            .font(.title2)
                            .foregroundStyle(isAligned ? palette.emerald : palette.gold)
                        Spacer()
                    }
                    .frame(height: 185)
                    .rotationEffect(.degrees(relativeAngle))
                    .animation(.easeOut(duration: 0.2), value: relativeAngle)
                }

                HStack(spacing: 14) {
                    statPill(title: "زاوية القبلة", value: "\(Int(service.qiblaBearing))°", palette: palette)
                    statPill(title: "اتجاه الهاتف", value: "\(Int(service.deviceHeading))°", palette: palette)
                }

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("بوصلة القبلة")
        .onAppear { service.startCompass() }
        .onDisappear { service.stopCompass() }
        .onChange(of: isAligned) { _, aligned in
            if aligned {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }

    private func statPill(title: String, value: String, palette: SeragPalette) -> some View {
        VStack(spacing: 4) {
            Text(title).font(SeragFont.caption(11)).foregroundStyle(palette.mutedText)
            Text(value).font(SeragFont.headline(17)).foregroundStyle(palette.gold)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .seragGlassCard(cornerRadius: 18)
    }
}
