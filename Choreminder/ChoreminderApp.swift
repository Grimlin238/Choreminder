/*
 ChoreminderApp.swift
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved.
 */
 
import SwiftUI

@main
struct ChoreminderApp: App {

    @StateObject var choreStore = ChoreStore()
    @AppStorage("hasSeenWelcomeView") var toggleView: Bool = false

    init() {
        
        NotificationManager.configure()
        
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(choreStore)
                .onAppear {
                    BackgroundTaskManager.registerBackgroundTask()
                    BackgroundTaskManager.scheduleAppRefreshTask()
                }
        }
    }
}
