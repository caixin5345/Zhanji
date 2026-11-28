import SwiftUI

private enum SummaryPeriod: String, CaseIterable, Identifiable {
    case week = "一周"
    case month = "一个月"
    case halfYear = "半年"
    case year = "一年"
    case custom = "自定义"

    var id: String { rawValue }
}

struct ContentView: View {
    @StateObject private var store = TransactionStore()
    @State private var showingAdd = false
    @State private var editingTransaction: MoneyTransaction?
    @State private var selectedTransactionID: UUID?
    @State private var showingCustomRange = false
    @State private var period: SummaryPeriod = .month
    @State private var customStart = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()
    @State private var customEnd = Date()

    private var selectedInterval: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, duration: 7 * 24 * 60 * 60)
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, duration: 31 * 24 * 60 * 60)
        case .halfYear:
            let components = calendar.dateComponents([.year], from: now)
            let yearStart = calendar.date(from: components) ?? now
            let month = calendar.component(.month, from: now)
            let start = month <= 6 ? yearStart : (calendar.date(byAdding: .month, value: 6, to: yearStart) ?? yearStart)
            let end = calendar.date(byAdding: .month, value: 6, to: start) ?? now
            return DateInterval(start: start, end: end)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, duration: 365 * 24 * 60 * 60)
        case .custom:
            let start = calendar.startOfDay(for: min(customStart, customEnd))
            let lastDay = calendar.startOfDay(for: max(customStart, customEnd))
            let end = calendar.date(byAdding: .day, value: 1, to: lastDay) ?? lastDay.addingTimeInterval(24 * 60 * 60)
            return DateInterval(start: start, end: end)
        }
    }

    private var periodTransactions: [MoneyTransaction] {
        store.sortedTransactions.filter { selectedInterval.contains($0.date) }
    }

    private var todayTransactions: [MoneyTransaction] {
        store.sortedTransactions.filter { Calendar.current.isDateInToday($0.date) }
    }

    private var waterUp: Double {
        periodTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    private var waterDown: Double {
        periodTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    private var periodTitle: String {
        if period == .custom {
            let formatter = DateFormatter()
            formatter.dateFormat = "M月d日"
            return "\(formatter.string(from: selectedInterval.start)) - \(formatter.string(from: selectedInterval.end.addingTimeInterval(-1)))"
        }
        switch period {
        case .week: return "本周汇总"
        case .month: return "本月汇总"
        case .halfYear: return Calendar.current.component(.month, from: Date()) <= 6 ? "上半年汇总" : "下半年汇总"
        case .year: return "本年汇总"
        case .custom: return "自定义汇总"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    periodPicker
                    summaryCard

                    HStack {
                        Text("今日记录")
                            .font(.title3.weight(.bold))
                        Spacer()
                        Text("共 \(todayTransactions.count) 笔")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if todayTransactions.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(todayTransactions) { item in
                                VStack(alignment: .trailing, spacing: 8) {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedTransactionID = selectedTransactionID == item.id ? nil : item.id
                                        }
                                    } label: {
                                        TransactionRow(item: item)
                                    }
                                    .buttonStyle(.plain)

                                    if selectedTransactionID == item.id {
                                        HStack(spacing: 10) {
                                            Button {
                                                editingTransaction = item
                                                selectedTransactionID = nil
                                            } label: {
                                                Label("修改", systemImage: "pencil")
                                                    .font(.subheadline.weight(.medium))
                                                    .foregroundStyle(.indigo)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 8)
                                                    .background(.indigo.opacity(0.1), in: Capsule())
                                            }

                                            Button(role: .destructive) {
                                                store.delete(item)
                                                selectedTransactionID = nil
                                            } label: {
                                                Label("删除", systemImage: "trash")
                                                    .font(.subheadline.weight(.medium))
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 8)
                                                    .background(.red.opacity(0.1), in: Capsule())
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("战绩")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("新增记录")
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddTransactionView(store: store)
            }
            .sheet(item: $editingTransaction, onDismiss: {
                selectedTransactionID = nil
            }) { item in
                AddTransactionView(store: store, transactionToEdit: item)
            }
            .sheet(isPresented: $showingCustomRange) {
                customRangeSheet
            }
        }
    }

    private var periodPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(SummaryPeriod.allCases) { item in
                    Button {
                        if item == .custom {
                            showingCustomRange = true
                        } else {
                            period = item
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Text(item.rawValue)
                            if item == .custom, period == .custom {
                                Image(systemName: "calendar")
                            }
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 15)
                        .padding(.vertical, 9)
                        .background(period == item ? Color.indigo : Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(period == item ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(periodTitle)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.76))
                    Text(formatMoney(waterUp - waterDown))
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack(spacing: 12) {
                summaryPill(title: "水上", amount: waterUp, icon: "arrow.up.right", color: .mint)
                summaryPill(title: "水下", amount: waterDown, icon: "arrow.down.right", color: .orange)
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(red: 0.27, green: 0.24, blue: 0.78), Color(red: 0.42, green: 0.20, blue: 0.72)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .indigo.opacity(0.2), radius: 16, y: 8)
    }

    private func summaryPill(title: String, amount: Double, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption)
                Text(formatMoney(amount))
                    .font(.subheadline.weight(.semibold))
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 30))
                .foregroundStyle(.secondary)
            Text("今天还没有记录")
                .font(.headline)
            Text("点右上角 +，记下第一笔水上或水下")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var customRangeSheet: some View {
        NavigationStack {
            Form {
                DatePicker("开始日期", selection: $customStart, displayedComponents: .date)
                    .onChange(of: customStart) { _, newStart in
                        if newStart > customEnd { customEnd = newStart }
                    }
                DatePicker("结束日期", selection: $customEnd, in: customStart..., displayedComponents: .date)
            }
            .navigationTitle("自定义汇总")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { showingCustomRange = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        period = .custom
                        showingCustomRange = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

func formatMoney(_ value: Double) -> String {
    String(format: "¥%.2f", value)
}

#Preview {
    ContentView()
}
