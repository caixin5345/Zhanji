import SwiftUI

struct TransactionRow: View {
    let item: MoneyTransaction

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundStyle(iconColor)
                .frame(width: 42, height: 42)
                .background(iconColor.opacity(0.13), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                Text(item.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(item.type == .income ? "+" : "-")\(formatMoney(item.amount))")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(item.type == .income ? .green : .primary)
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var iconName: String {
        item.type.symbol
    }

    private var iconColor: Color {
        item.type == .income ? .green : .indigo
    }
}

