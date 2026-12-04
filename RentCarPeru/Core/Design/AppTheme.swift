import SwiftUI

// Gussoft
enum AppTheme {
    // Paleta principal: azul petróleo, verde azulado y marfil.
    static let primary = Color(red: 0.10, green: 0.20, blue: 0.30)
    static let secondary = Color(red: 0.12, green: 0.55, blue: 0.50)
    static let surface = Color(red: 0.94, green: 0.95, blue: 0.92)
    static let background = surface
    static let accent = secondary
    static let success = secondary
    static let secondaryText = primary.opacity(0.66)
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(AppTheme.primary.opacity(configuration.isPressed ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 14))
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

struct SectionTitle: View {
    let title: String
    var action: String? = nil
    var onAction: (() -> Void)? = nil
    var body: some View {
        HStack {
            Text(title).font(.system(size: 19, weight: .bold)).foregroundStyle(AppTheme.primary)
            Spacer()
            if let action, let onAction { Button(action, action: onAction).font(.subheadline.weight(.semibold)) }
        }
    }
}

struct StatusPill: View {
    let value: String
    private var color: Color {
        switch value.uppercased() {
        case "AVAILABLE", "PAID", "COMPLETED", "CONFIRMED": AppTheme.secondary
        case "CANCELLED", "FAILED", "INACTIVE": AppTheme.primary
        case "RENTED", "ACTIVE": AppTheme.primary
        default: AppTheme.secondary
        }
    }
    var body: some View {
        Text(value.replacingOccurrences(of: "_", with: " "))
            .font(.system(size: 10, weight: .bold)).textCase(.uppercase)
            .padding(.horizontal, 10).padding(.vertical, 7)
            .foregroundStyle(color).background(color.opacity(0.10), in: Capsule())
    }
}
