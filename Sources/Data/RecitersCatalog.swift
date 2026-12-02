import Foundation

public enum RecitersCatalog: Sendable {
    public static let all: [Reciter] = [
        Reciter(id: "mishary", name: "مشاري راشد العفاسي", country: "الكويت", serverURL: "https://server8.mp3quran.net/afs/", surahCount: 114, photoAssetName: "reciter_mishary", bio: "قارئ ومجوّد كويتي، إمام وخطيب الجامع الكبير في الكويت، حاصل على إجازات في القراءات من طريق الشاطبية والدرة، ويُعد من أشهر الأصوات القرآنية عالميًا.", school: .contemporary, missingSurahs: []),
        Reciter(id: "yasser", name: "ياسر الدوسري", country: "السعودية", serverURL: "https://server11.mp3quran.net/yasser/", surahCount: 114, photoAssetName: "reciter_yasser", bio: "إمام وخطيب المسجد الحرام بمكة المكرمة، يحمل درجة الدكتوراه من كلية الشريعة بالرياض، وتميّز بتلاواته الخاشعة المؤثرة.", school: .haramain, missingSurahs: []),
        Reciter(id: "islam_sobhi", name: "إسلام صبحي", country: "مصر", serverURL: "https://server14.mp3quran.net/islam/Rewayat-Hafs-A-n-Assem/", surahCount: 109, photoAssetName: "reciter_islam_sobhi", bio: "قارئ مصري من الجيل الجديد، لمع اسمه بصوته العذب وأدائه الهادئ المؤثر بين الشباب في العالم العربي.", school: .contemporary, missingSurahs: [37, 39, 40, 45, 65]),
        Reciter(id: "fares", name: "فارس عباد", country: "السعودية", serverURL: "https://server8.mp3quran.net/frs_a/", surahCount: 114, photoAssetName: "reciter_fares", bio: "قارئ بارز درس القرآن الكريم بالقراءات على يد كبار المشايخ، ويتميز بحلاوة صوته وقوة نفسه في التلاوة.", school: .contemporary, missingSurahs: []),
        Reciter(id: "hazza", name: "هزاع البلوشي", country: "الإمارات", serverURL: "https://server11.mp3quran.net/hazza/", surahCount: 92, photoAssetName: "reciter_hazza", bio: "قارئ إماراتي مميز، تأثر بكبار القراء ويتميز صوته بالنبرة الخاشعة المؤثرة التي تلامس القلوب.", school: .contemporary, missingSurahs: [2, 3, 4, 5, 7, 9, 10, 11, 16, 23, 24, 26, 27, 28, 48, 58, 59, 60, 62, 64, 65, 66]),
        Reciter(id: "abdulbasit", name: "عبد الباسط عبد الصمد", country: "مصر", serverURL: "https://server7.mp3quran.net/basit/", surahCount: 114, photoAssetName: "reciter_abdulbasit", bio: "العلامة المصري عبد الباسط عبد الصمد (1927 - 1988م)، لُقّب بصوت السماء وأسطورة التلاوة، وما زالت مدرسته التجويدية تُدرَّس حتى اليوم.", school: .egyptian, missingSurahs: []),
        Reciter(id: "maher", name: "ماهر المعيقلي", country: "السعودية", serverURL: "https://server12.mp3quran.net/maher/Almusshaf-Al-Mojawwad/", surahCount: 114, photoAssetName: "reciter_maher", bio: "إمام وخطيب المسجد الحرام بمكة المكرمة وسابقًا إمام المسجد النبوي الشريف، يحمل الدكتوراه من جامعة أم القرى.", school: .haramain, missingSurahs: []),
        Reciter(id: "saad", name: "سعد الغامدي", country: "السعودية", serverURL: "https://server7.mp3quran.net/s_gmd/", surahCount: 114, photoAssetName: "reciter_saad", bio: "قارئ سعودي من مدينة الدمام، له مصاحف مرتلة ومجودة انتشرت في أنحاء العالم الإسلامي.", school: .haramain, missingSurahs: []),
        Reciter(id: "nasser", name: "ناصر القطامي", country: "السعودية", serverURL: "https://server6.mp3quran.net/qtm/", surahCount: 114, photoAssetName: "reciter_nasser", bio: "قارئ سعودي من الأصوات الخاشعة المؤثرة، وتحظى تلاواته بانتشار واسع في أنحاء العالم.", school: .contemporary, missingSurahs: []),
        Reciter(id: "ajmi", name: "أحمد العجمي", country: "السعودية", serverURL: "https://server10.mp3quran.net/ajm/", surahCount: 114, photoAssetName: "reciter_ajmi", bio: "قارئ سعودي من الأحساء، حفظ القرآن مبكرًا وتلقى القراءات، واشتهر بتلاواته المؤثرة في التراويح.", school: .contemporary, missingSurahs: []),
        Reciter(id: "lohaidan", name: "محمد اللحيدان", country: "السعودية", serverURL: "https://server8.mp3quran.net/lhdan/", surahCount: 114, photoAssetName: "reciter_lohaidan", bio: "قارئ سعودي من الأصوات الخاشعة المعبرة المنتشرة على نطاق واسع بين محبي التلاوات الهادئة.", school: .contemporary, missingSurahs: []),
        Reciter(id: "minshawi", name: "محمد صديق المنشاوي", country: "مصر", serverURL: "https://server10.mp3quran.net/minsh/", surahCount: 114, photoAssetName: "reciter_minshawi", bio: "القارئ المصري الكبير محمد صديق المنشاوي (1920 - 1969م)، أحد أعظم من قرأ القرآن الكريم في القرن العشرين بصوته الخاشع الباكي.", school: .egyptian, missingSurahs: []),
        Reciter(id: "hussary", name: "محمود خليل الحصري", country: "مصر", serverURL: "https://server13.mp3quran.net/husr/", surahCount: 114, photoAssetName: "reciter_hussary", bio: "الشيخ محمود خليل الحصري (1917 - 1980م)، شيخ المقارئ المصرية ومرجع معتمد في ضبط التلاوة وعلم القراءات.", school: .egyptian, missingSurahs: []),
        Reciter(id: "mustafa", name: "مصطفى إسماعيل", country: "مصر", serverURL: "https://server8.mp3quran.net/mustafa/Almusshaf-Al-Mojawwad/", surahCount: 114, photoAssetName: "reciter_mustafa", bio: "الشيخ مصطفى إسماعيل (1905 - 1978م)، سيد المقرئين وشيخ المقارئ المصرية، برع في التلاوة والمقامات القرآنية.", school: .egyptian, missingSurahs: []),
        Reciter(id: "mousa", name: "عبدالله الموسى", country: "السعودية", serverURL: "https://server14.mp3quran.net/mousa/Rewayat-Hafs-A-n-Assem/", surahCount: 114, photoAssetName: "reciter_mousa", bio: "قارئ سعودي من الجيل الصاعد، لمع اسمه بروائع تلاواته الخاشعة في مساجد الرياض.", school: .contemporary, missingSurahs: []),
        Reciter(id: "raad", name: "رعد محمد الكردي", country: "العراق", serverURL: "https://cdn.mp3quran.net/audio/raad-kurdi/r1/", surahCount: 114, photoAssetName: "reciter_raad", bio: "قارئ كردي عراقي من مدينة دهوك، هزّ صوته مشاعر الملايين حول العالم بتلاواته الخاشعة.", school: .contemporary, missingSurahs: []),
        Reciter(id: "badr", name: "بدر التركي", country: "السعودية", serverURL: "https://cdn.mp3quran.net/audio/badr-turki/r1/", surahCount: 114, photoAssetName: "reciter_badr", bio: "إمام وخطيب الحرم المكي الشريف، حاصل على إجازة في القراءات العشر، ويُعرف بصوته العذب الخاشع.", school: .haramain, missingSurahs: []),
        Reciter(id: "ayyub", name: "محمد أيوب", country: "السعودية", serverURL: "https://server8.mp3quran.net/ayyub/", surahCount: 114, photoAssetName: "reciter_ayyub", bio: "إمام المسجد النبوي الشريف سابقًا، تميّز بصوته الندي وتلاوته الحجازية الخاشعة التي ارتبطت بقلوب الملايين.", school: .haramain, missingSurahs: [])
    ]

    public static let surahNamesArabic: [String] = [
        "الفاتحة", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام",
        "الأعراف", "الأنفال", "التوبة", "يونس", "هود", "يوسف",
        "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف",
        "مريم", "طه", "الأنبياء", "الحج", "المؤمنون", "النور",
        "الفرقان", "الشعراء", "النمل", "القصص", "العنكبوت", "الروم",
        "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس",
        "الصافات", "ص", "الزمر", "غافر", "فصلت", "الشورى",
        "الزخرف", "الدخان", "الجاثية", "الأحقاف", "محمد", "الفتح",
        "الحجرات", "ق", "الذاريات", "الطور", "النجم", "القمر",
        "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة",
        "الصف", "الجمعة", "المنافقون", "التغابن", "الطلاق", "التحريم",
        "الملك", "القلم", "الحاقة", "المعارج", "نوح", "الجن",
        "المزمل", "المدثر", "القيامة", "الإنسان", "المرسلات", "النبأ",
        "النازعات", "عبس", "التكوير", "الانفطار", "المطففين", "الانشقاق",
        "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد",
        "الشمس", "الليل", "الضحى", "الشرح", "التين", "العلق",
        "القدر", "البينة", "الزلزلة", "العاديات", "القارعة", "التكاثر",
        "العصر", "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر",
        "الكافرون", "النصر", "المسد", "الإخلاص", "الفلق", "الناس"
    ]

    public static func reciter(id: String) -> Reciter? {
        all.first { $0.id == id }
    }

    public static func surahName(for number: Int) -> String {
        guard (1...surahNamesArabic.count).contains(number) else { return "سورة \(number)" }
        return surahNamesArabic[number - 1]
    }

    public static func availableSurahNumbers(for reciter: Reciter) -> [Int] {
        (1...114).filter { reciter.hasSurah($0) }
    }

    public static func track(for reciter: Reciter, surahNumber: Int) -> AudioTrack? {
        guard let url = reciter.audioURL(forSurah: surahNumber) else { return nil }
        return AudioTrack(
            id: "recitation_\(reciter.id)_\(surahNumber)",
            title: "سورة \(surahName(for: surahNumber))",
            subtitle: reciter.name,
            streamURL: url,
            artworkAssetName: reciter.photoAssetName,
            kind: .surah,
            isLive: false,
            surahNumber: surahNumber,
            reciterKey: reciter.id
        )
    }

    public static func queue(for reciter: Reciter) -> [AudioTrack] {
        availableSurahNumbers(for: reciter).compactMap { track(for: reciter, surahNumber: $0) }
    }
}
