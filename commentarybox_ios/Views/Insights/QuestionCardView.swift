//
//  QuestionCardView.swift
//  commentarybox_ios
//
//  Created by Atharv on 28/01/26.
//

import SwiftUI

struct QuestionCardView: View {
    let challenge: MiniChallenge
    @Binding var selectedOption: String?
    @Binding var isAnswered: Bool
    let onOptionSelected: (String) -> Void
    
    @State private var shuffledOptions: [String] = []
    
    var body: some View {
        VStack(spacing: 24) {
            // Question Text
            Text(challenge.question)
                .font(.appTitle(size: 22))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .frame(minHeight: 100)
            
            // Options Grid
            VStack(spacing: 12) {
                ForEach(shuffledOptions, id: \.self) { option in
                    Button {
                        if !isAnswered {
                            onOptionSelected(option)
                        }
                    } label: {
                        HStack {
                            Text(option)
                                .font(.appBody(size: 16))
                                .multilineTextAlignment(.leading)
                            
                            Spacer()
                            
                            if isAnswered {
                                if option == challenge.correctAnswer {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                } else if option == selectedOption {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(backgroundColor(for: option))
                        .background(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(strokeColor(for: option), lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .disabled(isAnswered)
                }
            }
            .padding(.horizontal)
        }
        .onAppear {
            shuffledOptions = challenge.shuffledOptions
        }
        .id(challenge.id) // Re-shuffle when challenge changes
    }
    
    private func backgroundColor(for option: String) -> Color {
        if !isAnswered {
            return Color.clear
        }
        
        if option == challenge.correctAnswer {
            return Color.green.opacity(0.1)
        }
        
        if option == selectedOption {
            return Color.red.opacity(0.1)
        }
        
        return Color.clear
    }
    
    private func strokeColor(for option: String) -> Color {
        if !isAnswered {
            return Color.cardStroke
        }
        
        if option == challenge.correctAnswer {
            return Color.green
        }
        
        if option == selectedOption {
            return Color.red
        }
        
        return Color.clear
    }
}

#Preview {
    QuestionCardView(
        challenge: .dummy,
        selectedOption: .constant(nil),
        isAnswered: .constant(false),
        onOptionSelected: { _ in }
    )
}
