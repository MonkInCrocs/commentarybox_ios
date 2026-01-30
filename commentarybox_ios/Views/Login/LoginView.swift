//
//  LoginView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//


import SwiftUI

struct LoginView: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("CommentaryBox")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Sign in to continue")
                .foregroundStyle(.secondary)

            SignInView()
                .padding(.top, 16)

            Spacer()
        }
        .padding()
    }
}

#Preview {
    LoginView()
}
