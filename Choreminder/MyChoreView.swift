/*
 MyChoreView.swift

 Part of Chore

 Copyright 2024 Majestee M Daniels

 All rights reserved.
 */

import SwiftUI
import StoreKit

struct MyChoreView: View {

    @EnvironmentObject var choreStore: ChoreStore

    @State private var isTodayViewExpanded = true

    @State private var isUpcomingViewExpanded = false

    @State private var isDailyViewExpanded = false

    @State private var isWeeklyViewExpanded = false

    @State private var isMonthlyViewExpanded = false

    @AccessibilityFocusState private var focus: Bool

    @State private var numDueToday = 0

    @State private var numUpcoming = 0

    @State private var numDaily = 0

    @State private var numWeekly = 0

    @State private var numMonthly = 0

    
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase

    @AppStorage("myChoreViewOpenCount")
    private var myChoreViewOpenCount = 0

    @AppStorage("lastReviewMilestoneAttempted")
    private var lastReviewMilestoneAttempted = 0

    @AppStorage("lastReviewRequestTimestamp")
    private var lastReviewRequestTimestamp = 0.0

    private let reviewMilestones = [5, 10, 20]
    private let reviewCooldown: TimeInterval = 14 * 24 * 60 * 60
    private let reviewDelay: UInt64 = 10_000_000_000

    private var reviewTaskID: String {
        "\(myChoreViewOpenCount)-\(scenePhase == .active)"
    }

    
    @AppStorage("heldDate") private var currentDate: Date = Date()
    
    private var todayView: some View {

        DisclosureGroup(

            isExpanded: $isTodayViewExpanded,

            content: {

                if choreStore.hasChoresDueToday() {

                    ForEach(choreStore.choreList.filter { DateManager.isToday(day: $0.due) && $0.recurring == .none }) { chore in

                        NavigationLink(

                            destination: EditChoreView(

                                enjectedChore: chore.chore,

                                enjectedDate: chore.due,

                                enjectedTime: chore.at,

                                enjectedWeekday: chore.weekday,

                                enjectedMonthDate: chore.date,

                                enjectedRecursiveValue: chore.recurring

                            )

                        ) {

                            Text("\(chore.didComplete ? "\u{2611}" : "\u{2610}") \(chore.chore) - Due today at \(DateManager.toString_Time(date: chore.at))")

                                .padding()

                                .foregroundColor(chore.didComplete ? .black : .white)

                                .fontWeight(.bold)

                        }

                        .accessibilityLabel("\(chore.didComplete ? "completed" : "incomplete"), \(chore.chore), due today at \(DateManager.toString_Time(date: chore.at))")

                        .listRowBackground(chore.didComplete ? Color.yellow : Color.red)

                        .accessibilityHint("Double tap to edit, or use the roter to delete this chore or mark it as complete or incomplete.")

                        .swipeActions(edge: .leading, allowsFullSwipe: false) {

                            Button("Delete") {

                                choreStore.removeFromChoreList(chore: chore.chore, due: chore.due, at: chore.at, weekday: chore.weekday, date: chore.date, recurring: chore.recurring)

                                numDueToday -= 1

                                let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")

                                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")

                                NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)

                            }

                            .tint(.red)

                            .padding()

                            if chore.didComplete {

                                Button("Mark as Incomplete") {

                                    markChoreIncomplete(chore)

                                }

                                .tint(.orange)

                            } else {

                                Button("Mark as Complete") {

                                    markChoreComplete(chore)

                                }

                                .tint(.green)

                            }

                        }

                    }

                } else {

                    Text("Nothing due today")

                        .foregroundColor(.white)

                        .background(Color("ScreenBackground"))

                        .font(.title)

                        .fontWeight(.bold)

                        .italic()

                }

            },

            label: {

                Text("Due Today: \(numDueToday)")

                    .foregroundColor(.white)

                    .background(Color("ScreenBackground"))

                    .padding()

            }

        )

    }

    private var upcomingView: some View {

        DisclosureGroup(

            isExpanded: $isUpcomingViewExpanded,

            content: {

                if choreStore.isOccupiedMonth() {

                    ForEach(choreStore.choreList.filter {

                        !DateManager.isToday(day: $0.due) &&

                        DateManager.getMonthForStoredChore(date: $0.due) == DateManager.getCurrentMonth() && $0.recurring != .daily && $0.recurring != .weekly && $0.recurring != .monthly

                    }) { chore in

                        NavigationLink(

                            destination: EditChoreView(

                                enjectedChore: chore.chore,

                                enjectedDate: chore.due,

                                enjectedTime: chore.at,

                                enjectedWeekday: chore.weekday,

                                enjectedMonthDate: chore.date,

                                enjectedRecursiveValue: chore.recurring

                            )

                        ) {

                            Text("\(chore.chore) - Due \(DateManager.toString_Date(date: chore.due)) at \(DateManager.toString_Time(date: chore.at))")

                                .foregroundColor(.white)

                                .fontWeight(.bold)

                                .padding()

                        }

                        .listRowBackground(Color("ScreenBackground"))

                        .accessibilityHint("Double tap to edit, or use the roter to delete this chore.")

                        .swipeActions(edge: .leading, allowsFullSwipe: false) {

                            Button("Delete") {

                                choreStore.removeFromChoreList(chore: chore.chore, due: chore.due, at: chore.at, weekday: chore.weekday, date: chore.date, recurring: chore.recurring)

                                numUpcoming -= 1

                                let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")

                                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")

                                NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)

                            }

                            .tint(.red)

                        }

                    }

                } else {

                    Text("Nothing upcoming this month")

                        .foregroundColor(.white)

                        .background(Color("ScreenBackground"))

                        .italic()

                }

            },

            label: {

                Text("Upcoming This Month: \(numUpcoming)")

                    .foregroundColor(.white)

                    .background(Color("ScreenBackground"))

                    .font(.title)

                    .fontWeight(.bold)

                    .padding()

            }

        )

    }

    private var dailyView: some View {

        DisclosureGroup(

            isExpanded: $isDailyViewExpanded,

            content: {

                let dailyChores = choreStore.choreList.filter { $0.recurring == .daily }

                if dailyChores.isEmpty {

                    Text("No daily chores")

                        .foregroundColor(.white)

                        .background(Color.indigo)

                        .italic()

                } else {

                    ForEach(dailyChores) { chore in

                        NavigationLink(

                            destination: EditChoreView(

                                enjectedChore: chore.chore,

                                enjectedDate: chore.due,

                                enjectedTime: chore.at,

                                enjectedWeekday: chore.weekday,

                                enjectedMonthDate: chore.date,

                                enjectedRecursiveValue: chore.recurring

                            )

                        ) {

                            Text("\(chore.didComplete ? "\u{2611}" : "\u{2610}") \(chore.chore) - Repeats daily at \(DateManager.toString_Time(date: chore.at))")

                                .foregroundColor(chore.didComplete ? .black : .white)

                                .fontWeight(.bold)

                                .padding()

                        }

                        .listRowBackground(chore.didComplete ? Color.yellow : Color.red)

                        .accessibilityLabel("\(chore.didComplete ? "completed" : "incomplete"), \(chore.chore) - Repeats daily at \(DateManager.toString_Time(date: chore.at))")
                                            
                        .accessibilityHint("Double tap to edit, or use the roter to delete this chore.")

                        .swipeActions(edge: .leading, allowsFullSwipe: false) {

                            Button("Delete") {

                                choreStore.removeFromChoreList(chore: chore.chore, due: chore.due, at: chore.at, weekday: chore.weekday, date: chore.date, recurring: chore.recurring)

                                numDaily -= 1

                                let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")

                                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")

                                NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)

                            }

                            .tint(.red)
                            
                            .padding()
                            
                            if chore.didComplete {

                                Button("Mark as Incomplete") {

                                    markChoreIncomplete(chore)

                                }

                                .tint(.orange)

                            } else {

                                Button("Mark as Complete") {

                                    markChoreComplete(chore)

                                }

                                .tint(.green)

                            }

                        }

                    }

                }

            },

            label: {

                Text("Daily Chores: \(numDaily)")

                    .foregroundColor(.white)

                    .background(Color("ScreenBackground"))

                    .font(.title)

                    .fontWeight(.bold)

                    .padding()

            }

        )

    }

    private var weeklyView: some View {

        DisclosureGroup(

            isExpanded: $isWeeklyViewExpanded,

            content: {

                let weeklyChores = choreStore.choreList.filter { $0.recurring == .weekly }

                if weeklyChores.isEmpty {

                    Text("No weekly chores")

                        .foregroundColor(.white)

                        .background(Color.indigo)

                        .italic()

                } else {

                    ForEach(weeklyChores) { chore in

                        NavigationLink(

                            destination: EditChoreView(

                                enjectedChore: chore.chore,

                                enjectedDate: chore.due,

                                enjectedTime: chore.at,

                                enjectedWeekday: chore.weekday,

                                enjectedMonthDate: chore.date,

                                enjectedRecursiveValue: chore.recurring

                            )

                        ) {

                            Text(" \(chore.didComplete ? "\u{2611}" : "\u{2610}") \(chore.chore) - Repeats weekly on \(chore.weekday.weekdayName)'s at \(DateManager.toString_Time(date: chore.at))")

                                .foregroundColor(chore.didComplete ? .black : .white)
                            
                                .fontWeight(.bold)

                                .padding()

                        }

                        .listRowBackground(chore.didComplete ? .yellow : Color.red)
                        
                        .accessibilityLabel("\(chore.didComplete ? "Completed" : "Incomplete"), \(chore.chore) - Repeats weekly on \(chore.weekday.weekdayName)'s at \(DateManager.toString_Time(date: chore.at))")
                                            
                        .accessibilityHint("Double tap to edit, or use the roter to delete this chore.")

                        .swipeActions(edge: .leading, allowsFullSwipe: false) {

                            Button("Delete") {

                                choreStore.removeFromChoreList(chore: chore.chore, due: chore.due, at: chore.at, weekday: chore.weekday, date: chore.date, recurring: chore.recurring)

                                numWeekly -= 1

                                let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")

                                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")

                                NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)

                            }

                            .tint(.red)
                            
                            .padding()
                                                        
                            if chore.didComplete {

                                Button("Mark as Incomplete") {

                                    markChoreIncomplete(chore)

                                }

                                .tint(.orange)

                            } else {

                                Button("Mark as Complete") {

                                    markChoreComplete(chore)

                                }

                                .tint(.green)

                            }

                        }

                    }

                }

            },

            label: {

                Text("Weekly Chores: \(numWeekly)")

                    .foregroundColor(.white)

                    .background(Color("ScreenBackground"))

                    .font(.title)

                    .fontWeight(.bold)

                    .padding()

            }

        )

    }

    private var monthlyView: some View {

        DisclosureGroup(

            isExpanded: $isMonthlyViewExpanded,

            content: {

                let monthlyChores = choreStore.choreList.filter { $0.recurring == .monthly }

                if monthlyChores.isEmpty {

                    Text("No monthly chores")

                        .foregroundColor(.white)

                        .background(Color.indigo)

                        .italic()

                } else {

                    ForEach(monthlyChores) { chore in

                        NavigationLink(

                            destination: EditChoreView(

                                enjectedChore: chore.chore,

                                enjectedDate: chore.due,

                                enjectedTime: chore.at,

                                enjectedWeekday: chore.weekday,

                                enjectedMonthDate: chore.date,

                                enjectedRecursiveValue: chore.recurring

                            )

                        ) {

                            Text("\(chore.didComplete ? "\u{2611}" : "\u{2610}") \(chore.chore) - Repeats monthly on the \(DateManager.getMonthSuffix(date: chore.due)) at \(DateManager.toString_Time(date: chore.at))")

                                .foregroundColor(chore.didComplete ? .black : .white)

                                .fontWeight(.bold)

                                .padding()

                        }

                        .listRowBackground(chore.didComplete ? Color.yellow : Color.red)
                        
                        .accessibilityLabel("\(chore.didComplete ? "Completed" : "Incomplete"), \(chore.chore) - Repeats monthly on the \(DateManager.getMonthSuffix(date: chore.due)) at \(DateManager.toString_Time(date: chore.at))")
                        
                        .accessibilityHint("Double tap to edit, or use the roter to delete this chore.")

                        .swipeActions(edge: .leading, allowsFullSwipe: false) {

                            Button("Delete") {

                                choreStore.removeFromChoreList(chore: chore.chore, due: chore.due, at: chore.at, weekday: chore.weekday, date: chore.date, recurring: chore.recurring)

                                numMonthly -= 1

                                let reminderHour = UserDefaults.standard.integer(forKey: "userReminderHour")

                                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")

                                NotificationManager.scheduleCheckin(time: reminderHour, sendMonthly: sendMonthly)

                            }

                            .tint(.red)

                            .padding()
                            
                            if chore.didComplete {

                                Button("Mark as Incomplete") {

                                    markChoreIncomplete(chore)

                                }

                                .tint(.orange)

                            } else {

                                Button("Mark as Complete") {

                                    markChoreComplete(chore)

                                }

                                .tint(.green)

                            }
                            
                        }

                    }

                }

            },

            label: {

                Text("Monthly Chores: \(numMonthly)")

                    .foregroundColor(.white)

                    .background(Color("ScreenBackground"))

                    .font(.title)

                    .fontWeight(.bold)

                    .padding()

            }

        )

    }

    private var choreListView: some View {

        List {

            todayView

                .listRowBackground(Color("ScreenBackground"))

            upcomingView

                .listRowBackground(Color("ScreenBackground"))

            dailyView

                .listRowBackground(Color("ScreenBackground"))

            weeklyView

                .listRowBackground(Color("ScreenBackground"))

            monthlyView

                .listRowBackground(Color("ScreenBackground"))

        }

        .scrollContentBackground(.hidden)

    }

    var body: some View {

        NavigationStack {

            VStack {

                Text("My Chores")

                    .font(.title)

                    .fontWeight(.bold)

                    .accessibilityAddTraits(.isHeader)

                    .accessibilityFocused($focus)

                Spacer()

                choreListView

            }

            .background(Color("ScreenBackground"))

            .foregroundColor(.white)

            .onAppear {

                focus = true

                resetRecurringChoresIfNeeded()
                NotificationManager.requestPermission()
                
                choreStore.removePastChores()

                choreStore.sortChoreList()

                NotificationManager.updateBadgeCount(count: 0)

                numDueToday = choreStore.numChoresDueToday()

                numUpcoming = choreStore.numUpComing()

                numDaily = choreStore.numDaily()

                numWeekly = choreStore.numWeekly()

                numMonthly = choreStore.numMonthly()

                
                myChoreViewOpenCount += 1
                
            }
                    
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    resetRecurringChoresIfNeeded()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                resetRecurringChoresIfNeeded()
            }
            
           .task(id: reviewTaskID) {
               guard scenePhase == .active,
                     let milestone = reviewMilestones.first(where: {
                         $0 > lastReviewMilestoneAttempted &&
                         $0 <= myChoreViewOpenCount
                     }) else {
                   return
               }

               if milestone > 5, lastReviewRequestTimestamp > 0 {
                   let elapsed = Date().timeIntervalSince1970 - lastReviewRequestTimestamp

                   guard elapsed >= reviewCooldown else {
                       return
                   }
               }

               do {
                   try await Task.sleep(nanoseconds: reviewDelay)
               } catch {
                   return
               }

               guard scenePhase == .active,
                     milestone > lastReviewMilestoneAttempted else {
                   return
               }

               let now = Date().timeIntervalSince1970

               if milestone > 5, lastReviewRequestTimestamp > 0 {
                   guard now - lastReviewRequestTimestamp >= reviewCooldown else {
                       return
                   }
               }

               lastReviewMilestoneAttempted = milestone
               lastReviewRequestTimestamp = now

               await requestReview()
           }


        }

    }

    private func markChoreComplete(_ chore: Chore) {
        if chore.recurring == .none {
            
            NotificationManager.cancelNotification(identifier: chore.notificationIds)
    
                        
            let hour = UserDefaults.standard.integer(forKey: "userReminderHour")
            
            let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")
            
            NotificationManager.scheduleCheckin(time: hour, sendMonthly: sendMonthly)

        } else {
            
            NotificationManager.cancelNotification(identifier: chore.notificationIds)
            
            
            rescheduleChore(chore)
            
        }
        
        choreStore.markAsComplete(chore: chore.chore, due: chore.due, at: chore.at, recurring: chore.recurring)

        UIAccessibility.post(notification: .announcement, argument: "Chore marked as complete")

        choreStore.saveChores()
        
    }

    private func markChoreIncomplete(_ chore: Chore) {
    
        rescheduleChore(chore)
        
            choreStore.markAsIncomplete(chore: chore.chore, due: chore.due, at: chore.at, recurring: chore.recurring)

            UIAccessibility.post(notification: .announcement, argument: "Chore marked as incomplete")
            
        choreStore.saveChores()
        
    }

    private func rescheduleChore(_ chore: Chore) {
            
        NotificationManager.cancelNotification(identifier: chore.notificationIds)
        
        let title = NotificationManager.getNotificationTitle(for: chore.recurring)

        let body = NotificationManager.getNotificationBody(

            for: chore.chore,

            at: DateManager.toString_Time(date: chore.at),

            on: chore.date,

            on: chore.weekday,

            for: chore.recurring

        )

        if let combinedDate = DateManager.combine_Date(date: chore.due, time: chore.at) {

            let notificationIds = NotificationManager.scheduleNotification(

                title: title,

                body: body,

                eventDate: combinedDate,

                weekday: chore.weekday,

                day: chore.date,

                recurring: chore.recurring

            )

            if let id = choreStore.choreList.firstIndex(where: {

                $0.chore == chore.chore &&

                $0.due == chore.due &&

                $0.at == chore.at &&

                $0.recurring == chore.recurring

            }) {

                choreStore.choreList[id].notificationIds = notificationIds

            }
            
            if chore.recurring == .none {
                    
                let hour = UserDefaults.standard.integer(forKey: "userReminderHour")
                
                let sendMonthly = UserDefaults.standard.bool(forKey: "userSendMonthly")
                
                NotificationManager.scheduleCheckin(time: hour, sendMonthly: sendMonthly)
                
                
            }
            
}

    }
    
    private func resetRecurringChoresIfNeeded() {
        let today = Date()

        guard !Calendar.current.isDate(currentDate, inSameDayAs: today) else {
            return
        }

        currentDate = Calendar.current.startOfDay(for: today)
        choreStore.resetRecurringChoreCompletion()
    }
    
}

struct MyChoreView_Preview: PreviewProvider {

    static var previews: some View {

        MyChoreView()

            .environmentObject(ChoreStore())

    }

}
