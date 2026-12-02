import Foundation
import Observation

private struct AlQuranSurahListDTO: Decodable, Sendable {
    let data: [Surah]
}

private struct AlQuranEditionsDTO: Decodable, Sendable {
    struct EditionBlock: Decodable, Sendable {
        struct AyahRow: Decodable, Sendable {
            let number: Int
            let numberInSurah: Int
            let text: String
            let juz: Int
            let page: Int
        }
        struct EditionMeta: Decodable, Sendable { let identifier: String }
        let ayahs: [AyahRow]
        let edition: EditionMeta
    }
    let data: [EditionBlock]
}

@Observable
@MainActor
public final class QuranService {
    public static let shared = QuranService()

    public private(set) var surahs: [Surah] = []
    public private(set) var isLoading: Bool = false
    public var selectedAyahReciter: AyahReciter

    public let ayahReciters: [AyahReciter] = [
        AyahReciter(id: "mishary", name: "مشاري العفاسي", subtitle: "إمام المسجد الكبير — الكويت", everyAyahFolder: "Alafasy_128kbps"),
        AyahReciter(id: "abdulbasit", name: "عبد الباسط عبد الصمد", subtitle: "المدرسة المصرية — مرتل", everyAyahFolder: "Abdul_Basit_Murattal_192kbps"),
        AyahReciter(id: "minshawi", name: "محمد صديق المنشاوي", subtitle: "المدرسة المصرية — مرتل", everyAyahFolder: "Minshawy_Murattal_128kbps"),
        AyahReciter(id: "maher", name: "ماهر المعيقلي", subtitle: "إمام المسجد الحرام", everyAyahFolder: "MaherAlMuaiqy128kbps"),
        AyahReciter(id: "hussary", name: "محمود خليل الحصري", subtitle: "شيخ المقارئ المصرية", everyAyahFolder: "Husary_128kbps")
    ]

    private var ayahsCache: [Int: [Ayah]] = [:]

    private init() {
        self.selectedAyahReciter = AyahReciter(id: "mishary", name: "مشاري العفاسي", subtitle: "إمام المسجد الكبير — الكويت", everyAyahFolder: "Alafasy_128kbps")
        self.surahs = Self.defaultOfflineSurahs
    }

    public func fetchSurahsIfNeeded() async {
        guard surahs.count < 114 || (surahs.first?.numberOfAyahs ?? 0) == 0, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        guard let url = URL(string: "https://api.alquran.cloud/v1/surah") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(AlQuranSurahListDTO.self, from: data)
            if !decoded.data.isEmpty {
                surahs = decoded.data
            }
        } catch {}
    }

    public func fetchAyahs(for surahNumber: Int) async -> [Ayah] {
        if let cached = ayahsCache[surahNumber] { return cached }
        guard let url = URL(string: "https://api.alquran.cloud/v1/surah/\(surahNumber)/editions/quran-uthmani,ar.muyassar") else {
            return Self.offlineFatiha
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(AlQuranEditionsDTO.self, from: data)
            guard let uthmani = decoded.data.first(where: { $0.edition.identifier == "quran-uthmani" }) ?? decoded.data.first else {
                return Self.offlineFatiha
            }
            let tafsirBlock = decoded.data.first(where: { $0.edition.identifier == "ar.muyassar" })
            let tafsirMap = Dictionary(uniqueKeysWithValues: (tafsirBlock?.ayahs ?? []).map { ($0.numberInSurah, $0.text) })

            let mapped = uthmani.ayahs.map { row in
                Ayah(
                    number: row.number,
                    numberInSurah: row.numberInSurah,
                    text: row.text,
                    juz: row.juz,
                    page: row.page,
                    surahNumber: surahNumber,
                    tafsirText: tafsirMap[row.numberInSurah]
                )
            }
            ayahsCache[surahNumber] = mapped
            return mapped
        } catch {
            return surahNumber == 1 ? Self.offlineFatiha : []
        }
    }

    private static let defaultOfflineSurahs: [Surah] = RecitersCatalog.surahNamesArabic.enumerated().map { idx, name in
        Surah(
            number: idx + 1,
            name: "سُورَةُ \(name)",
            englishName: "Surah \(idx + 1)",
            englishNameTranslation: name,
            numberOfAyahs: idx == 0 ? 7 : 0,
            revelationType: "Meccan"
        )
    }

    private static let offlineFatiha: [Ayah] = [
        Ayah(number: 1, numberInSurah: 1, text: "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ", juz: 1, page: 1, surahNumber: 1, tafsirText: "أبتدئ قراءة القرآن باسم الله مستعينًا به، الرحمن ذي الرحمة العامة، الرحيم بالمؤمنين."),
        Ayah(number: 2, numberInSurah: 2, text: "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ", juz: 1, page: 1, surahNumber: 1, tafsirText: "الثناء على الله بصفاته الكاملة وبنعمه الظاهرة والباطنة، فهو رب العالمين ومربيهم."),
        Ayah(number: 3, numberInSurah: 3, text: "ٱلرَّحْمَٰنِ ٱلرَّحِيمِ", juz: 1, page: 1, surahNumber: 1, tafsirText: "الرحمن الذي وسعت رحمته جميع الخلق، الرحيم بالمؤمنين."),
        Ayah(number: 4, numberInSurah: 4, text: "مَٰلِكِ يَوْمِ ٱلدِّينِ", juz: 1, page: 1, surahNumber: 1, tafsirText: "المتصرف وحده في يوم القيامة وهو يوم الجزاء والحساب."),
        Ayah(number: 5, numberInSurah: 5, text: "إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ", juz: 1, page: 1, surahNumber: 1, tafsirText: "نخصك وحدك بالعبادة، ونستعين بك وحدك في جميع أمورنا."),
        Ayah(number: 6, numberInSurah: 6, text: "ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ", juz: 1, page: 1, surahNumber: 1, tafsirText: "دلّنا وأرشدنا ووفقنا إلى الطريق المستقيم وهو الإسلام."),
        Ayah(number: 7, numberInSurah: 7, text: "صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ", juz: 1, page: 1, surahNumber: 1, tafsirText: "طريق النبيين والصديقين والشهداء والصالحين، غير طريق المغضوب عليهم ولا الضالين.")
    ]
}
