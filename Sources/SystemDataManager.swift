import Foundation
import EventKit
import HealthKit
import MediaPlayer
import UserNotifications
import AVFoundation
import WidgetKit

final class SystemDataManager: ObservableObject {
    static let shared = SystemDataManager()

    @Published var snapshot: LiveSystemSnapshot = LiveSystemSnapshot.load()
    @Published var calendarAuthorized = false
    @Published var healthAuthorized = false

    private let eventStore = EKEventStore()
    private let healthStore = HKHealthStore()
    private let synthesizer = AVSpeechSynthesizer()

    private init() {
        refreshAllIfAuthorized()
    }

    func updateBirthDate(_ date: Date) {
        snapshot.birthDate = date
        snapshot.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func refreshAllIfAuthorized() {
        let calStatus = EKEventStore.authorizationStatus(for: .event)
        if calStatus == .authorized {
            calendarAuthorized = true
            fetchTodayEvents()
        }
        refreshNowPlaying()
    }

    // MARK: - EventKit (Apple Calendar)
    func requestCalendarAccess() {
        eventStore.requestAccess(to: .event) { [weak self] granted, _ in
            DispatchQueue.main.async {
                self?.calendarAuthorized = granted
                if granted {
                    self?.fetchTodayEvents()
                }
            }
        }
    }

    func fetchTodayEvents() {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return }
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        let events = eventStore.events(matching: predicate)
            .sorted { $0.startDate < $1.startDate }
            .prefix(8)
            .map {
                CalendarEventItem(
                    id: $0.eventIdentifier ?? UUID().uuidString,
                    title: $0.title ?? "Sự kiện",
                    startDate: $0.startDate,
                    isAllDay: $0.isAllDay
                )
            }
        DispatchQueue.main.async {
            self.snapshot.todayEvents = Array(events)
            self.snapshot.save()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: - HealthKit
    func requestHealthAccess() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        var readTypes: Set<HKObjectType> = []
        if let steps = HKQuantityType.quantityType(forIdentifier: .stepCount) { readTypes.insert(steps) }
        if let dist = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) { readTypes.insert(dist) }
        if let energy = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) { readTypes.insert(energy) }
        if let hr = HKQuantityType.quantityType(forIdentifier: .heartRate) { readTypes.insert(hr) }
        if let sleep = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) { readTypes.insert(sleep) }

        healthStore.requestAuthorization(toShare: nil, read: readTypes) { [weak self] success, _ in
            DispatchQueue.main.async {
                self?.healthAuthorized = success
                if success {
                    self?.fetchHealthStats()
                }
            }
        }
    }

    func fetchHealthStats() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
            let q = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, res, _ in
                let steps = Int(res?.sumQuantity()?.doubleValue(for: .count()) ?? 0)
                DispatchQueue.main.async {
                    self?.snapshot.health.steps = steps
                    self?.snapshot.health.isAuthorized = true
                    self?.snapshot.health.updatedAt = Date()
                    self?.snapshot.save()
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
            healthStore.execute(q)
        }

        if let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
            let q = HKStatisticsQuery(quantityType: distType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, res, _ in
                let meters = res?.sumQuantity()?.doubleValue(for: .meter()) ?? 0
                DispatchQueue.main.async {
                    self?.snapshot.health.distanceKm = meters / 1000.0
                    self?.snapshot.save()
                }
            }
            healthStore.execute(q)
        }

        if let kcalType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
            let q = HKStatisticsQuery(quantityType: kcalType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, res, _ in
                let kcal = Int(res?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0)
                DispatchQueue.main.async {
                    self?.snapshot.health.activeCalories = kcal
                    self?.snapshot.save()
                }
            }
            healthStore.execute(q)
        }
    }

    // MARK: - Apple Music (MediaPlayer)
    func refreshNowPlaying() {
        let player = MPMusicPlayerController.systemMusicPlayer
        if let item = player.nowPlayingItem {
            snapshot.music = MusicSnapshot(
                title: item.title ?? "Đang phát",
                artist: item.artist ?? "Apple Music",
                isPlaying: player.playbackState == .playing,
                updatedAt: Date()
            )
            snapshot.save()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func toggleMusicPlayPause() {
        let player = MPMusicPlayerController.systemMusicPlayer
        if player.playbackState == .playing {
            player.pause()
        } else {
            player.play()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            self.refreshNowPlaying()
        }
    }

    func nextTrack() {
        MPMusicPlayerController.systemMusicPlayer.skipToNextItem()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            self.refreshNowPlaying()
        }
    }

    func previousTrack() {
        MPMusicPlayerController.systemMusicPlayer.skipToPreviousItem()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            self.refreshNowPlaying()
        }
    }

    // MARK: - Local Notifications (Focus Timer / Kids Timer / Medication)
    func scheduleTimerNotification(title: String, body: String, seconds: Int) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
            let req = UNNotificationRequest(identifier: "needgets_timer_\(UUID().uuidString)", content: content, trigger: trigger)
            center.add(req)
        }
    }

    // MARK: - Speech (Vocab Card)
    func speakEnglish(_ text: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.46
        synthesizer.speak(utterance)
    }
}
