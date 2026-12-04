import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var session: SessionStore
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Explorar", systemImage: "car.side") }
            MyRentalsView().tabItem {
                Label("Mis alquileres", systemImage: "calendar")
            }
            ProfileView().tabItem {
                Label("Mi cuenta", systemImage: "person.crop.circle")
            }
            if session.isAdmin {
                AdminDashboardView().tabItem {
                    Label("Administrar", systemImage: "slider.horizontal.3")
                }
            }
        }
    }
}

struct HomeView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var agencies: [AgencyDTO] = []
    @State private var vehicles: [VehicleDTO] = []
    @State private var department = "Ica"
    @State private var start =
        Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
    @State private var end =
        Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now
    @State private var loading = false
    @State private var error: String?
    @State private var selectedCategory = "Todos"
    private let service = RentCarService.shared
    private var departments: [String] {
        Array(Set(agencies.map(\.department))).sorted()
    }
    
    private var filtered: [VehicleDTO] {
        selectedCategory == "Todos"
            ? vehicles
            : vehicles.filter {
                $0.category.uppercased().contains(selectedCategory.uppercased())
            }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(
                                "Hola, \(session.user?.firstName ?? "viajero")"
                            ).font(.subheadline).foregroundStyle(
                                .white.opacity(0.85)
                            )
                            Text("Encuentra tu próximo vehículo").font(
                                .system(size: 25, weight: .bold)
                            ).foregroundStyle(.white)
                            Text("Muévete a tu ritmo por todo el Perú").font(
                                .subheadline
                            ).foregroundStyle(.white.opacity(0.8))
                        }.frame(maxWidth: .infinity, alignment: .leading)
                            .padding(22).background(
                                AppTheme.primary,
                                in: RoundedRectangle(cornerRadius: 22)
                            )
                        VStack(alignment: .leading, spacing: 13) {
                            SectionTitle(title: "Busca disponibilidad")
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundStyle(AppTheme.accent)
                                    Text("Departamento").font(
                                        .subheadline.weight(.medium)
                                    )
                                    Spacer()
                                    Picker(
                                        "Departamento",
                                        selection: $department
                                    ) {
                                        ForEach(
                                            departments.isEmpty
                                                ? [department] : departments,
                                            id: \.self
                                        ) { Text($0).tag($0) }
                                    }.labelsHidden()
                                }
                                Divider()
                                DatePicker(
                                    "Recojo",
                                    selection: $start,
                                    in: Date()...,
                                    displayedComponents: [
                                        .date, .hourAndMinute,
                                    ]
                                )
                                DatePicker(
                                    "Devolución",
                                    selection: $end,
                                    in: start.addingTimeInterval(3600)...,
                                    displayedComponents: [
                                        .date, .hourAndMinute,
                                    ]
                                )
                                Button {
                                    Task { await search() }
                                } label: {
                                    Label(
                                        "Buscar vehículos",
                                        systemImage: "magnifyingglass"
                                    )
                                }.buttonStyle(PrimaryButtonStyle())
                            }.padding(16).background(
                                .white,
                                in: RoundedRectangle(cornerRadius: 18)
                            )
                        }
                        HStack {
                            SectionTitle(title: "Vehículos disponibles")
                            Spacer()
                        }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(
                                    ["Todos", "AUTO", "CAMIONETA"],
                                    id: \.self
                                ) { item in
                                    Button(item) { selectedCategory = item }
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 15).padding(
                                            .vertical,
                                            9
                                        )
                                        .foregroundStyle(
                                            selectedCategory == item
                                                ? .white : AppTheme.primary
                                        )
                                        .background(
                                            selectedCategory == item
                                                ? AppTheme.primary : .white,
                                            in: Capsule()
                                        )
                                }
                            }
                        }
                        if loading {
                            ProgressView("Buscando vehículos...").frame(
                                maxWidth: .infinity
                            ).padding()
                        } else if let error {
                            Text(error).foregroundStyle(.red).font(.footnote)
                        } else if filtered.isEmpty {
                            ContentUnavailableView(
                                "Sin vehículos",
                                systemImage: "car.side",
                                description: Text(
                                    "Ajusta las fechas o el departamento y vuelve a buscar."
                                )
                            )
                        } else {
                            LazyVStack(spacing: 14) {
                                ForEach(filtered) { vehicle in
                                    NavigationLink {
                                        VehicleDetailView(
                                            vehicle: vehicle,
                                            start: start,
                                            end: end,
                                            agencies: agencies
                                        )
                                    } label: {
                                        VehicleCard(vehicle: vehicle)
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }.padding(18)
                }
            }
            .navigationBarHidden(true)
            .task { await loadInitial() }
        }
    }
    
    private func loadInitial() async {
        do {
            agencies = try await service.agencies()
            if let first = departments.first { department = first }
            await search()
        } catch { self.error = error.localizedDescription }
    }
    
    private func search() async {
        guard end > start else {
            error = "La devolución debe ser posterior al recojo."
            return
        }
        loading = true
        error = nil
        do {
            vehicles = try await service.available(
                department: department,
                start: start,
                end: end
            )
        } catch {
            self.error = error.localizedDescription
            vehicles = []
        }
        loading = false
    }
}
