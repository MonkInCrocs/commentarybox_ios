//
//  ChallengeCategoryView.swift
//  commentarybox_ios
//
//  Created by Atharv on 28/01/26.
//

import SwiftUI

struct ChallengeCategoryView: View {
    let category: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var questions: [MiniChallenge] = []
    @State private var currentIndex = 0
    @State private var sessionScore = 0
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    @State private var selectedOption: String?
    @State private var isAnswered = false
    @State private var showFeedbackPopup = false
    @State private var feedbackIsCorrect = false
    
    @State private var isQuizCompleted = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // MARK: - Progress Header
                if !isQuizCompleted && !questions.isEmpty {
                    VStack(spacing: 8) {
                        ProgressView(value: Double(currentIndex + 1), total: Double(questions.count))
                            .tint(.appAccent)
                        
                        HStack {
                            Text("Question \(currentIndex + 1) of \(questions.count)")
                                .font(.appCaption(size: 13).bold())
                                .foregroundStyle(.secondary)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Text("\(sessionScore)/\(questions.count)")
                                    .font(.appNumber(size: 13))
                                    .foregroundStyle(.appAccent)
                            }
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                }
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let error = errorMessage {
                    Spacer()
                    Text(error)
                        .font(.appBody(size: 15))
                        .foregroundColor(.red)
                        .padding()
                    Button("Retry") {
                        Task { await fetchQuestions() }
                    }
                    .font(.appBodyBold(size: 16))
                    Spacer()
                } else if isQuizCompleted {
                    completionView
                } else if !questions.isEmpty {
                    questionView
                } else {
                    Spacer()
                    Text("No questions found for this category.")
                        .font(.appBody(size: 15))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
            
            // MARK: - Feedback Popup
            if showFeedbackPopup {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        proceedToNext()
                    }
                
                feedbackPopup
            }
        }
        .navigationTitle(category)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await fetchQuestions()
        }
        .onDisappear {
            // "if quiz is left in between it score resets"
            if !isQuizCompleted && !questions.isEmpty {
                Task {
                    try? await SupabaseManager.shared.updateCategoryScore(category: category, score: 0)
                }
            }
        }
    }
    
    private var questionView: some View {
        ScrollView {
            VStack(spacing: 24) {
                QuestionCardView(
                    challenge: questions[currentIndex],
                    selectedOption: $selectedOption,
                    isAnswered: $isAnswered,
                    onOptionSelected: { option in
                        handleAnswer(option)
                    }
                )
                .padding(.top)
                
                // Next Button (available even if not answered)
                Button {
                    proceedToNext()
                } label: {
                    HStack {
                        Text(isAnswered ? "Next Question" : "Skip Question")
                        Image(systemName: "chevron.right")
                    }
                    .font(.appHeadline(size: 18))
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isAnswered ? Color.appAccent : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }
    
    private var completionView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.yellow)
                
                Text("Quiz Completed!")
                    .font(.appTitle(size: 32))
                
                Text("You scored")
                    .font(.appHeadline(size: 22))
                    .foregroundStyle(.secondary)
                
                Text("\(sessionScore) / \(questions.count)")
                    .font(.appNumber(size: 64))
                    .foregroundStyle(.appAccent)
            }
            
            Spacer()
            
            VStack(spacing: 16) {
                Button {
                    retakeQuiz()
                } label: {
                    Text("Retake Quiz")
                        .font(.appHeadline(size: 18))
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.appAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .font(.appHeadline(size: 18))
                        .foregroundColor(.appAccent)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.appAccent.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }
    
    private var feedbackPopup: some View {
        VStack(spacing: 20) {
            Image(systemName: feedbackIsCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(feedbackIsCorrect ? .green : .red)
            
            Text(feedbackIsCorrect ? "Correct!" : "Oops! Wrong Answer")
                .font(.appTitle(size: 24))
            
            if !feedbackIsCorrect {
                VStack(spacing: 8) {
                    Text("Try again with the next one!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            Button("Continue") {
                proceedToNext()
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(feedbackIsCorrect ? Color.green : Color.red)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(30)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(radius: 20)
        .padding(.horizontal, 40)
    }
    
    // MARK: - Logic
    
    private func fetchQuestions() async {
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await SupabaseManager.shared.fetchMiniChallenges(category: category)
            questions = fetched.shuffled()
        } catch {
            errorMessage = "Failed to load questions: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    private func handleAnswer(_ option: String) {
        selectedOption = option
        isAnswered = true
        feedbackIsCorrect = (option == questions[currentIndex].correctAnswer)
        
        if feedbackIsCorrect {
            sessionScore += 1
        }
        
        // Show feedback popup
        withAnimation {
            showFeedbackPopup = true
        }
    }
    
    private func proceedToNext() {
        showFeedbackPopup = false
        
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            selectedOption = nil
            isAnswered = false
        } else {
            // Quiz completed
            Task {
                await saveScore()
                isQuizCompleted = true
            }
        }
    }
    
    private func saveScore() async {
        do {
            // Update category score
            try await SupabaseManager.shared.updateCategoryScore(category: category, score: sessionScore)
        } catch {
            print("Failed to save score: \(error)")
        }
    }
    
    private func retakeQuiz() {
        Task {
            do {
                // To retake, we reset the category score as requested
                try await SupabaseManager.shared.updateCategoryScore(category: category, score: 0)
                
                questions = questions.shuffled()
                currentIndex = 0
                sessionScore = 0
                selectedOption = nil
                isAnswered = false
                isQuizCompleted = false
            } catch {
                print("Failed to reset score: \(error)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChallengeCategoryView(category: "Rules")
    }
}
