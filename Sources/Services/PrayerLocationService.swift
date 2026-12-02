import CoreLocation
import Foundation
import Observation
import UserNotifications

private struct AladhanResponseDTO: Decodable, Sendable {
    struct DataBlock: Decodable, Sendable {
        struct Timings: Decodable, Sendable {
            let Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha: String
        }
        struct DateBlock: Decodable, Sendable {
            struct Hijri: Decodable, Sendable {
                struct Month: Decodable, Sendable { let ar: String }
                struct Weekday: Decodable, Sendable { let ar: String }
                let day: String
                let year: String
                let month: Month
                let weekday: Weekday
            }
            let hijri: Hijri
        }
        let timings: Timings
        let date: DateBlock
    }
    let data: DataBlock
}

@Observable
@MainActor
public final class PrayerLocationService: NSObject, CLLocationManagerDelegate {
    public static let shared = PrayerLocationService()

    public static let cairoCoord = CLLocationCoordinate2D(latitude: 30.0444, longitude: 31.2357)
    public static let kaabaCoord = CLLocationCoordinate2D(latitude: 21.4225, longitude: 39.8262)

    public private(set) var coordinate: CLLocationCoordinate2D = PrayerLocationService.cairoCoord
    public private(set) var cityName: String = "القاهرة، مصر"
    public private(set) var hijriDateString: String = ""
    public private(set) var gregorianDateString: String = ""
    public private(set) var prayers: [PrayerTimeEntry] = []
    public private(set) var nextPrayer: PrayerTimeEntry?
    public private(set) var countdownString: String = "--:--:--"
    public private(set) var qiblaBearing: Double = 136.1
    public private(set) var distanceToKaabaKm: Double = 1285.0
    public private(set) var deviceHeading: Double = 0.0
    public private(set) var isLoading: Bool = false
    public var calculationMethod: Int = 5 {
        didSet { Task { await fetchPrayerTimes() } }
    }
    public var enabledNotifications: Set<PrayerKind> = [.fajr, .dhuhr, .asr, .maghrib, .isha]

    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var timerTask: Task<Void, Never>?

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        locationManager.headingFilter = 1.0
        updateQiblaMetrics()
        updateGregorianDate()
        startCountdownLoop()
        Task { await fetchPrayerTimes() }
    }

    public func requestLocation() {
        let status = locationManager.authorizationStatus
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.requestLocation()
        }
    }

    public func startCompass() {
        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }
    }

    public func stopCompass() {
        if CLLocationManager.headingAvailable() {
            locationManager.stopUpdatingHeading()
        }
    }

    public func fetchPrayerTimes() async {
        isLoading = true
        defer { isLoading = false }
        var comps = URLComponents(string: "https://api.aladhan.com/v1/timings")
        comps?.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.5f", coordinate.latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.5f", coordinate.longitude)),
            URLQueryItem(name: "method", value: "\(calculationMethod)")
        ]
        guard let url = comps?.url else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(AladhanResponseDTO.self, from: data)
            let t = decoded.data.timings
            let h = decoded.data.date.hijri
            hijriDateString = "\(h.weekday.ar)، \(SeragArabicFormat.toArabicDigits(h.day)) \(h.month.ar) \(SeragArabicFormat.toArabicDigits(h.year)) هـ"

            let rawPairs: [(PrayerKind, String)] = [
                (.fajr, t.Fajr), (.sunrise, t.Sunrise), (.dhuhr, t.Dhuhr),
                (.asr, t.Asr), (.maghrib, t.Maghrib), (.isha, t.Isha)
            ]
            prayers = rawPairs.map { kind, raw in
                let clean = raw.components(separatedBy: " ").first ?? raw
                let d = Self.parseTime(clean)
                return PrayerTimeEntry(
                    kind: kind,
                    nameArabic: kind.arabicName,
                    timeString: d.map(Self.format12h) ?? clean,
                    date: d,
                    iconName: kind.iconName,
                    isNotificationEnabled: enabledNotifications.contains(kind)
                )
            }
            recomputeNextPrayer()
        } catch {}
    }

    public func toggleNotification(for kind: PrayerKind) async {
        let center = UNUserNotificationCenter.current()
        if enabledNotifications.contains(kind) {
            enabledNotifications.remove(kind)
            center.removePendingNotificationRequests(withIdentifiers: ["serag.adhan.\(kind.rawValue)"])
        } else {
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            if granted {
                enabledNotifications.insert(kind)
                if let entry = prayers.first(where: { $0.kind == kind }), let date = entry.date {
                    let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                    let content = UNMutableNotificationContent()
                    content.title = "حان الآن موعد صلاة \(kind.arabicName)"
                    content.body = "حيّ على الصلاة • سِراجًا منيرًا"
                    content.sound = .default
                    let req = UNNotificationRequest(identifier: "serag.adhan.\(kind.rawValue)", content: content, trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: true))
                    try? await center.add(req)
                }
            }
        }
        prayers = prayers.map { p in
            var copy = p
            copy.isNotificationEnabled = enabledNotifications.contains(p.kind)
            return copy
        }
    }

    private func startCountdownLoop() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.recomputeNextPrayer()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func recomputeNextPrayer() {
        let now = Date()
        guard !prayers.isEmpty else { return }
        if let upcoming = prayers.first(where: { ($0.date ?? .distantPast) > now }) {
            nextPrayer = upcoming
            if let target = upcoming.date {
                let diff = max(0, Int(target.timeIntervalSince(now)))
                countdownString = String(format: "%02d:%02d:%02d", diff / 3600, (diff % 3600) / 60, diff % 60)
            }
        } else if let fajr = prayers.first, let fajrDate = fajr.date,
                  let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: fajrDate) {
            nextPrayer = fajr
            let diff = max(0, Int(tomorrow.timeIntervalSince(now)))
            countdownString = String(format: "%02d:%02d:%02d", diff / 3600, (diff % 3600) / 60, diff % 60)
        }
    }

    private func updateQiblaMetrics() {
        let lat1 = coordinate.latitude * .pi / 180
        let lon1 = coordinate.longitude * .pi / 180
        let lat2 = Self.kaabaCoord.latitude * .pi / 180
        let lon2 = Self.kaabaCoord.longitude * .pi / 180
        let dLon = lon2 - lon1
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        qiblaBearing = (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)

        let a = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let b = CLLocation(latitude: Self.kaabaCoord.latitude, longitude: Self.kaabaCoord.longitude)
        distanceToKaabaKm = a.distance(from: b) / 1000.0
    }

    private func updateGregorianDate() {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateFormat = "d MMMM yyyy"
        gregorianDateString = f.string(from: Date())
    }

    private static func parseTime(_ hhmm: String) -> Date? {
        let parts = hhmm.split(separator: ":").compactMap { Int($0) }
        guard parts.count >= 2 else { return nil }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: Date())
    }

    private static func format12h(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateFormat = "h:mm a"
        return f.string(from: date)
    }

    public nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor [weak self] in
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self?.locationManager.requestLocation()
            }
        }
    }

    public nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        let lat = loc.coordinate.latitude, lng = loc.coordinate.longitude
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
            self.updateQiblaMetrics()
            if let place = try? await self.geocoder.reverseGeocodeLocation(CLLocation(latitude: lat, longitude: lng), preferredLocale: Locale(identifier: "ar")).first {
                let city = place.locality ?? place.administrativeArea ?? "موقعك الحالي"
                let country = place.country ?? ""
                self.cityName = country.isEmpty ? city : "\(city)، \(country)"
            }
            await self.fetchPrayerTimes()
        }
    }

    public nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let deg = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        Task { @MainActor [weak self] in
            self?.deviceHeading = deg
        }
    }

    public nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
