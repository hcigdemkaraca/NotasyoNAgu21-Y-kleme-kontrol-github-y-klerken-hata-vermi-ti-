//
//  NotasyoNApp.swift
//  NotasyoN
//
//  Created by Hatice Çiğdem Karaca on 13.08.2025.
//

import SwiftUI
import UserNotifications

@main
struct NotasyoNApp: App {
    @State private var showSplash = true
    
    init() {
        setupNotificationCategories()
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation(.easeOut(duration: 0.3)) { showSplash = false }
                }
            }
        }
    }
    
    private func setupNotificationCategories() {
        let categories: Set<UNNotificationCategory> = [
            .studyReminder,
            .goalCheck,
            .achievement
        ]
        
        let notificationCenter = UNUserNotificationCenter.current()
        notificationCenter.setNotificationCategories(categories)
        notificationCenter.delegate = NotificationDelegate.shared
    }
}

// MARK: - Notification Delegate
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, ObservableObject {
    static let shared = NotificationDelegate()
    
    private override init() {
        super.init()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        if let action = userInfo["action"] as? String, action == "stopStudySession" {
            // Send notification to stop study session
            NotificationCenter.default.post(name: NSNotification.Name("StopStudySessionFromWidget"), object: nil)
        }
        
        completionHandler()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound])
    }
}
