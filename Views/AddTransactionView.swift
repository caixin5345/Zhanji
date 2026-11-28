import SwiftUI

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: TransactionStore

    @State private var type: TransactionType = .expense
    @State private var title = ""
    @State private var amountText = ""
    @State private var category = "餐饮"
    @State private var date = Date()

    private var categories: [String] {
        type == .expense ? ["餐饮", "交通", "购物", "居住", "娱乐", "其他"] : ["工资", "奖金", "理财", "红包", "其他"]
    }

    private var amount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (amount ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("类型", selection: $type) {
                        ForEach(TransactionType.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: type) { _, newValue in
                        category = newValue == .expense ? "餐饮" : "工资"
                    }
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

                Section("详情") {
                    TextField("例如：午餐、地铁、工资", text: $title)
                    Picker("分类", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    DatePicker("日期", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("新增记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        guard let amount else { return }
                        store.add(title: title.trimmingCharacters(in: .whitespacesAndNewlines), amount: amount, type: type, category: category, date: date)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}

