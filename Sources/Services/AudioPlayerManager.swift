import AVFoundation
import Foundation
import MediaPlayer
import Observation
import UIKit

@Observable
@MainActor
public final class AudioPlayerManager {
    public static let shared = AudioPlayerManager()
    public static let supportedRates: [Float] = [0.75, 1.0, 1.25, 1.5, 2.0]
    public static let sleepTimerPresets: [Int] = [15, 30, 45, 60]

    public private(set) var currentTrack: AudioTrack?
    public private(set) var queue: [AudioTrack] = []
    public private(set) var currentIndex: Int = 0
    public private(set) var isPlaying: Bool = false
    public private(set) var isBuffering: Bool = false
    public private(set) var currentTime: Double = 0
    public private(set) var duration: Double = 0
    public private(set) var playbackRate: Float = 1.0
    public private(set) var sleepTimerMinutes: Int?
    public private(set) var sleepTimerRemaining: Int?
    public var errorMessage: String?

    public var progress: Double {
        guard duration.isFinite, duration > 0 else { return 0 }
        return min(max(currentTime / duration, 0), 1)
    }

    public var hasNext: Bool { currentIndex + 1 < queue.count }
    public var hasPrevious: Bool { currentIndex > 0 }

    private let player: AVPlayer = {
        let p = AVPlayer()
        p.automaticallyWaitsToMinimizeStalling = true
        return p
    }()
    private var timeObserverToken: Any?
    private var statusObservation: NSKeyValueObservation?
    private var itemStatusObservation: NSKeyValueObservation?
    private var endObserver: NSObjectProtocol?
    private var sleepTimerTask: Task<Void, Never>?

    private init() {
        configureRemoteCommands()
        installTimeObserver()
        observePlayerStatus()
    }

    public func play(track: AudioTrack, queue: [AudioTrack] = []) {
        errorMessage = nil
        if !queue.isEmpty {
            self.queue = queue
            if let idx = queue.firstIndex(where: { $0.id == track.id }) {
                self.currentIndex = idx
            } else {
                self.queue.insert(track, at: 0)
                self.currentIndex = 0
            }
        } else {
            self.queue = [track]
            self.currentIndex = 0
        }
        loadAndPlay(track)
    }

    public func togglePlayPause() {
        guard let track = currentTrack else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            activateSession()
            player.playImmediately(atRate: track.isLive ? 1.0 : playbackRate)
            isPlaying = true
        }
        updateNowPlaying()
    }

    public func seek(to seconds: Double) {
        guard let track = currentTrack, !track.isLive else { return }
        let clamped = min(max(seconds, 0), max(duration, seconds))
        currentTime = clamped
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        updateNowPlaying()
    }

    public func skipForward(_ seconds: Double = 15) {
        seek(to: currentTime + seconds)
    }

    public func skipBackward(_ seconds: Double = 15) {
        seek(to: currentTime - seconds)
    }

    public func playNext() {
        guard hasNext else { return }
        currentIndex += 1
        loadAndPlay(queue[currentIndex])
    }

    public func playPrevious() {
        if let track = currentTrack, !track.isLive, currentTime > 3 {
            seek(to: 0)
            return
        }
        guard hasPrevious else { return }
        currentIndex -= 1
        loadAndPlay(queue[currentIndex])
    }

    public func setPlaybackRate(_ rate: Float) {
        playbackRate = rate
        if isPlaying, let track = currentTrack, !track.isLive {
            player.rate = rate
        }
        updateNowPlaying()
    }

    public func setSleepTimer(minutes: Int?) {
        sleepTimerTask?.cancel()
        sleepTimerTask = nil
        guard let minutes, minutes > 0 else {
            sleepTimerMinutes = nil
            sleepTimerRemaining = nil
            return
        }
        sleepTimerMinutes = minutes
        sleepTimerRemaining = minutes * 60
        sleepTimerTask = Task { [weak self] in
            while let self, let rem = self.sleepTimerRemaining, rem > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self.sleepTimerRemaining = rem - 1
                if rem - 1 <= 0 {
                    self.player.pause()
                    self.isPlaying = false
                    self.sleepTimerMinutes = nil
                    self.sleepTimerRemaining = nil
                    self.updateNowPlaying()
                    return
                }
            }
        }
    }

    public func stop() {
        sleepTimerTask?.cancel()
        player.pause()
        player.replaceCurrentItem(with: nil)
        currentTrack = nil
        queue = []
        currentIndex = 0
        isPlaying = false
        isBuffering = false
        currentTime = 0
        duration = 0
        sleepTimerMinutes = nil
        sleepTimerRemaining = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    public nonisolated static func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "00:00" }
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    private func loadAndPlay(_ track: AudioTrack) {
        tearDownItemObservers()
        activateSession()
        currentTrack = track
        currentTime = 0
        duration = 0
        isBuffering = true
        errorMessage = nil

        let item = AVPlayerItem(url: track.streamURL)
        itemStatusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            let status = item.status
            let dur = item.duration.seconds
            let err = item.error?.localizedDescription
            Task { @MainActor [weak self] in
                guard let self else { return }
                if status == .readyToPlay {
                    self.isBuffering = false
                    if dur.isFinite, dur > 0, !(self.currentTrack?.isLive ?? false) {
                        self.duration = dur
                    }
                    self.updateNowPlaying()
                } else if status == .failed {
                    self.isBuffering = false
                    self.isPlaying = false
                    self.errorMessage = err ?? "تعذّر تشغيل الصوت. تحقق من الاتصال بالإنترنت."
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.hasNext {
                    self.playNext()
                } else {
                    self.isPlaying = false
                    self.updateNowPlaying()
                }
            }
        }

        player.replaceCurrentItem(with: item)
        player.playImmediately(atRate: track.isLive ? 1.0 : playbackRate)
        isPlaying = true
        updateNowPlaying()
    }

    private func tearDownItemObservers() {
        itemStatusObservation?.invalidate()
        itemStatusObservation = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
    }

    private func activateSession() {
        do {
            let s = AVAudioSession.sharedInstance()
            try s.setCategory(.playback, mode: .spokenAudio, options: [.allowAirPlay, .allowBluetoothA2DP])
            try s.setActive(true)
        } catch {}
    }

    private func installTimeObserver() {
        timeObserverToken = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            let sec = time.seconds
            Task { @MainActor [weak self] in
                guard let self, let track = self.currentTrack else { return }
                if sec.isFinite, sec >= 0 { self.currentTime = sec }
                if !track.isLive, let d = self.player.currentItem?.duration.seconds, d.isFinite, d > 0 {
                    self.duration = d
                }
            }
        }
    }

    private func observePlayerStatus() {
        statusObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] p, _ in
            let st = p.timeControlStatus
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch st {
                case .waitingToPlayAtSpecifiedRate: self.isBuffering = true
                case .playing: self.isBuffering = false; self.isPlaying = true
                case .paused: self.isBuffering = false; self.isPlaying = false
                @unknown default: break
                }
                self.updateNowPlaying()
            }
        }
    }

    private func configureRemoteCommands() {
        let cc = MPRemoteCommandCenter.shared()
        cc.playCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in if self?.isPlaying == false { self?.togglePlayPause() } }
            return .success
        }
        cc.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in if self?.isPlaying == true { self?.togglePlayPause() } }
            return .success
        }
        cc.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.togglePlayPause() }
            return .success
        }
        cc.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.playNext() }
            return .success
        }
        cc.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.playPrevious() }
            return .success
        }
    }

    private func updateNowPlaying() {
        guard let track = currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.subtitle,
            MPMediaItemPropertyAlbumTitle: "سِراجًا منيرًا",
            MPNowPlayingInfoPropertyIsLiveStream: track.isLive,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? (track.isLive ? 1.0 : Double(playbackRate)) : 0.0
        ]
        if !track.isLive {
            info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
            if duration > 0 { info[MPMediaItemPropertyPlaybackDuration] = duration }
        }
        if let asset = track.artworkAssetName, let img = UIImage(named: asset) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
