import Foundation

extension String {
    var localized: String {
        NSLocalizedString(self, comment: "")
    }
    
    func initials() -> String {
        let components = self.components(separatedBy: " ")
        if let first = components.first?.prefix(1), let last = components.last?.prefix(1) {
            return "\(first)\(last)"
        }
        return String(self.prefix(2))
    }
}
