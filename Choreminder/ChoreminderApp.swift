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

    @AppStorage("appearancePreference") private var appearancePreference = "system"
    
    private var preferedColorScheme: ColorScheme? {
        
        switch (appearancePreference) {
            
        case "indigo":
            return .light
            
        case "dark":
            return .dark
            
        default:
            return nil
        }
    }
    
    init() {
        
        NotificationManager.configure()
        
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .preferredColorScheme(preferedColorScheme)
                .environmentObject(choreStore)
                .onAppear {
                    BackgroundTaskManager.registerBackgroundTask()
                    BackgroundTaskManager.scheduleAppRefreshTask()
                }
        }
    }
}
