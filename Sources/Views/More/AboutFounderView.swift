import SwiftUI
import UIKit

public struct AboutFounderView: View {
    @Environment(\.colorScheme) private var colorScheme

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 12) {
                        if UIImage(named: "founder_tarek") != nil {
                            Image("founder_tarek")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 112, height: 112)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(palette.goldGradient, lineWidth: 2.5))
                        }

                        Text("د. طارق صلاح الفارس")
                            .font(SeragFont.title(22))
                            .foregroundStyle(palette.primaryText)

                        Text("مؤسِّس منصة سِراجًا مُنِيرًا ومنظمة حديث الإسلامية")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(palette.gold)

                        Text("تجمع منصة سِراجًا مُنِيرًا بين أصالة المحتوى الإسلامي الموثّق من القرآن الكريم والتفسير والسنة النبوية والتلاوات الخاشعة، وبين هندسة التصميم العصرية بنظام Liquid Glass لخدمة المسلمين في كل مكان.")
                            .font(SeragFont.body(15))
                            .foregroundStyle(palette.secondaryText)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .seragGlassCard(cornerRadius: 26)

                    if let siteURL = URL(string: "https://www.siraj-munira.com") {
                        Link(destination: siteURL) {
                            Label("زيارة الموقع الرسمي siraj-munira.com", systemImage: "globe")
                                .font(SeragFont.headline(15))
                                .foregroundStyle(Color(hex: "#1A0E08"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Capsule().fill(palette.goldGradient))
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 140)
            }
        }
        .navigationTitle("عن سراج والمؤسس")
    }
}
