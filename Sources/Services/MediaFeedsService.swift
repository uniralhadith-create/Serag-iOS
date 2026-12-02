import Foundation
import Observation

private final class PodcastRSSParser: NSObject, XMLParserDelegate {
    var episodes: [PodcastEpisode] = []
    private var inItem = false
    private var currentElement = ""
    private var title = ""
    private var desc = ""
    private var pubDate = ""
    private var duration = ""
    private var audioURL = ""

    func parse(data: Data) -> [PodcastEpisode] {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        return episodes
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        currentElement = elementName.lowercased()
        if currentElement == "item" {
            inItem = true
            title = ""; desc = ""; pubDate = ""; duration = ""; audioURL = ""
        } else if inItem && currentElement == "enclosure", let url = attributeDict["url"] {
            audioURL = url
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inItem else { return }
        switch currentElement {
        case "title": title += string
        case "description": desc += string
        case "pubdate": pubDate += string
        case "itunes:duration", "duration": duration += string
        default: break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName.lowercased() == "item" {
            inItem = false
            let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanAudio = audioURL.trimmingCharacters(in: .whitespacesAndNewlines)
            if !cleanTitle.isEmpty, !cleanAudio.isEmpty {
                let plainDesc = desc.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                episodes.append(PodcastEpisode(
                    id: "pod-\(episodes.count)-\(abs(cleanAudio.hashValue))",
                    title: cleanTitle,
                    description: plainDesc,
                    pubDate: pubDate.trimmingCharacters(in: .whitespacesAndNewlines),
                    duration: duration.trimmingCharacters(in: .whitespacesAndNewlines),
                    audioURL: cleanAudio,
                    artworkURL: nil
                ))
            }
        }
    }
}

@Observable
@MainActor
public final class MediaFeedsService {
    public static let shared = MediaFeedsService()

    public let radioStations: [RadioStation] = [
        RadioStation(
            id: "radio-cairo",
            name: "إذاعة القرآن الكريم — القاهرة",
            subtitle: "البث الرسمي المباشر من القاهرة على مدار الساعة",
            streamURL: "https://stream.radiojar.com/8s5u5tpdtwzuv",
            iconName: "dot.radiowaves.left.and.right",
            badge: "القاهرة"
        ),
        RadioStation(
            id: "radio-saudi",
            name: "إذاعة القرآن الكريم — السعودية",
            subtitle: "البث الرسمي المباشر من المملكة العربية السعودية",
            streamURL: "https://stream.radiojar.com/0tpy1h0kxtzuv",
            iconName: "antenna.radiowaves.left.and.right",
            badge: "السعودية"
        )
    ]

    public private(set) var episodes: [PodcastEpisode] = []
    public private(set) var videos: [VideoItem] = []
    public private(set) var isLoadingPodcast = false
    public private(set) var isLoadingVideos = false

    private init() {}

    public func fetchPodcastIfNeeded(force: Bool = false) async {
        guard force || episodes.isEmpty, !isLoadingPodcast else { return }
        isLoadingPodcast = true
        defer { isLoadingPodcast = false }
        guard let url = URL(string: "https://anchor.fm/s/110810004/podcast/rss") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let parsed = PodcastRSSParser().parse(data: data)
            if !parsed.isEmpty { episodes = parsed }
        } catch {}
    }

    public func fetchVideosIfNeeded(force: Bool = false) async {
        guard force || videos.isEmpty, !isLoadingVideos else { return }
        isLoadingVideos = true
        defer { isLoadingVideos = false }
        guard let url = URL(string: "https://siraj-munira-videos-default-rtdb.firebaseio.com/videos.json") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let json = try? JSONSerialization.jsonObject(with: data) else { return }
            var rawItems: [[String: Any]] = []
            if let dict = json as? [String: [String: Any]] {
                rawItems = Array(dict.values)
            } else if let arr = json as? [Any] {
                rawItems = arr.compactMap { $0 as? [String: Any] }
            }
            videos = rawItems.enumerated().compactMap { idx, item in
                let rawURL = (item["url"] as? String) ?? (item["youtubeId"] as? String) ?? (item["videoId"] as? String) ?? ""
                guard let ytId = Self.extractYouTubeID(from: rawURL) else { return nil }
                let title = (item["title"] as? String) ?? "مقطع مرئي من سراج"
                let typeStr = ((item["type"] as? String) ?? (item["category"] as? String) ?? "long").lowercased()
                let isShort = typeStr.contains("short") || rawURL.contains("/shorts/")
                return VideoItem(
                    id: "vid-\(idx)-\(ytId)",
                    title: title,
                    youtubeId: ytId,
                    category: isShort ? "مقاطع قصيرة" : "مرئيات مختارة",
                    isShort: isShort,
                    duration: item["duration"] as? String,
                    channelName: item["channel"] as? String ?? "منصة سِراجًا منيرًا"
                )
            }
        } catch {}
    }

    private static func extractYouTubeID(from input: String) -> String? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count == 11, trimmed.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil {
            return trimmed
        }
        let patterns = [
            "(?:youtube\\.com/watch\\?v=|youtu\\.be/|youtube\\.com/embed/|youtube\\.com/shorts/)([A-Za-z0-9_-]{11})",
            "[?&]v=([A-Za-z0-9_-]{11})"
        ]
        for pat in patterns {
            if let regex = try? NSRegularExpression(pattern: pat),
               let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
               let range = Range(match.range(at: 1), in: trimmed) {
                return String(trimmed[range])
            }
        }
        return nil
    }
}
