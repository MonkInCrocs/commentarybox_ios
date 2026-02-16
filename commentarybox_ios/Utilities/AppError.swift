import Foundation
import Supabase

enum AppError: LocalizedError {
    case databaseError(String)
    case networkError(String)
    case authenticationError(String)
    case relationshipError(String, String)
    case decodingError(String)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .databaseError, .relationshipError, .decodingError: 
            return "Our server is having a minor hiccup. Please try again in a moment."
        case .networkError: 
            return "We're having trouble connecting. Please check your internet connection."
        case .authenticationError(let msg): 
            return "Sign in required: \(msg)"
        case .unknownError: 
            return "Something went wrong on our end. We're looking into it!"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .databaseError, .relationshipError, .decodingError:
            return "A quick refresh often fixes this!"
        case .authenticationError:
            return "Please try logging out and back in."
        case .networkError:
            return "Try switching between Wi-Fi and mobile data."
        default:
            return "Please try again later."
        }
    }
    
    static func from(_ error: Error) -> AppError {
        let msg = error.localizedDescription
        
        // Log technical details for debugging
        print("Technical Error Detail: \(msg)")
        
        if msg.contains("relationship") {
            return .relationshipError("TableA", "TableB")
        }
        
        if msg.contains("decoding") || msg.contains("data corrupt") || msg.contains("syntax") {
            return .databaseError(msg)
        }
        
        if msg.contains("network") || msg.contains("timeout") {
            return .networkError(msg)
        }
        
        return .unknownError(msg)
    }
}
