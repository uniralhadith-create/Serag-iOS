import SafariServices
import SwiftUI

private struct SafariPlayerSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

public struct VideosView: View {
    @Environment(\.colorScheme) private var colorScheme
    private let service = MediaFeedsService.shared
    @State private var showShorts = false
    @State private var selectedURL: URL?

    private var displayedVideos: [VideoItem] {
        service.videos.filter { $0.isShort == showShorts }
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack {
            SeragAmbientBackground()

            ScrollView {
                VStack(spacing: 14) {
                    HStack(spacing: 10) {
                        Button { showShorts = false } label: {
                            Text("فيديوهات طويلة")
                                .font(SeragFont.callout(13))
                                .foregroundStyle(!showShorts ? palette.gold : palette.secondaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .seragGlassPill(isSelected: !showShorts)
                        }
                        .buttonStyle(.plain)

                        Button { showShorts = true } label: {
                            Text("مقاطع قصيرة Shorts")
                                .font(SeragFont.callout(13))
                                .foregroundStyle(showShorts ? palette.gold : palette.secondaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .seragGlassPill(isSelected: showShorts)
                        }
                        .buttonStyle(.plain)
                    }

                    if service.isLoadingVideos {
                        ForEach(0..<3, id: \.self) { _ in SeragShimmerView().frame(height: 200) }
                    } else if displayedVideos.isEmpty {
                        Text("لا توجد مقاطع في هذا القسم حاليًا.")
                            .font(SeragFont.body(14))
                            .foregroundStyle(palette.mutedText)
                            .padding(32)
                    } else {
                        ForEach(displayedVideos) { vid in
                            Button {
                                selectedURL = vid.watchURL
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    ZStack {
                                        AsyncImage(url: vid.thumbnailURL) { img in
                                            img.resizable().scaledToFill()
                                        } placeholder: {
                                            Rectangle().fill(palette.glassTint)
                                        }
                                        .frame(height: 190)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: 50))
                                            .foregroundStyle(.white.opacity(0.92))
                                            .shadow(radius: 10)
                                    }

                                    Text(vid.title)
                                        .font(SeragFont.headline(15))
                                        .foregroundStyle(palette.primaryText)
                                        .multilineTextAlignment(.leading)
                                }
                                .padding(12)
                                .seragGlassCard(cornerRadius: 22, interactive: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 140)
            }
            .refreshable { await service.fetchVideosIfNeeded(force: true) }
        }
        .navigationTitle("مكتبة الفيديوهات")
        .task { await service.fetchVideosIfNeeded() }
        .sheet(isPresented: Binding(get: { selectedURL != nil }, set: { if !$0 { selectedURL = nil } })) {
            if let url = selectedURL {
                SafariPlayerSheet(url: url).ignoresSafeArea()
            }
        }
    }
}
