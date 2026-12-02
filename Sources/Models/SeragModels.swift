import Foundation

// MARK: - Arabic Formatting Helpers

public enum SeragArabicFormat: Sendable {
    private static let arabicDigits: [Character: Character] = [
        "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
        "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
    ]

    public static func toArabicDigits(_ value: String) -> String {
        String(value.map { arabicDigits[$0] ?? $0 })
    }

    public static func toArabicDigits(_ number: Int) -> String {
        toArabicDigits(String(number))
    }

    public static func compactCount(_ number: Int) -> String {
        if number >= 1_000_000 {
            let v = String(format: "%.1f", Double(number) / 1_000_000.0).replacingOccurrences(of: ".0", with: "")
            return "\(toArabicDigits(v)) مليون"
        } else if number >= 1_000 {
            let v = String(format: "%.1f", Double(number) / 1_000.0).replacingOccurrences(of: ".0", with: "")
            return "\(toArabicDigits(v)) ألف"
        }
        return toArabicDigits(number)
    }

    public static func relativeDate(_ date: Date, relativeTo reference: Date = .now) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: reference)
    }

    public static func normalizeArabic(_ input: String) -> String {
        guard !input.isEmpty else { return "" }
        var result = ""
        result.reserveCapacity(input.count)
        var prevSpace = true
        for scalar in input.unicodeScalars {
            let v = scalar.value
            if (0x0610...0x061A).contains(v) || (0x064B...0x065F).contains(v) || v == 0x0670 || (0x06D6...0x06ED).contains(v) || v == 0x0640 {
                continue
            }
            if CharacterSet.whitespacesAndNewlines.contains(scalar) {
                if !prevSpace { result.append(" "); prevSpace = true }
                continue
            }
            prevSpace = false
            switch scalar {
            case "\u{0623}", "\u{0625}", "\u{0622}", "\u{0671}": result.append("\u{0627}")
            case "\u{0624}": result.append("\u{0648}")
            case "\u{0626}": result.append("\u{064A}")
            case "\u{0629}": result.append("\u{0647}")
            case "\u{0649}": result.append("\u{064A}")
            default: result.unicodeScalars.append(scalar)
            }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Quran Models

public struct Surah: Codable, Identifiable, Hashable, Sendable {
    public let number: Int
    public let name: String
    public let englishName: String
    public let englishNameTranslation: String
    public let numberOfAyahs: Int
    public let revelationType: String

    public var id: Int { number }
    public var isMeccan: Bool {
        let lower = revelationType.lowercased()
        return lower == "meccan" || lower == "مكية"
    }
    public var revelationArabic: String { isMeccan ? "مكية" : "مدنية" }
    public var arabicNumber: String { SeragArabicFormat.toArabicDigits(number) }
    public var ayahCountArabic: String { "\(SeragArabicFormat.toArabicDigits(numberOfAyahs)) آية" }
    public var displaysBismillah: Bool { number != 9 }
}

public struct Ayah: Codable, Identifiable, Hashable, Sendable {
    public let number: Int
    public let numberInSurah: Int
    public let text: String
    public let juz: Int
    public let page: Int
    public var surahNumber: Int?
    public var tafsirText: String?

    public var id: Int { number }
    public var arabicNumberInSurah: String { SeragArabicFormat.toArabicDigits(numberInSurah) }
}

// MARK: - Reciters Models

public enum ReciterSchool: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case all = "الكل"
    case haramain = "الحرمين"
    case egyptian = "المدرسة المصرية"
    case contemporary = "أصوات معاصرة"

    public var id: String { rawValue }

    public var iconName: String {
        switch self {
        case .all: return "sparkles"
        case .haramain: return "building.columns.fill"
        case .egyptian: return "music.mic"
        case .contemporary: return "waveform"
        }
    }
}

public struct Reciter: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let country: String
    public let serverURL: String
    public let surahCount: Int
    public let photoAssetName: String
    public let bio: String
    public let school: ReciterSchool
    public let missingSurahs: Set<Int>

    public func hasSurah(_ surah: Int) -> Bool {
        (1...114).contains(surah) && !missingSurahs.contains(surah)
    }

    public func audioURL(forSurah surah: Int) -> URL? {
        guard hasSurah(surah) else { return nil }
        let base = serverURL.hasSuffix("/") ? serverURL : "\(serverURL)/"
        return URL(string: "\(base)\(String(format: "%03d.mp3", surah))")
    }
}

public struct AyahReciter: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let subtitle: String
    public let everyAyahFolder: String

    public func ayahAudioURL(surah: Int, ayah: Int) -> URL? {
        guard (1...114).contains(surah), ayah >= 1 else { return nil }
        let folder = everyAyahFolder.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return URL(string: "https://everyayah.com/data/\(folder)/\(String(format: "%03d%03d.mp3", surah, ayah))")
    }
}

// MARK: - Hadith Models

public struct HadithBook: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let author: String
    public let total: Int
}

public struct HadithItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let bookKey: String
    public let bookTitle: String
    public let hadithNumber: String
    public let arabText: String
    public let chapter: String?
    public let grade: String?

    public var shareText: String {
        "«\(arabText)»\n\n— \(bookTitle) • حديث رقم \(hadithNumber)\nعبر تطبيق سِراجًا منيرًا"
    }
}

// MARK: - Hisn Al-Muslim Models

public struct DhikrItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let text: String
    public let repeatCount: Int
    public let countLabel: String
    public let reference: String
}

public struct HisnCategory: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let iconName: String
    public let description: String
    public let adhkar: [DhikrItem]
}

// MARK: - Prayer Models

public enum PrayerKind: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case fajr = "Fajr"
    case sunrise = "Sunrise"
    case dhuhr = "Dhuhr"
    case asr = "Asr"
    case maghrib = "Maghrib"
    case isha = "Isha"

    public var id: String { rawValue }

    public var arabicName: String {
        switch self {
        case .fajr: return "الفجر"
        case .sunrise: return "الشروق"
        case .dhuhr: return "الظهر"
        case .asr: return "العصر"
        case .maghrib: return "المغرب"
        case .isha: return "العشاء"
        }
    }

    public var iconName: String {
        switch self {
        case .fajr: return "moon.haze.fill"
        case .sunrise: return "sunrise.fill"
        case .dhuhr: return "sun.max.fill"
        case .asr: return "sun.min.fill"
        case .maghrib: return "sunset.fill"
        case .isha: return "moon.stars.fill"
        }
    }
}

public struct PrayerTimeEntry: Codable, Identifiable, Hashable, Sendable {
    public let kind: PrayerKind
    public let nameArabic: String
    public let timeString: String
    public let date: Date?
    public let iconName: String
    public var isNotificationEnabled: Bool

    public var id: String { kind.rawValue }
}

// MARK: - Media Models (Radio, Podcast, Videos)

public struct RadioStation: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let subtitle: String
    public let streamURL: String
    public let iconName: String
    public let badge: String
}

public struct PodcastEpisode: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let pubDate: String
    public let duration: String
    public let audioURL: String
    public let artworkURL: String?
}

public struct VideoItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let youtubeId: String
    public let category: String
    public let isShort: Bool
    public let duration: String?
    public let channelName: String?

    public var thumbnailURL: URL? {
        guard !youtubeId.isEmpty else { return nil }
        return URL(string: "https://i.ytimg.com/vi/\(youtubeId)/hqdefault.jpg")
    }

    public var watchURL: URL? {
        guard !youtubeId.isEmpty else { return nil }
        return URL(string: isShort ? "https://www.youtube.com/shorts/\(youtubeId)" : "https://www.youtube.com/watch?v=\(youtubeId)")
    }
}

// MARK: - Community & AI Models

public struct CommunityAccount: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let handle: String
    public let bio: String
    public let isVerified: Bool
    public let isOfficial: Bool
    public let avatarAssetName: String?
    public let avatarURL: String?
    public let followersCount: Int

    public var formattedHandle: String {
        handle.hasPrefix("@") ? handle : "@\(handle)"
    }
}

public struct CommunityPost: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let authorId: String
    public let authorName: String
    public let authorHandle: String
    public let authorVerified: Bool
    public let authorAvatarAsset: String?
    public let text: String
    public let imageURL: String?
    public let createdAt: Date
    public var likesCount: Int
    public var commentsCount: Int
    public var isLiked: Bool
    public var isBookmarked: Bool

    public var shareURL: URL {
        URL(string: "https://www.siraj-munira.com/post/\(id)") ?? URL(string: "https://www.siraj-munira.com/#community")!
    }
}

public struct CommunityComment: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let authorName: String
    public let text: String
    public let createdAt: Date
}

public struct AIMessage: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let isUser: Bool
    public var text: String
    public let timestamp: Date
    public let taskTag: String?

    public init(id: UUID = UUID(), isUser: Bool, text: String, timestamp: Date = .now, taskTag: String? = nil) {
        self.id = id
        self.isUser = isUser
        self.text = text
        self.timestamp = timestamp
        self.taskTag = taskTag
    }
}

// MARK: - Audio Track & User Library

public enum AudioTrackKind: String, CaseIterable, Codable, Hashable, Sendable {
    case surah
    case ayah
    case radio
    case podcast

    public var arabicLabel: String {
        switch self {
        case .surah: return "تلاوة قرآنية"
        case .ayah: return "تلاوة آية"
        case .radio: return "بث مباشر"
        case .podcast: return "بودكاست"
        }
    }
}

public struct AudioTrack: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let streamURL: URL
    public let artworkAssetName: String?
    public let artworkURL: URL?
    public let kind: AudioTrackKind
    public let isLive: Bool
    public let surahNumber: Int?
    public let reciterKey: String?

    public init(
        id: String,
        title: String,
        subtitle: String,
        streamURL: URL,
        artworkAssetName: String? = nil,
        artworkURL: URL? = nil,
        kind: AudioTrackKind = .surah,
        isLive: Bool = false,
        surahNumber: Int? = nil,
        reciterKey: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.streamURL = streamURL
        self.artworkAssetName = artworkAssetName
        self.artworkURL = artworkURL
        self.kind = kind
        self.isLive = isLive
        self.surahNumber = surahNumber
        self.reciterKey = reciterKey
    }
}

public struct BookmarkItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let kind: String // "ayah", "hadith", "recitation", "post"
    public let title: String
    public let subtitle: String
    public let content: String
    public let createdAt: Date

    public init(id: String, kind: String, title: String, subtitle: String, content: String, createdAt: Date = .now) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.content = content
        self.createdAt = createdAt
    }
}

public struct HistoryEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let kind: String
    public let timestamp: Date

    public init(id: String, title: String, subtitle: String, kind: String, timestamp: Date = .now) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.kind = kind
        self.timestamp = timestamp
    }
}
