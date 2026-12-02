import SwiftUI
import UIKit

public struct AccountProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    public let account: CommunityAccount
    public let posts: [CommunityPost]

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 10) {
                        if let asset = account.avatarAssetName, UIImage(named: asset) != nil {
                            Image(asset)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 94, height: 94)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(palette.goldGradient, lineWidth: 2.5))
                        } else {
                            Circle()
                                .fill(palette.gold.opacity(0.2))
                                .frame(width: 94, height: 94)
                                .overlay(Image(systemName: "person.fill").font(.largeTitle).foregroundStyle(palette.gold))
                        }

                        HStack(spacing: 6) {
                            Text(account.name)
                                .font(SeragFont.title(21))
                                .foregroundStyle(palette.primaryText)
                            if account.isVerified {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(palette.gold)
                            }
                        }

                        Text(account.formattedHandle)
                            .font(SeragFont.caption(13))
                            .foregroundStyle(palette.gold)

                        Text(account.bio)
                            .font(SeragFont.body(14))
                            .foregroundStyle(palette.secondaryText)
                            .multilineTextAlignment(.center)

                        Text("\(SeragArabicFormat.compactCount(account.followersCount)) متابع")
                            .font(SeragFont.callout(13))
                            .foregroundStyle(palette.primaryText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .seragGlassPill(isSelected: true)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .seragGlassCard(cornerRadius: 24)

                    ForEach(posts) { post in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(post.text)
                                .font(SeragFont.body(15))
                                .foregroundStyle(palette.primaryText)
                                .lineSpacing(5)
                            Text(SeragArabicFormat.relativeDate(post.createdAt))
                                .font(SeragFont.caption(11))
                                .foregroundStyle(palette.mutedText)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .seragGlassCard(cornerRadius: 20)
                    }
                }
                .padding(16)
            }
            .background(SeragAmbientBackground())
            .navigationTitle("الصفحة الرسمية")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
