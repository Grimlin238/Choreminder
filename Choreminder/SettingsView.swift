/*
 SettingsView.swift
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved.
 */
 
import SwiftUI


struct SettingsView: View {

    let optionList = [
        "Daily Check In",
        "Monthly Check In",
        "Appearance",
    ]

    @AccessibilityFocusState private var focus: Bool

    private var settingsOptionList: some View {
        VStack(spacing: 16) {
            Text("Settings")
                .font(.title)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focus)

            Spacer()

            List {

                ForEach(optionList, id: \.self) { option in

                        NavigationLink(
                            destination: destinationView(
                                destination: option
                            )
                        ) {
                            
                            Text(option)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .accessibilityHint(
                                    "Double tap to activate"
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .listRowBackground(Color("ScreenBackground"))
                        .padding()
                    }
                
            }
            .scrollContentBackground(.hidden)

        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                settingsOptionList
                    .padding(.horizontal, 16)

                Spacer()
                Text("App Version: 1.1")
            }
            .background(Color("ScreenBackground"))
            .foregroundColor(.white)
            .toolbar(.hidden, for: .tabBar)
            .navigationTitle("Settings")
            
            .onAppear {
                focus = true
            }
        }
    }

    private func destinationView(destination: String) -> some View {

        switch(destination) {

        case "Daily Check In":
            return AnyView(DailyCheckInView())

        case "Monthly Check In":
            return AnyView(MonthlyCheckInView())

        case "Appearance":
            return AnyView(AppearanceView())

        default:
            return AnyView(EmptyView())
        }
    }
}

struct SettingsView_previews: PreviewProvider {
    
    static var previews: some View {
        
        
        SettingsView()
        
    }
}
