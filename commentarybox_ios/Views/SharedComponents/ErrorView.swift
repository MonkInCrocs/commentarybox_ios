import SwiftUI

struct ErrorView: View {
    let error: Error
    var retryAction: (() -> Void)?
    
    private var appError: AppError {
        (error as? AppError) ?? AppError.from(error)
    }
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "exclamationmark.bubble.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.red)
            }
            
            VStack(spacing: 8) {
                Text("Wait, Something's Wrong")
                    .font(.appHeadline(size: 20))
                
                Text(appError.errorDescription ?? "An unexpected error occurred")
                    .font(.appBody(size: 15))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            
            if let suggestion = appError.recoverySuggestion {
                Text(suggestion)
                    .font(.appCaption(size: 13))
                    .foregroundColor(.appAccent)
                    .padding(.horizontal)
                    .multilineTextAlignment(.center)
            }
            
            if let retry = retryAction {
                Button(action: retry) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Try Again")
                    }
                    .font(.appBodyBold(size: 16))
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Color.appAccent)
                    .clipShape(Capsule())
                    .shadow(color: .appAccent.opacity(0.3), radius: 10, y: 5)
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    ErrorView(error: AppError.unknownError("Something went wrong"), retryAction: {})
}
