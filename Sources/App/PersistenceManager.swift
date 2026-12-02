import Foundation

public struct PersistenceSnapshot: Sendable {
    public let appearance: AppAppearance
    public let arabicFontScale: Double
    public let favorites: [BookmarkItem]
    public let recentHistory: [HistoryEntry]
}

public actor PersistenceManager {
    public static let shared = PersistenceManager()

    private enum Key {
        static let favorites = "serag.v1.favorites"
        static let history = "serag.v1.history"
        static let appearance = "serag.v1.appearance"
        static let fontScale = "serag.v1.fontScale"
        static let groqKey = "serag.v1.groqApiKey"
    }

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    public nonisolated static func loadInitialSnapshot() -> PersistenceSnapshot {
        let defaults = UserDefaults.standard
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let appearance = defaults.string(forKey: Key.appearance).flatMap(AppAppearance.init(rawValue:)) ?? .system
        let rawScale = defaults.double(forKey: Key.fontScale)
        let fontScale = rawScale > 0 ? rawScale : 1.0
        let favorites = defaults.data(forKey: Key.favorites).flatMap { try? decoder.decode([BookmarkItem].self, from: $0) } ?? []
        let history = defaults.data(forKey: Key.history).flatMap { try? decoder.decode([HistoryEntry].self, from: $0) } ?? []

        return PersistenceSnapshot(appearance: appearance, arabicFontScale: fontScale, favorites: favorites, recentHistory: history)
    }

    public func saveAppearance(_ value: AppAppearance) {
        UserDefaults.standard.set(value.rawValue, forKey: Key.appearance)
    }

    public func saveArabicFontScale(_ scale: Double) {
        UserDefaults.standard.set(scale, forKey: Key.fontScale)
    }

    public func saveFavorites(_ items: [BookmarkItem]) {
        if let data = try? encoder.encode(items) {
            UserDefaults.standard.set(data, forKey: Key.favorites)
        }
    }

    public func saveRecentHistory(_ items: [HistoryEntry]) {
        if let data = try? encoder.encode(items) {
            UserDefaults.standard.set(data, forKey: Key.history)
        }
    }

    public nonisolated static func loadCustomGroqKey() -> String {
        UserDefaults.standard.string(forKey: Key.groqKey) ?? ""
    }

    public nonisolated static func saveCustomGroqKey(_ key: String) {
        UserDefaults.standard.set(key.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Key.groqKey)
    }
}
