import Foundation
import Combine

final class TransactionStore: ObservableObject {
    @Published private(set) var transactions: [MoneyTransaction] = []

    private let storageKey = "zhanji.transactions"

    init() {
        load()
    }

    var sortedTransactions: [MoneyTransaction] {
        transactions.sorted { $0.date > $1.date }
    }

    var todayTransactions: [MoneyTransaction] {
        sortedTransactions.filter { Calendar.current.isDateInToday($0.date) }
    }

    var todayIncome: Double {
        todayTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    var todayExpense: Double {
        todayTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    var todayBalance: Double { todayIncome - todayExpense }

    func add(title: String, amount: Double, type: TransactionType, category: String, date: Date) {
        let item = MoneyTransaction(title: title, amount: amount, type: type, category: category, date: date)
        transactions.append(item)
        save()
    }

    func update(_ item: MoneyTransaction, title: String, amount: Double, type: TransactionType, category: String, date: Date) {
        guard let index = transactions.firstIndex(where: { $0.id == item.id }) else { return }
        transactions[index].title = title
        transactions[index].amount = amount
        transactions[index].type = type
        transactions[index].category = category
        transactions[index].date = date
        save()
    }

    func delete(_ item: MoneyTransaction) {
        transactions.removeAll { $0.id == item.id }
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([MoneyTransaction].self, from: data) else { return }
        transactions = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(transactions) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

