import Foundation
import Observation
import SwiftUI

public enum SeragTab: Int, CaseIterable, Identifiable, Hashable, Sendable {
    case home
    case quran
    case recitations
    case community
    case more

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .home: return "الرئيسية"
        case .quran: return "القرآن"
        case .recitations: return "التلاوات"
        case .community: return "المجتمع"
        case .more: return "المزيد"
        }
    }

    public var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .quran: return "book.closed.fill"
        case .recitations: return "waveform"
        case .community: return "person.3.fill"
        case .more: return "square.grid.2x2.fill"
        }
    }
}

public enum SeragDestination: Hashable, Sendable {
    case hadith
    case hisn
    case tasbih
    case prayer
    case qibla
    case radio
    case podcast
    case videos
    case aiAssistant(initialPrompt: String?)
    case favorites
    case settings
    case aboutFounder
    case surahReader(surahNumber: Int, surahName: String)
    case reciterDetail(reciterKey: String)
}

public enum AppAppearance: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case dark
    case light

    public var id: String { rawValue }

    public var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }

    public var displayName: String {
        switch self {
        case .system: return "تلقائي حسب النظام"
        case .dark: return "الوضع الداكن الملكي"
        case .light: return "الوضع الفاتح العاجي"
        }
    }

    public var iconName: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .dark: return "moon.stars.fill"
        case .light: return "sun.max.fill"
        }
    }
}

@Observable
@MainActor
public final class AppState {
    public var selectedTab: SeragTab = .home
    private var tabPaths: [SeragTab: NavigationPath] = [:]

    public var appearance: AppAppearance {
        didSet {
            let val = appearance
            Task { await PersistenceManager.shared.saveAppearance(val) }
        }
    }

    public var arabicFontScale: Double {
        didSet {
            let clamped = min(max(arabicFontScale, 0.85), 1.6)
            if arabicFontScale != clamped { arabicFontScale = clamped; return }
            Task { await PersistenceManager.shared.saveArabicFontScale(clamped) }
        }
    }

    public var favorites: [BookmarkItem]
    public var recentHistory: [HistoryEntry]
    public var showFullPlayer: Bool = false
    public var toastMessage: String?

    private var toastTask: Task<Void, Never>?

    public init() {
        let snap = PersistenceManager.loadInitialSnapshot()
        self.appearance = snap.appearance
        self.arabicFontScale = snap.arabicFontScale
        self.favorites = snap.favorites
        self.recentHistory = snap.recentHistory
    }

    public func pathBinding(for tab: SeragTab) -> Binding<NavigationPath> {
        Binding(
            get: { self.tabPaths[tab] ?? NavigationPath() },
            set: { self.tabPaths[tab] = $0 }
        )
    }

    public func navigate(to destination: SeragDestination, in tab: SeragTab? = nil) {
        let targetTab = tab ?? selectedTab
        if selectedTab != targetTab {
            selectedTab = targetTab
        }
        var path = tabPaths[targetTab] ?? NavigationPath()
        path.append(destination)
        tabPaths[targetTab] = path
    }

    public func toggleAppearanceQuick(currentScheme: ColorScheme) {
        if appearance == .dark || (appearance == .system && currentScheme == .dark) {
            appearance = .light
        } else {
            appearance = .dark
        }
    }

    public func toggleFavorite(_ item: BookmarkItem) {
        if let idx = favorites.firstIndex(where: { $0.id == item.id }) {
            favorites.remove(at: idx)
            showToast("تمت الإزالة من المحفوظات")
        } else {
            favorites.insert(item, at: 0)
            showToast("تم الحفظ في مكتبتك")
        }
        let snapshot = favorites
        Task { await PersistenceManager.shared.saveFavorites(snapshot) }
    }

    public func isFavorite(id: String) -> Bool {
        favorites.contains { $0.id == id }
    }

    public func addHistory(_ entry: HistoryEntry) {
        recentHistory.removeAll { $0.id == entry.id }
        recentHistory.insert(entry, at: 0)
        if recentHistory.count > 40 {
            recentHistory.removeLast(recentHistory.count - 40)
        }
        let snapshot = recentHistory
        Task { await PersistenceManager.shared.saveRecentHistory(snapshot) }
    }

    public func clearHistory() {
        recentHistory.removeAll()
        Task { await PersistenceManager.shared.saveRecentHistory([]) }
        showToast("تم مسح سجل التصفح")
    }

    public func showToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            toastMessage = message
        }
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.3))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self?.toastMessage = nil
            }
        }
    }

    public func openDeepLink(_ url: URL) {
        let host = (url.host ?? "").lowercased()
        let path = url.pathComponents.filter { $0 != "/" }.map { $0.lowercased() }
        let route = host.isEmpty ? (path.first ?? "") : host

        switch route {
        case "quran", "tafsir": selectedTab = .quran
        case "recitations", "reciters": selectedTab = .recitations
        case "community", "post", "page": selectedTab = .community
        case "hadith", "ahadith": navigate(to: .hadith, in: .home)
        case "hisn": navigate(to: .hisn, in: .more)
        case "tasbih": navigate(to: .tasbih, in: .more)
        case "prayer": navigate(to: .prayer, in: .more)
        case "qibla": navigate(to: .qibla, in: .more)
        case "radio": navigate(to: .radio, in: .more)
        case "podcast": navigate(to: .podcast, in: .more)
        case "videos": navigate(to: .videos, in: .more)
        case "ai": navigate(to: .aiAssistant(initialPrompt: nil), in: .home)
        case "player": showFullPlayer = true
        default: selectedTab = .home
        }
    }
}
