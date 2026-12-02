import SwiftUI
import UIKit

public struct CommunityView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let service = CommunityService.shared

    @State private var selectedAccount: CommunityAccount?
    @State private var commentingPost: CommunityPost?
    @State private var newCommentText = ""

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                LazyVStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        SeragSectionHeader(title: "الحسابات الرسمية الموثّقة", icon: "checkmark.seal.fill")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(service.accounts) { acc in
                                    Button {
                                        selectedAccount = acc
                                    } label: {
                                        VStack(spacing: 8) {
                                            if let asset = acc.avatarAssetName, UIImage(named: asset) != nil {
                                                Image(asset)
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 64, height: 64)
                                                    .clipShape(Circle())
                                                    .overlay(Circle().strokeBorder(palette.goldGradient, lineWidth: 2))
                                            }
                                            HStack(spacing: 4) {
                                                Text(acc.name)
                                                    .font(SeragFont.caption(12))
                                                    .foregroundStyle(palette.primaryText)
                                                    .lineLimit(1)
                                                Image(systemName: "checkmark.seal.fill")
                                                    .font(.caption2)
                                                    .foregroundStyle(palette.gold)
                                            }
                                        }
                                        .frame(width: 118)
                                        .padding(12)
                                        .seragGlassCard(cornerRadius: 20, interactive: true)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    ForEach(service.posts) { post in
                        postCard(post: post, palette: palette)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 140)
            }
            .refreshable { await service.fetchFeedIfNeeded(force: true) }
        }
        .navigationTitle("مجتمع سراج")
        .task { await service.fetchFeedIfNeeded() }
        .sheet(item: $selectedAccount) { acc in
            AccountProfileSheet(account: acc, posts: service.posts.filter { $0.authorHandle == acc.handle || $0.authorId == acc.id })
        }
        .sheet(item: $commentingPost) { post in
            commentsSheet(post: post, palette: palette)
                .presentationDetents([.medium, .large])
        }
    }

    private func postCard(post: CommunityPost, palette: SeragPalette) -> some View {
        let bookmark = BookmarkItem(id: "post-\(post.id)", kind: "post", title: post.authorName, subtitle: post.authorHandle, content: post.text)
        let saved = appState.isFavorite(id: bookmark.id)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                if let asset = post.authorAvatarAsset, UIImage(named: asset) != nil {
                    Image(asset).resizable().scaledToFill().frame(width: 42, height: 42).clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(post.authorName).font(SeragFont.headline(15)).foregroundStyle(palette.primaryText)
                        if post.authorVerified {
                            Image(systemName: "checkmark.seal.fill").font(.caption).foregroundStyle(palette.gold)
                        }
                    }
                    Text("@\(post.authorHandle) • \(SeragArabicFormat.relativeDate(post.createdAt))")
                        .font(SeragFont.caption(11))
                        .foregroundStyle(palette.mutedText)
                }
                Spacer()
            }

            Text(post.text)
                .font(SeragFont.body(15))
                .foregroundStyle(palette.primaryText)
                .lineSpacing(6)

            if let imgStr = post.imageURL, let url = URL(string: imgStr) {
                AsyncImage(url: url) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    SeragShimmerView().frame(height: 180)
                }
                .frame(maxHeight: 240)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            HStack(spacing: 16) {
                Button {
                    withAnimation(.spring(response: 0.3)) { service.toggleLike(postID: post.id) }
                } label: {
                    Label(SeragArabicFormat.compactCount(post.likesCount), systemImage: post.isLiked ? "heart.fill" : "heart")
                        .font(SeragFont.caption(13))
                        .foregroundStyle(post.isLiked ? .pink : palette.secondaryText)
                }
                .buttonStyle(.plain)

                Button {
                    commentingPost = post
                } label: {
                    Label(SeragArabicFormat.compactCount(post.commentsCount), systemImage: "bubble.right")
                        .font(SeragFont.caption(13))
                        .foregroundStyle(palette.secondaryText)
                }
                .buttonStyle(.plain)

                Button {
                    appState.toggleFavorite(bookmark)
                } label: {
                    Image(systemName: saved ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(saved ? palette.gold : palette.secondaryText)
                }
                .buttonStyle(.plain)

                Spacer()

                ShareLink(item: post.shareURL) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(palette.secondaryText)
                }
            }
        }
        .padding(16)
        .seragGlassCard(cornerRadius: 22)
    }

    private func commentsSheet(post: CommunityPost, palette: SeragPalette) -> some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        let list = service.commentsByPost[post.id] ?? []
                        if list.isEmpty {
                            Text("كن أول من يضيف تعليقًا طيبًا.")
                                .font(SeragFont.body(14))
                                .foregroundStyle(palette.mutedText)
                                .padding()
                        } else {
                            ForEach(list) { c in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(c.authorName).font(SeragFont.callout(13)).foregroundStyle(palette.gold)
                                    Text(c.text).font(SeragFont.body(14)).foregroundStyle(palette.primaryText)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .seragGlassCard(cornerRadius: 16)
                            }
                        }
                    }
                    .padding(16)
                }

                HStack(spacing: 10) {
                    TextField("اكتب تعليقًا...", text: $newCommentText)
                        .font(SeragFont.body(14))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .seragGlassPill(isSelected: false)

                    Button {
                        service.addComment(postID: post.id, authorName: "زائر سراج", text: newCommentText)
                        newCommentText = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(Color(hex: "#1A0E08"))
                            .padding(11)
                            .background(Circle().fill(palette.goldGradient))
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
            }
            .background(SeragAmbientBackground())
            .navigationTitle("التعليقات")
            .navigationBarTitleDisplayMode(.inline)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
