import Foundation
import UserNotifications

#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

class WatchConnectivityService: NSObject, ObservableObject {
    static let shared = WatchConnectivityService()
    
    @Published var isWatchAppInstalled = false
    @Published var isWatchReachable = false
    
    private override init() {
        super.init()
        
        #if canImport(WatchConnectivity)
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
        #endif
    }
    
    func sendStudyDataToWatch(_ user: User) {
        #if canImport(WatchConnectivity)
        guard WCSession.default.isReachable else {
            print("Watch is not reachable")
            return
        }
        
        let studyData: [String: Any] = [
            "dailyGoal": user.dailyStudyGoal,
            "weeklyGoal": user.weeklyStudyGoal,
            "currentStreak": user.currentStudyStreak,
            "todayStudyTime": user.thisWeekStudyTime,
            "trialDaysRemaining": user.trialDaysRemaining,
            "isPremium": user.isPremium
        ]
        
        WCSession.default.sendMessage(studyData, replyHandler: nil) { error in
            print("Error sending data to watch: \(error.localizedDescription)")
        }
        #endif
    }
    
    func sendNotificationToWatch(title: String, body: String) {
        #if canImport(WatchConnectivity)
        guard WCSession.default.isReachable else { return }
        
        let notificationData: [String: Any] = [
            "type": "notification",
            "title": title,
            "body": body,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        WCSession.default.sendMessage(notificationData, replyHandler: nil) { error in
            print("Error sending notification to watch: \(error.localizedDescription)")
        }
        #endif
    }
    
    func scheduleWatchReminders(for user: User) {
        // Schedule study reminder for watch
        scheduleStudyReminderForWatch()
        
        // Schedule goal completion notifications
        scheduleGoalNotificationsForWatch()
        
        // Schedule weekly report for watch
        scheduleWeeklyReportForWatch()
    }
    
    private func scheduleStudyReminderForWatch() {
        let content = UNMutableNotificationContent()
        content.title = "📚 NotasyoN"
        content.body = "Çalışma zamanı! Hedefine bir adım daha yaklaş."
        content.sound = .default
        content.categoryIdentifier = "STUDY_REMINDER"
        
        // Get user's preferred study time or default to 9 AM
        let calendar = Calendar.current
        let studyTime = UserDefaults.standard.object(forKey: "study_reminder_time") as? Date ?? 
                       calendar.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
        
        let components = calendar.dateComponents([.hour, .minute], from: studyTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "watch_study_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling watch study reminder: \(error)")
            }
        }
    }
    
    private func scheduleGoalNotificationsForWatch() {
        // Evening goal check notification
        let content = UNMutableNotificationContent()
        content.title = "🎯 Günlük Hedef"
        content.body = "Bugünkü çalışma hedefini kontrol et!"
        content.sound = .default
        content.categoryIdentifier = "GOAL_CHECK"
        
        var components = DateComponents()
        components.hour = 20 // 8 PM
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "watch_goal_check",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func scheduleWeeklyReportForWatch() {
        // Sunday evening weekly report
        let content = UNMutableNotificationContent()
        content.title = "📊 Haftalık Rapor"
        content.body = "Bu haftaki performansını incele ve gelecek hafta için plan yap!"
        content.sound = .default
        content.categoryIdentifier = "WEEKLY_REPORT"
        
        var components = DateComponents()
        components.weekday = 1 // Sunday
        components.hour = 19 // 7 PM
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "watch_weekly_report",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func sendAchievementToWatch(title: String, description: String) {
        #if canImport(WatchConnectivity)
        guard WCSession.default.isReachable else { return }
        
        let achievementData: [String: Any] = [
            "type": "achievement",
            "title": title,
            "description": description,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        WCSession.default.sendMessage(achievementData, replyHandler: nil) { error in
            print("Error sending achievement to watch: \(error.localizedDescription)")
        }
        #endif
        
        // Also schedule local notification for watch
        let content = UNMutableNotificationContent()
        content.title = "🏆 \(title)"
        content.body = description
        content.sound = .default
        content.categoryIdentifier = "ACHIEVEMENT"
        
        let request = UNNotificationRequest(
            identifier: "watch_achievement_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - WCSessionDelegate
#if canImport(WatchConnectivity)
extension WatchConnectivityService: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isWatchAppInstalled = session.isWatchAppInstalled
            self.isWatchReachable = session.isReachable
        }
        
        if let error = error {
            print("WC Session activation failed with error: \(error.localizedDescription)")
            return
        }
        
        print("WC Session activated with state: \(activationState.rawValue)")
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        print("WC Session did become inactive")
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        print("WC Session did deactivate")
        // Reactivate the session for iOS
        session.activate()
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchReachable = session.isReachable
        }
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        // Handle messages from watch app
        print("Received message from watch: \(message)")
        
        if let action = message["action"] as? String {
            switch action {
            case "start_study":
                // Handle study session start from watch
                NotificationCenter.default.post(name: .watchDidRequestStudyStart, object: nil)
            case "complete_goal":
                // Handle goal completion from watch
                NotificationCenter.default.post(name: .watchDidCompleteGoal, object: message)
            default:
                break
            }
        }
    }
}
#endif

// MARK: - Notification Names
extension Notification.Name {
    static let watchDidRequestStudyStart = Notification.Name("watchDidRequestStudyStart")
    static let watchDidCompleteGoal = Notification.Name("watchDidCompleteGoal")
}

// MARK: - Watch Notification Categories
extension UNNotificationCategory {
    static let studyReminder = UNNotificationCategory(
        identifier: "STUDY_REMINDER",
        actions: [
            UNNotificationAction(identifier: "START_STUDY", title: "Çalışmaya Başla", options: [.foreground]),
            UNNotificationAction(identifier: "SNOOZE", title: "10 dk Sonra Hatırlat", options: [])
        ],
        intentIdentifiers: [],
        options: []
    )
    
    static let goalCheck = UNNotificationCategory(
        identifier: "GOAL_CHECK",
        actions: [
            UNNotificationAction(identifier: "VIEW_PROGRESS", title: "İlerlememi Gör", options: [.foreground]),
            UNNotificationAction(identifier: "DISMISS", title: "Tamam", options: [])
        ],
        intentIdentifiers: [],
        options: []
    )
    
    static let achievement = UNNotificationCategory(
        identifier: "ACHIEVEMENT",
        actions: [
            UNNotificationAction(identifier: "VIEW_ACHIEVEMENT", title: "Detayları Gör", options: [.foreground])
        ],
        intentIdentifiers: [],
        options: []
    )
}
