import SwiftUI

struct ContentView: View {
    @StateObject private var store = TransactionStore()
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    summaryCard

                    HStack {
                        Text("今日记录")
                            .font(.title3.weight(.bold))
                        Spacer()
                        Text("共 (store.todayTransactions.count) 笔")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if store.todayTransactions.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(store.todayTransactions) { item in
                                TransactionRow(item: item)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            store.delete(item)
                                        } label: {
                                            Label("删除", systemImage: "trash")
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
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("今日结余")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.72))
                    Text(formatMoney(store.todayBalance))
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack(spacing: 12) {
                summaryPill(title: "收入", amount: store.todayIncome, icon: "arrow.up.right", color: .mint)
                summaryPill(title: "支出", amount: store.todayExpense, icon: "arrow.down.right", color: .orange)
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
            Text("还没有今天的记录")
                .font(.headline)
            Text("点右上角 +，记下第一笔收支")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

func formatMoney(_ value: Double) -> String {
    String(format: "¥%.2f", value)
}

#Preview {
    ContentView()
}

