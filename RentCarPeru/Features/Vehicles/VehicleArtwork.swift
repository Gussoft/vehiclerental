import SwiftUI

// Imágenes de referencia por categoría. No representan necesariamente el vehículo publicado.
enum VehicleArtwork {
    static let carURL = URL(
        string: "https://images.unsplash.com/photo-1749058983469-11eaef8d7bc5?auto=format&fit=crop&w=1400&q=85")!
    
    static let truckURL = URL(
        string: "https://images.unsplash.com/photo-1509510779868-337c9f58ad54?auto=format&fit=crop&w=1400&q=85")!
    
    static func url(for category: String) -> URL {
        category.uppercased().contains("CAMION") ? truckURL : carURL
    }
}

struct VehicleImage: View {
    let category: String
    var height: CGFloat = 150
    var body: some View {
        AsyncImage(url: VehicleArtwork.url(for: category)) { phase in
            switch phase {
            case .success(let image): image.resizable().scaledToFill()
            case .failure: placeholder
            case .empty:
                ZStack {
                    AppTheme.background
                    ProgressView()
                }
            @unknown default: placeholder
            }
        }
        .frame(maxWidth: .infinity).frame(height: height).clipped()
        .background(AppTheme.background)
    }
    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [
                    AppTheme.primary.opacity(0.12),
                    AppTheme.primary.opacity(0.04),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(
                systemName: category.uppercased().contains("CAMION")
                    ? "truck.pickup.side.fill" : "car.side.fill"
            )
            .font(.system(size: height * 0.36)).foregroundStyle(
                AppTheme.primary.opacity(0.65)
            )
        }
    }
}

struct VehicleCard: View {
    let vehicle: VehicleDTO
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                VehicleImage(category: vehicle.category, height: 155)
                StatusPill(value: vehicle.status).padding(12)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(vehicle.displayName).font(.headline).foregroundStyle(
                    AppTheme.primary
                )
                Text(
                    "\(vehicle.year ?? 0) · \(vehicle.category) · \(vehicle.seats ?? 0) asientos"
                ).font(.caption).foregroundStyle(AppTheme.secondaryText)
                HStack(alignment: .firstTextBaseline) {
                    Text("S/ \(vehicle.dailyRate, specifier: "%.2f")").font(
                        .title3.bold()
                    ).foregroundStyle(AppTheme.primary)
                    Text("/ día").font(.caption).foregroundStyle(
                        AppTheme.secondaryText
                    )
                    Spacer()
                    Text(vehicle.plate).font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }.padding(14)
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 18)).clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18).stroke(Color.black.opacity(0.04))
        )
    }
}
