/*
 AppearanceView
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved
 */
 
import SwiftUI

struct AppearanceView: View {
    
    @AppStorage("appearancePreference") private var appearancePreference = "system"
    
    @AccessibilityFocusState private var isFocused: Bool
    
    private var appearanceView: some View {
        VStack(spacing: 16) {
            Form {
                Picker("Select Chore's Appearance", selection: $appearancePreference) {
                    
                    Text("System").tag("system")
                    
                    Text("Indiglow").tag("indigo")
                    
                    Text("Night").tag("dark")
                    
                }
                
                    .pickerStyle(.inline)
                    .listRowBackground(Color.clear)
                   
                }
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .tint(.white)
            Spacer()
                }
                    .background(Color("ScreenBackground"))
}

            var body: some View {
                
                VStack {
                    
                    appearanceView
                    
                }
            
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
        .background{
            
            Color("ScreenBackground")
                .ignoresSafeArea()
        }
            .foregroundStyle(.white)
    }
}

struct AppearanceView_previews: PreviewProvider {
    
    static var previews: some View {
        
        AppearanceView()
    }
}
