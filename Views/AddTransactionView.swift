import SwiftUI

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: TransactionStore
    var transactionToEdit: MoneyTransaction? = nil

    @State private var type: TransactionType
    @State private var amountText: String
    @State private var date: Date

    private var isEditing: Bool { transactionToEdit != nil }
    private var amount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    init(store: TransactionStore, transactionToEdit: MoneyTransaction? = nil) {
        self.store = store
        self.transactionToEdit = transactionToEdit
        _type = State(initialValue: transactionToEdit?.type ?? .expense)
        _amountText = State(initialValue: transactionToEdit.map { String($0.amount) } ?? "")
        _date = State(initialValue: transactionToEdit?.date ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("类型") {
                    Picker("类型", selection: $type) {
                        ForEach(TransactionType.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section("金额") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title2.weight(.semibold))
                    }
                }

                Section {
                    Label("\(date.formatted(date: .abbreviated, time: .shortened))", systemImage: "clock")
                        .foregroundStyle(.secondary)
                } header: {
                    Text("记录时间")
                } footer: {
                    Text("自动记录当前时间")
                }
            }
            .navigationTitle(isEditing ? "修改记录" : "新增记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        guard let amount, amount > 0 else { return }
                        if let transactionToEdit {
                            store.update(transactionToEdit, title: type.title, amount: amount, type: type, category: type.title, date: date)
                        } else {
                            store.add(title: type.title, amount: amount, type: type, category: type.title, date: date)
                        }
                        dismiss()
                    }
                    .disabled((amount ?? 0) <= 0)
                }
            }
        }
    }
}
