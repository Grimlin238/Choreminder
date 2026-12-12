/*
 MonthlyCheckInView
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved.
 */

import SwiftUI

struct MonthlyCheckInView: View {
    
    @AppStorage("userSendMonthly") private var sendMonthly: Bool = false
    
    @AccessibilityFocusState private var isFocused: Bool
    
    private var sendMonthlyView: some View {
        
        VStack {
            
            Toggle("Check in at the beginning of the month?", isOn: $sendMonthly)
                .padding()
                .font(.title2)
            Spacer()
            
        }
                 
                .onChange(of: sendMonthly) { isOn, _ in
                    if sendMonthly {

                        let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")
                        
                        NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: isOn)
                        
                    } else {
                        
                        NotificationManager.cancelCheckins(checkin: "Monthly Check-in")
                        
                    }
                    
                }
                 
        .padding()
        
    }

    var body: some View {
    
        VStack(spacing: 16) {
            
sendMonthlyView
                .padding(.horizontal, 16)
                .accessibilityFocused($isFocused)
            
            Text("Chore can remind you to open the app at the beginning of the month to check for upcoming Chores.")
                .padding(.horizontal, 16)
            
        }
        .background(Color.indigo)
        .foregroundColor(.white)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Monthly Check In")
        
        .onAppear {
            
            isFocused = true
            
        }
    }
}

struct MonthlyCheckInView_previews: PreviewProvider {
    
    static var previews: some View {
        
        MonthlyCheckInView()
        
    }
}
