/*
 DailyCheckInView
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved.
 */

import SwiftUI

struct DailyCheckInView: View {
    
    @AppStorage("userReminderHour") private var reminderHour: Int = 9
    
    @AppStorage("checkin") private var toggleCheckIn: Bool = false
    @AccessibilityFocusState private var isFocused: Bool
    
    private var reminderHourView: some View {
        
        VStack {
            
            Toggle("Schedule daily check-in?", isOn: $toggleCheckIn)
                .font(.title2)
                .padding()
            Spacer()
                
            if toggleCheckIn {
                
                Text("Remind me at )\(reminderHour):00A.M. when I have chores do today")
                    .font(.subheadline)
                    .padding()
                
                Stepper("Hour", value: $reminderHour, in: 5...11)
                    .tint(.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    .regularMaterial,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )

                    .padding()
                    .font(.subheadline)
                Spacer()
            }
            }
                .onChange(of: toggleCheckIn) { isOn, _ in
                    
                    if !toggleCheckIn {
                        
                        NotificationManager.cancelCheckins(checkin: "Daily Check-in")
                        
                    } else {
                        
                        let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")
                        
                        NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)
                        
                    }
                    
                }
        
        .padding()

    }
    
    var body: some View {
        VStack(spacing: 16) {
     reminderHourView
                .padding(.horizontal, 16)
                .accessibilityFocused($isFocused)
            
        }
        .background(Color("ScreenBackground"))
        .foregroundColor(.white)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Daily Check In")
        
        .onAppear {
            
            isFocused = true
            
        }
    }
}
 
struct DailyCheckInView_previews: PreviewProvider {
    
    static var previews: some View {
        
        
        DailyCheckInView()
        
    }
}

