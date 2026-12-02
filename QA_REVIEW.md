# مراجعة الجودة والتدقيق البرمجي — Serag iOS (Swift 6.0 / Liquid Glass)

- [x] **Swift 6.0 Strict Concurrency**: جميع النماذج `Sendable` وجميع الخدمات `@Observable @MainActor` مع عزل `nonisolated` آمن لـ `CLLocationManagerDelegate` و `AVPlayer` observers.
- [x] **Native Liquid Glass Opt-In**: تم ضبط `UIDesignRequiresCompatibility = false` في `Resources/Info.plist` واستخدام `#available(iOS 26.0, *)` مع `.glassEffect` و `GlassEffectContainer`.
- [x] **الأصول الحقيقية المدمجة**: تم نسخ وتوليد أيقونة التطبيق `1024x1024` وجميع صور القراء الـ 18 وصور الحسابات الرسمية الثلاثة وصورة المؤسس داخل `Resources/Assets.xcassets`.
- [x] **توافق البناء السحابي**: ملف `.github/workflows/build-ipa.yml` مضبوط على `macos-15` مع `timeout-minutes: 30` و `HOMEBREW_NO_AUTO_UPDATE=1` و `CODE_SIGNING_ALLOWED=NO`.
