import Foundation
import Observation

private struct HadithAPIEnvelope: Decodable, Sendable {
    struct PagePayload: Decodable, Sendable {
        struct Record: Decodable, Sendable {
            struct BookObj: Decodable, Sendable { let bookName: String? }
            struct ChapterObj: Decodable, Sendable { let chapterArabic: String? }
            let id: String?
            let hadithArabic: String?
            let text: String?
            let book: BookObj?
            let bookName: String?
            let chapter: ChapterObj?
            let chapterName: String?
            let hadithNumber: String?
            let number: String?
            let grade: String?
        }
        let data: [Record]
        let page: Int?
        let hasMore: Bool?
    }
    let hadiths: PagePayload?
}

@Observable
@MainActor
public final class HadithService {
    public static let shared = HadithService()

    public static let canonicalBooks: [HadithBook] = [
        HadithBook(id: "sahih-bukhari", title: "صحيح البخاري", author: "الإمام محمد بن إسماعيل البخاري", total: 7277),
        HadithBook(id: "sahih-muslim", title: "صحيح مسلم", author: "الإمام مسلم بن الحجاج", total: 7459),
        HadithBook(id: "abu-dawood", title: "سنن أبي داود", author: "الإمام أبو داود السجستاني", total: 5276),
        HadithBook(id: "al-tirmidhi", title: "جامع الترمذي", author: "الإمام أبو عيسى الترمذي", total: 4053),
        HadithBook(id: "sunan-nasai", title: "سنن النسائي", author: "الإمام أحمد بن شعيب النسائي", total: 5768),
        HadithBook(id: "ibn-e-majah", title: "سنن ابن ماجه", author: "الإمام محمد بن ماجه القزويني", total: 4345)
    ]

    public private(set) var hadiths: [HadithItem] = HadithService.offlineCurated
    public var selectedBookKey: String? = nil
    public var searchQuery: String = ""
    public private(set) var currentPage: Int = 1
    public private(set) var hasMore: Bool = true
    public private(set) var isLoading: Bool = false
    public private(set) var isLoadingMore: Bool = false

    private var loadedOnce = false

    private init() {}

    public func loadIfNeeded() async {
        guard !loadedOnce else { return }
        await fetch(page: 1, reset: true)
    }

    public func selectBook(_ key: String?) async {
        selectedBookKey = key
        await fetch(page: 1, reset: true)
    }

    public func performSearch(_ query: String) async {
        searchQuery = query
        await fetch(page: 1, reset: true)
    }

    public func loadMore() async {
        guard hasMore, !isLoading, !isLoadingMore else { return }
        await fetch(page: currentPage + 1, reset: false)
    }

    private func fetch(page: Int, reset: Bool) async {
        if reset { isLoading = true } else { isLoadingMore = true }
        defer { isLoading = false; isLoadingMore = false }

        var comps = URLComponents(string: "https://www.siraj-munira.com/api/hadith")
        comps?.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "book", value: selectedBookKey ?? "all"),
            URLQueryItem(name: "value", value: searchQuery.trimmingCharacters(in: .whitespacesAndNewlines))
        ]
        guard let url = comps?.url else { return }

        do {
            let (data, resp) = try await URLSession.shared.data(from: url)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw URLError(.badServerResponse) }
            let env = try JSONDecoder().decode(HadithAPIEnvelope.self, from: data)
            guard let payload = env.hadiths else { throw URLError(.cannotParseResponse) }

            let mapped: [HadithItem] = payload.data.compactMap { rec in
                let txt = (rec.hadithArabic ?? rec.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !txt.isEmpty else { return nil }
                let bTitle = rec.bookName ?? rec.book?.bookName ?? "الكتب الستة"
                let num = rec.hadithNumber ?? rec.number ?? "—"
                return HadithItem(
                    id: rec.id ?? "h-\(selectedBookKey ?? "all")-\(num)-\(abs(txt.hashValue))",
                    bookKey: selectedBookKey ?? "all",
                    bookTitle: bTitle,
                    hadithNumber: num,
                    arabText: txt,
                    chapter: rec.chapterName ?? rec.chapter?.chapterArabic,
                    grade: rec.grade
                )
            }
            if reset {
                hadiths = mapped.isEmpty ? filterOffline() : mapped
            } else {
                let existing = Set(hadiths.map(\.id))
                hadiths.append(contentsOf: mapped.filter { !existing.contains($0.id) })
            }
            currentPage = payload.page ?? page
            hasMore = payload.hasMore ?? false
            loadedOnce = true
        } catch {
            if reset {
                hadiths = filterOffline()
                hasMore = false
            }
        }
    }

    private func filterOffline() -> [HadithItem] {
        let q = SeragArabicFormat.normalizeArabic(searchQuery)
        return Self.offlineCurated.filter { item in
            let bookOK = selectedBookKey == nil || item.bookKey == selectedBookKey
            let queryOK = q.isEmpty || SeragArabicFormat.normalizeArabic(item.arabText).contains(q)
            return bookOK && queryOK
        }
    }

    public static let offlineCurated: [HadithItem] = [
        HadithItem(id: "off-1", bookKey: "sahih-bukhari", bookTitle: "صحيح البخاري", hadithNumber: "1", arabText: "عَنْ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى».", chapter: "كتاب بدء الوحي", grade: "صحيح"),
        HadithItem(id: "off-2", bookKey: "sahih-bukhari", bookTitle: "صحيح البخاري", hadithNumber: "10", arabText: "عَنْ عَبْدِ اللَّهِ بْنِ عَمْرٍو رَضِيَ اللَّهُ عَنْهُمَا عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «المُسْلِمُ مَنْ سَلِمَ المُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ، وَالمُهَاجِرُ مَنْ هَجَرَ مَا نَهَى اللَّهُ عَنْهُ».", chapter: "كتاب الإيمان", grade: "صحيح"),
        HadithItem(id: "off-3", bookKey: "sahih-bukhari", bookTitle: "صحيح البخاري", hadithNumber: "13", arabText: "عَنْ أَنَسٍ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ».", chapter: "كتاب الإيمان", grade: "صحيح"),
        HadithItem(id: "off-4", bookKey: "sahih-muslim", bookTitle: "صحيح مسلم", hadithNumber: "55", arabText: "عَنْ تَمِيمٍ الدَّارِيِّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «الدِّينُ النَّصِيحَةُ». قُلْنَا: لِمَنْ؟ قَالَ: «لِلَّهِ وَلِكِتَابِهِ وَلِرَسُولِهِ وَلِأَئِمَّةِ الْمُسْلِمِينَ وَعَامَّتِهِمْ».", chapter: "كتاب الإيمان", grade: "صحيح"),
        HadithItem(id: "off-5", bookKey: "sahih-muslim", bookTitle: "صحيح مسلم", hadithNumber: "223", arabText: "عَنْ أَبِي مَالِكٍ الأَشْعَرِيِّ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «الطُّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلَأُ الْمِيزَانَ، وَالصَّلَاةُ نُورٌ، وَالصَّدَقَةُ بُرْهَانٌ، وَالصَّبْرُ ضِيَاءٌ».", chapter: "كتاب الطهارة", grade: "صحيح"),
        HadithItem(id: "off-6", bookKey: "sahih-muslim", bookTitle: "صحيح مسلم", hadithNumber: "2699", arabText: "قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا، سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ».", chapter: "كتاب الذكر والدعاء", grade: "صحيح")
    ]
}
