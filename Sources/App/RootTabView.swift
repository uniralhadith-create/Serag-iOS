import SwiftUI

struct RootTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    private let audioPlayer = AudioPlayerManager.shared

    var body: some View {
        @Bindable var state = appState
        let palette = SeragPalette.resolve(for: colorScheme)

        ZStack(alignment: .bottom) {
            TabView(selection: $state.selectedTab) {
                tabStack(for: .home) { HomeView() }
                    .tabItem { Label(SeragTab.home.title, systemImage: SeragTab.home.systemImage) }
                    .tag(SeragTab.home)

                tabStack(for: .quran) { QuranHomeView() }
                    .tabItem { Label(SeragTab.quran.title, systemImage: SeragTab.quran.systemImage) }
                    .tag(SeragTab.quran)

                tabStack(for: .recitations) { RecitersView() }
                    .tabItem { Label(SeragTab.recitations.title, systemImage: SeragTab.recitations.systemImage) }
                    .tag(SeragTab.recitations)

                tabStack(for: .community) { CommunityView() }
                    .tabItem { Label(SeragTab.community.title, systemImage: SeragTab.community.systemImage) }
                    .tag(SeragTab.community)

                tabStack(for: .more) { MoreHubView() }
                    .tabItem { Label(SeragTab.more.title, systemImage: SeragTab.more.systemImage) }
                    .tag(SeragTab.more)
            }
            .tint(palette.gold)

            if audioPlayer.currentTrack != nil {
                MiniPlayerBar()
                    .padding(.horizontal, 12)
                    .padding(.bottom, 56)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let toast = appState.toastMessage {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(palette.gold)
                    Text(toast)
                        .font(SeragFont.callout(13))
                        .foregroundStyle(palette.primaryText)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .seragGlassPill(isSelected: true)
                .padding(.bottom, audioPlayer.currentTrack != nil ? 128 : 72)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(99)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: audioPlayer.currentTrack?.id)
        .sheet(isPresented: $state.showFullPlayer) {
            FullAudioPlayerView()
                .environment(appState)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(appState.appearance.colorScheme)
        }
    }

    @ViewBuilder
    private func tabStack<Root: View>(for tab: SeragTab, @ViewBuilder root: () -> Root) -> some View {
        NavigationStack(path: appState.pathBinding(for: tab)) {
            root()
                .navigationDestination(for: SeragDestination.self) { destination in
                    destinationView(for: destination)
                }
        }
    }

    @ViewBuilder
    private func destinationView(for destination: SeragDestination) -> some View {
        switch destination {
        case .hadith:
            HadithView()
        case .hisn:
            HisnView()
        case .tasbih:
            TasbihView()
        case .prayer:
            PrayerView()
        case .qibla:
            QiblaCompassView()
        case .radio:
            RadioView()
        case .podcast:
            PodcastView()
        case .videos:
            VideosView()
        case .aiAssistant(let initialPrompt):
            SeragAIView(initialPrompt: initialPrompt)
        case .favorites:
            FavoritesHistoryView()
        case .settings:
            SettingsView()
        case .aboutFounder:
            AboutFounderView()
        case .surahReader(let surahNumber, let surahName):
            SurahReaderView(surahNumber: surahNumber, surahName: surahName)
        case .reciterDetail(let reciterKey):
            if let reciter = RecitersCatalog.reciter(id: reciterKey) {
                ReciterDetailView(reciter: reciter)
            } else {
                RecitersView()
            }
        }
    }
}
