import Foundation

enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case expense
    case income

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: return "支出"
        case .income: return "收入"
        }
    }

    var symbol: String {
        switch self {
        case .expense: return "arrow.down.right"
        case .income: return "arrow.up.right"
        }
    }
}

struct MoneyTransaction: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var type: TransactionType
    var category: String
    var date: Date
}

