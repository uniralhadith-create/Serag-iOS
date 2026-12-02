import Foundation
import Observation

@Observable
@MainActor
public final class CommunityService {
    public static let shared = CommunityService()

    public private(set) var accounts: [CommunityAccount] = CommunityService.officialAccounts
    public private(set) var posts: [CommunityPost] = CommunityService.defaultPosts
    public private(set) var commentsByPost: [String: [CommunityComment]] = [:]
    public private(set) var isLoading: Bool = false

    private var loadedOnce = false

    private init() {}

    public func fetchFeedIfNeeded(force: Bool = false) async {
        guard force || !loadedOnce, !isLoading else { return }
        isLoading = true
        defer { isLoading = false; loadedOnce = true }

        guard let url = URL(string: "https://firestore.googleapis.com/v1/projects/siraj-munira-videos/databases/(default)/documents/posts?pageSize=30") else { return }
        do {
            let (data, resp) = try await URLSession.shared.data(from: url)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let docs = root["documents"] as? [[String: Any]] else { return }

            let parsed: [CommunityPost] = docs.compactMap { doc in
                guard let fields = doc["fields"] as? [String: [String: Any]] else { return nil }
                func str(_ k: String) -> String { (fields[k]?["stringValue"] as? String) ?? "" }
                func intVal(_ k: String) -> Int {
                    if let s = fields[k]?["integerValue"] as? String, let i = Int(s) { return i }
                    return 0
                }
                let text = str("text")
                guard !text.isEmpty else { return nil }
                let namePath = (doc["name"] as? String) ?? UUID().uuidString
                let docId = namePath.components(separatedBy: "/").last ?? UUID().uuidString
                let handle = str("handle").isEmpty ? "siraj" : str("handle")
                let avatarAsset: String? = handle.contains("tarek") ? "community_tarek" : (handle.contains("hadith") ? "community_hadith" : "community_siraj")
                return CommunityPost(
                    id: docId,
                    authorId: str("accountId").isEmpty ? handle : str("accountId"),
                    authorName: str("name").isEmpty ? "سراج" : str("name"),
                    authorHandle: handle,
                    authorVerified: true,
                    authorAvatarAsset: avatarAsset,
                    text: text,
                    imageURL: str("imageUrl").isEmpty ? nil : str("imageUrl"),
                    createdAt: Date(),
                    likesCount: max(0, intVal("likesCount")),
                    commentsCount: max(0, intVal("commentsCount")),
                    isLiked: false,
                    isBookmarked: false
                )
            }
            if !parsed.isEmpty {
                posts = parsed
            }
        } catch {}
    }

    public func toggleLike(postID: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[idx].isLiked.toggle()
        posts[idx].likesCount += posts[idx].isLiked ? 1 : -1
    }

    public func addComment(postID: String, authorName: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let comment = CommunityComment(id: UUID().uuidString, authorName: authorName, text: trimmed, createdAt: .now)
        commentsByPost[postID, default: []].insert(comment, at: 0)
        if let idx = posts.firstIndex(where: { $0.id == postID }) {
            posts[idx].commentsCount += 1
        }
    }

    public static let officialAccounts: [CommunityAccount] = [
        CommunityAccount(id: "a_tarek", name: "د. طارق الفارس", handle: "dr_tarek_alfares", bio: "مؤسِّس منظمة حديث الإسلامية • الرئيس التنفيذي لمنظومة Hadith AI وشركة UNIRAL", isVerified: true, isOfficial: true, avatarAssetName: "community_tarek", avatarURL: nil, followersCount: 12400),
        CommunityAccount(id: "a_hadith", name: "منظمة حديث الإسلامية", handle: "hadith_org", bio: "المنظمة الأم لمنصة سِراجًا مُنِيرًا — نخدم المعرفة الإسلامية بابتكار تقني رصين", isVerified: true, isOfficial: true, avatarAssetName: "community_hadith", avatarURL: nil, followersCount: 8600),
        CommunityAccount(id: "a_siraj", name: "سراج", handle: "siraj", bio: "الحساب الرسمي لمنصة سِراجًا مُنِيرًا — كل جديد المنصة والتلاوات والمجتمع", isVerified: true, isOfficial: true, avatarAssetName: "community_siraj", avatarURL: nil, followersCount: 15200)
    ]

    public static let defaultPosts: [CommunityPost] = [
        CommunityPost(id: "welcome-1", authorId: "a_siraj", authorName: "سراج", authorHandle: "siraj", authorVerified: true, authorAvatarAsset: "community_siraj", text: "مرحبًا بكم في تطبيق سِراجًا مُنِيرًا الجديد بتصميم Liquid Glass — القرآن الكريم والتفسير، 18 قارئًا، موسوعة الكتب الستة، حصن المسلم، مواقيت الصلاة وبوصلة القبلة في تجربة واحدة متكاملة.", imageURL: nil, createdAt: Date().addingTimeInterval(-3600 * 3), likesCount: 148, commentsCount: 12, isLiked: false, isBookmarked: false),
        CommunityPost(id: "welcome-2", authorId: "a_tarek", authorName: "د. طارق الفارس", authorHandle: "dr_tarek_alfares", authorVerified: true, authorAvatarAsset: "community_tarek", text: "هدفنا في منظمة حديث الإسلامية أن نجمع بين أصالة المحتوى الشرعي الموثّق وأحدث ما وصلت إليه هندسة التصميم والتقنية، ليكون الوصول إلى القرآن والسنة يسيرًا لكل مسلم.", imageURL: nil, createdAt: Date().addingTimeInterval(-3600 * 18), likesCount: 234, commentsCount: 19, isLiked: false, isBookmarked: false),
        CommunityPost(id: "welcome-3", authorId: "a_hadith", authorName: "منظمة حديث الإسلامية", authorHandle: "hadith_org", authorVerified: true, authorAvatarAsset: "community_hadith", text: "يمكنك الآن البحث الفوري في 34,178 حديثًا نبويًا من الكتب الستة (البخاري، مسلم، أبو داود، الترمذي، النسائي، ابن ماجه) مع التطبيع العربي الدقيق وشرح الأحاديث عبر مساعد سراج الذكي.", imageURL: nil, createdAt: Date().addingTimeInterval(-3600 * 40), likesCount: 189, commentsCount: 8, isLiked: false, isBookmarked: false)
    ]
}
