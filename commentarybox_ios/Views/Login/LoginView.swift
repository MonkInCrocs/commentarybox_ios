//
//  LoginView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//

import SwiftUI

struct LoginView: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack {
            Spacer()

            GeometryReader { geometry in
                ZStack {
                    Color.randomSVGGradient()
                        .mask(
                            Image("Asset 22")
                                .resizable()
                                .scaledToFill()
                        )
                       
                    
                    Image("Asset 20")
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(geometry.size.width > 500 ? 0.85 : 0.70)
                        .padding(geometry.size.width * 0.05)
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .frame(height: UIScreen.isPad ? 700 : UIScreen.screenHeight * 0.4)
            .frame(maxWidth: .infinity)
            
            Spacer()

            Text("Sign in to continue")
                .foregroundStyle(.secondary)

            SignInView()
            
            Button {
                if let url = URL(string: "https://roguestudios21.github.io/commentary-box-website/privacy.html") {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text("Privacy Policy")
                    .font(.appCaption(size: 12))
                    .foregroundStyle(.appAccent)
                    .underline()
            }
            .padding(.top, 8)

        }
        .padding()
    }
}

#Preview {
    LoginView()
}
