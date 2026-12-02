import Foundation

public enum HisnDataCatalog: Sendable {
    public static let tasbihPhrases: [String] = [
        "سُبْحَانَ اللَّهِ",
        "الْحَمْدُ لِلَّهِ",
        "اللَّهُ أَكْبَرُ",
        "لَا إِلَٰهَ إِلَّا اللَّهُ",
        "أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ",
        "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ"
    ]

    public static let categories: [HisnCategory] = [
        HisnCategory(
            id: "morning", title: "أذكار الصباح", iconName: "sun.max.fill",
            description: "أذكار ما بين الاستيقاظ وطلوع الشمس",
            adhkar: [
                DhikrItem(id: "m1", text: "أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه مسلم"),
                DhikrItem(id: "m2", text: "اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه الترمذي"),
                DhikrItem(id: "m3", text: "رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا وَرَسُولًا.", repeatCount: 3, countLabel: "ثلاث مرات", reference: "رواه أبو داود"),
                DhikrItem(id: "m4", text: "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.", repeatCount: 3, countLabel: "ثلاث مرات", reference: "رواه الترمذي"),
                DhikrItem(id: "m5", text: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.", repeatCount: 3, countLabel: "ثلاث مرات", reference: "رواه مسلم"),
                DhikrItem(id: "m6", text: "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ.", repeatCount: 7, countLabel: "سبع مرات", reference: "رواه البخاري")
            ]
        ),
        HisnCategory(
            id: "evening", title: "أذكار المساء", iconName: "moon.stars.fill",
            description: "أذكار ما بين العصر ومنتصف الليل",
            adhkar: [
                DhikrItem(id: "e1", text: "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه مسلم"),
                DhikrItem(id: "e2", text: "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.", repeatCount: 3, countLabel: "ثلاث مرات", reference: "رواه مسلم"),
                DhikrItem(id: "e3", text: "اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَٰذِهِ اللَّيْلَةِ: فَتْحَهَا، وَنَصْرَهَا، وَنُورَهَا، وَبَرَكَتَهَا، وَهُدَاهَا.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه مسلم"),
                DhikrItem(id: "e4", text: "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَىٰ نَبِيِّنَا مُحَمَّدٍ.", repeatCount: 10, countLabel: "عشر مرات", reference: "رواه مسلم")
            ]
        ),
        HisnCategory(
            id: "sleep", title: "أذكار النوم", iconName: "bed.double.fill",
            description: "ما يُقال عند أخذ المضجع قبل النوم",
            adhkar: [
                DhikrItem(id: "s1", text: "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه البخاري"),
                DhikrItem(id: "s2", text: "سُبْحَانَ اللَّهِ", repeatCount: 33, countLabel: "33 مرة", reference: "رواه البخاري"),
                DhikrItem(id: "s3", text: "الْحَمْدُ لِلَّهِ", repeatCount: 33, countLabel: "33 مرة", reference: "رواه البخاري"),
                DhikrItem(id: "s4", text: "اللَّهُ أَكْبَرُ", repeatCount: 34, countLabel: "34 مرة", reference: "رواه البخاري"),
                DhikrItem(id: "s5", text: "اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.", repeatCount: 3, countLabel: "ثلاث مرات", reference: "رواه أبو داود")
            ]
        ),
        HisnCategory(
            id: "waking", title: "أذكار الاستيقاظ", iconName: "sunrise.fill",
            description: "ما يُقال عند الاستيقاظ من النوم",
            adhkar: [
                DhikrItem(id: "w1", text: "الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه البخاري"),
                DhikrItem(id: "w2", text: "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه الترمذي")
            ]
        ),
        HisnCategory(
            id: "mosque", title: "أذكار المسجد", iconName: "building.columns.fill",
            description: "أذكار دخول المسجد والخروج منه",
            adhkar: [
                DhikrItem(id: "ms1", text: "بِسْمِ اللَّهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ، اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ.", repeatCount: 1, countLabel: "عند الدخول", reference: "رواه مسلم"),
                DhikrItem(id: "ms2", text: "بِسْمِ اللَّهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَىٰ رَسُولِ اللَّهِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ.", repeatCount: 1, countLabel: "عند الخروج", reference: "رواه مسلم")
            ]
        ),
        HisnCategory(
            id: "home", title: "أذكار المنزل", iconName: "house.fill",
            description: "دخول المنزل والخروج منه والطعام",
            adhkar: [
                DhikrItem(id: "hm1", text: "بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَىٰ رَبِّنَا تَوَكَّلْنَا.", repeatCount: 1, countLabel: "عند الدخول", reference: "رواه أبو داود"),
                DhikrItem(id: "hm2", text: "بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.", repeatCount: 1, countLabel: "عند الخروج", reference: "رواه أبو داود"),
                DhikrItem(id: "hm3", text: "الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَٰذَا، وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ.", repeatCount: 1, countLabel: "بعد الطعام", reference: "رواه الترمذي")
            ]
        ),
        HisnCategory(
            id: "prayer", title: "أذكار الصلاة", iconName: "hands.sparkles.fill",
            description: "أذكار ما بعد السلام من الصلاة المفروضة",
            adhkar: [
                DhikrItem(id: "p1", text: "أَسْتَغْفِرُ اللَّهَ (ثلاثًا) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.", repeatCount: 1, countLabel: "بعد السلام", reference: "رواه مسلم"),
                DhikrItem(id: "p2", text: "سُبْحَانَ اللَّهِ", repeatCount: 33, countLabel: "33 مرة", reference: "رواه مسلم"),
                DhikrItem(id: "p3", text: "الْحَمْدُ لِلَّهِ", repeatCount: 33, countLabel: "33 مرة", reference: "رواه مسلم"),
                DhikrItem(id: "p4", text: "اللَّهُ أَكْبَرُ", repeatCount: 33, countLabel: "33 مرة", reference: "رواه مسلم"),
                DhikrItem(id: "p5", text: "اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ.", repeatCount: 1, countLabel: "مرة واحدة", reference: "رواه أبو داود")
            ]
        ),
        HisnCategory(
            id: "travel", title: "أذكار السفر", iconName: "airplane",
            description: "دعاء الركوب والسفر",
            adhkar: [
                DhikrItem(id: "t1", text: "سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ.", repeatCount: 1, countLabel: "عند الركوب", reference: "رواه الترمذي"),
                DhikrItem(id: "t2", text: "اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَٰذَا الْبِرَّ وَالتَّقْوَىٰ، وَمِنَ الْعَمَلِ مَا تَرْضَىٰ، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَٰذَا وَاطْوِ عَنَّا بُعْدَهُ.", repeatCount: 1, countLabel: "عند السفر", reference: "رواه مسلم")
            ]
        ),
        HisnCategory(
            id: "general", title: "أذكار عامة", iconName: "sparkles",
            description: "جوامع الذكر والاستغفار لجميع الأوقات",
            adhkar: [
                DhikrItem(id: "g1", text: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.", repeatCount: 100, countLabel: "مائة مرة", reference: "رواه البخاري"),
                DhikrItem(id: "g2", text: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.", repeatCount: 33, countLabel: "33 مرة", reference: "رواه البخاري"),
                DhikrItem(id: "g3", text: "لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ.", repeatCount: 33, countLabel: "33 مرة", reference: "رواه الترمذي")
            ]
        )
    ]
}
