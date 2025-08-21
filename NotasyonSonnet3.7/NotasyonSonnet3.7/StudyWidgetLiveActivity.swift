import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

struct StudyWidget: Widget {
    let kind: String = "StudyWidget"
    
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: StudyActivityAttributes.self) { context in
            // Lock screen/banner UI for Live Activity
            StudyLiveActivityView(context: context)
        } dynamicIsland: { context in
            // Dynamic Island UI
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    StudyDynamicIslandLeading(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    StudyDynamicIslandTrailing(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    StudyDynamicIslandBottom(context: context)
                }
            } compactLeading: {
                // Compact leading UI
                Image(systemName: StudySessionType(rawValue: context.attributes.sessionType)?.icon ?? "book")
                    .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
            } compactTrailing: {
                // Compact trailing UI
                Text(formatDuration(context.state.studyDuration))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
            } minimal: {
                // Minimal UI
                Image(systemName: "timer")
                    .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
            }
        }
    }
}

// MARK: - Lock Screen View
struct StudyLiveActivityView: View {
    let context: ActivityViewContext<StudyActivityAttributes>
    
    var body: some View {
        HStack(spacing: 16) {
            // Subject icon and info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: StudySessionType(rawValue: context.attributes.sessionType)?.icon ?? "book")
                        .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                        .font(.title2)
                    
                    Text(context.attributes.subjectName)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Text(context.attributes.sessionType)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("💪 \(context.attributes.userName)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Study progress
            VStack(alignment: .trailing, spacing: 8) {
                // Duration
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatDuration(context.state.studyDuration))
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                    
                    if context.state.targetDuration > 0 {
                        Text("/ \(formatDuration(context.state.targetDuration))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Stop button
                Button(intent: StopStudyIntent()) {
                    HStack(spacing: 4) {
                        Image(systemName: "stop.fill")
                            .font(.caption2)
                        Text("Bitir")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.red)
                    .cornerRadius(12)
                }
                
                // Progress bar
                if context.state.targetDuration > 0 {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .frame(height: 6)
                                .opacity(0.3)
                                .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                            
                            Rectangle()
                                .frame(width: min(CGFloat(context.state.completionPercentage) * geometry.size.width, geometry.size.width), height: 6)
                                .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                                .animation(.linear(duration: 1), value: context.state.completionPercentage)
                        }
                        .cornerRadius(3)
                    }
                    .frame(height: 6)
                    .frame(maxWidth: 80)
                }
                
                // Status
                HStack(spacing: 4) {
                    Circle()
                        .fill(context.state.isActive ? Color.green : (context.state.currentBreak ? Color.orange : Color.gray))
                        .frame(width: 6, height: 6)
                        .scaleEffect(context.state.isActive ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: context.state.isActive)
                    
                    Text(context.state.currentBreak ? "Mola" : (context.state.isActive ? "Çalışıyor" : "Duraklatıldı"))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
}

// MARK: - Dynamic Island Views
struct StudyDynamicIslandLeading: View {
    let context: ActivityViewContext<StudyActivityAttributes>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: StudySessionType(rawValue: context.attributes.sessionType)?.icon ?? "book")
                    .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                    .font(.caption)
                
                Text(context.attributes.subjectName)
                    .font(.caption)
                    .lineLimit(1)
            }
            
            Text(context.attributes.sessionType)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

struct StudyDynamicIslandTrailing: View {
    let context: ActivityViewContext<StudyActivityAttributes>
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(formatDuration(context.state.studyDuration))
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
            
            if context.state.targetDuration > 0 {
                Text("\(Int(context.state.completionPercentage * 100))%")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct StudyDynamicIslandBottom: View {
    let context: ActivityViewContext<StudyActivityAttributes>
    
    var body: some View {
        HStack {
            // Progress bar
            if context.state.targetDuration > 0 {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .frame(height: 4)
                            .opacity(0.3)
                            .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                        
                        Rectangle()
                            .frame(width: min(CGFloat(context.state.completionPercentage) * geometry.size.width, geometry.size.width), height: 4)
                            .foregroundColor(WidgetColor.fromHex(context.attributes.subjectColor))
                            .animation(.linear(duration: 1), value: context.state.completionPercentage)
                    }
                    .cornerRadius(2)
                }
                .frame(height: 4)
            }
        }
        .padding(.horizontal, 12)
    }
}

// MARK: - Helper Functions
func formatDuration(_ duration: TimeInterval) -> String {
    let hours = Int(duration) / 3600
    let minutes = Int(duration) % 3600 / 60
    let seconds = Int(duration) % 60
    
    if hours > 0 {
        return String(format: "%d:%02d:%02d", hours, minutes, seconds)
    } else {
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Preview
#if DEBUG
struct StudyLiveActivityView_Previews: PreviewProvider {
    static let attributes = StudyActivityAttributes(
        subjectName: "Matematik",
        subjectColor: "007AFF",
        sessionType: "Ders",
        startTime: Date(),
        plannedDuration: 3600,
        userName: "Öğrenci"
    )
    
    static let contentState = StudyActivityAttributes.ContentState(
        studyDuration: 1875, // 31:15
        currentTime: Date(),
        isActive: true,
        currentBreak: false,
        targetDuration: 3600, // 1 saat
        completionPercentage: 0.52
    )
    
    static var previews: some View {
        attributes
            .previewContext(contentState, viewKind: .content)
            .previewDisplayName("Lock Screen")
        
        attributes
            .previewContext(contentState, viewKind: .dynamicIsland(.compact))
            .previewDisplayName("Dynamic Island Compact")
        
        attributes
            .previewContext(contentState, viewKind: .dynamicIsland(.expanded))
            .previewDisplayName("Dynamic Island Expanded")
    }
}
#endif

// MARK: - Stop Study Intent
@available(iOS 16.0, *)
struct StopStudyIntent: AppIntent {
    static var title: LocalizedStringResource = "Çalışmayı Bitir"
    static var description = IntentDescription("Aktif çalışma seansını sonlandırır")
    
    func perform() async throws -> some IntentResult {
        // Send notification to main app to stop the study session
        let notificationCenter = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Çalışma Seansı"
        content.body = "Widget'tan çalışma seansı sonlandırıldı"
        content.userInfo = ["action": "stopStudySession"]
        content.sound = .default
        content.categoryIdentifier = "STUDY_CATEGORY"
        
        let request = UNNotificationRequest(
            identifier: "stop_study_from_widget",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        )
        
        try await notificationCenter.add(request)
        
        return .result()
    }
}

import UserNotifications
