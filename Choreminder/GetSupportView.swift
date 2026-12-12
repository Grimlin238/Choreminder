/*
 GetSupportView.swift
 Part of Chore
 Copyright 2024 Majestee M Daniels
 All rights reserved.
 */
 

import SwiftUI

struct GetSupportView: View {

    @AccessibilityFocusState private var focus: Bool
    
    private var getSupportButtonView: some View {
        
        HStack {
            
            Button("Get Support") {
                
                
                if let emailUrl = URL(string:"mailto:m.daniels719@icloud.com?subject=Support%20With%20Chore.%20Version%201.1") {
                    
                    UIApplication.shared.open(emailUrl)
                    
                }
            }
            .fontWeight(.bold)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color("ScreenBackground"))
            .foregroundStyle(Color("TextColor"))
            .cornerRadius(10)
            .padding()
            .accessibilityHint("Double tap to open mail composer")
            
        }
        .padding(.horizontal)
    }
    
    var body: some View {
        
        VStack(spacing: 16) {
            Spacer()
            Text("Need Help? Have a suggestion, or feedback?")
                .font(.title2)
                .padding()
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focus)
            
            Text("Sometimes, apps don't work the way we'd like them too. Or maybe you have a suggestion or feedback.\nNo worries. Tap Get Support to send an email.")
                .font(.body)
                .multilineTextAlignment(.center)
            
            Spacer()
            getSupportButtonView
                .padding(.bottom, 16)
        }
        
        .background(Color("ScreenBackGround"))
        .foregroundColor(.white)
         
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Get Support")
        
        .onAppear {
            
            focus = true
            
        }
        
    }
}

    struct GetSupportView_Preview: PreviewProvider {
        
        static var previews: some View {
            
            GetSupportView()
            
        }
        
    }

