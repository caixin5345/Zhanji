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
                Text("\(item.category) · \(item.date.formatted(date: .omitted, time: .shortened))")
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
        switch item.category {
        case "餐饮": return "fork.knife"
        case "交通": return "car.fill"
        case "购物": return "bag.fill"
        case "居住": return "house.fill"
        case "工资": return "briefcase.fill"
        default: return item.type.symbol
        }
    }

    private var iconColor: Color {
        item.type == .income ? .green : .indigo
    }
}

