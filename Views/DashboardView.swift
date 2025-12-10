//
//  DashboardView.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//


import SwiftUI
import Charts

struct DashboardView: View {
    @ObservedObject var auth: Auth

    @StateObject private var dashboardVM = DashboardViewModel()
    @StateObject private var transaccionesVM = TransaccionesViewModel()
    

    @State private var showError = false
    @State private var selectDate = Date()
    @State private var showTips = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hola, \(auth.user?.name ?? "Usuario")")
                                .font(.title2.bold())
                            Text("Resumen del mes")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            Task { await auth.logout() }
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.title3)
                                .foregroundColor(.red.opacity(0.8))
                                .padding(8)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    HStack {
                        Text("Mes")
                        DatePicker(
                            "",
                            selection: $selectDate,
                            displayedComponents: [.date]
                        )
                        .labelsHidden()
                        .datePickerStyle(.compact)
                    }
                    .padding(.top, 8)

                    Group {
                        if dashboardVM.isLoading {
                            ProgressView("Cargando...")
                                .frame(maxWidth: .infinity, alignment: .center)
                        } else if let resumen = dashboardVM.resumen {
                            resumenCard(resumen: resumen)

                            ingresosEgresosChart(resumen: resumen)

                            if !resumen.gastosCategoria.isEmpty {
                                gastosPorCategoriaChart(gastos: resumen.gastosCategoria)
                            }

                            Button {
                                showTips = true
                            } label: {
                                HStack {
                                    Image(systemName: "lightbulb.max.fill")
                                    Text("Ver consejos de ahorro")
                                }
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color(.systemYellow).opacity(0.2))
                                .foregroundColor(.orange)
                                .cornerRadius(12)
                            }
                            .padding(.top, 4)

                        } else {
                            Text("Sin datos cargados")
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }

                    VStack(spacing: 12) {
                        NavigationLink {
                            TransaccionesListView(auth: auth, viewModel: transaccionesVM)
                        } label: {
                            Text("Ver todas las transacciones")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemBlue))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }

                        NavigationLink {
                            CategoriasListView(auth: auth)
                        } label: {
                            HStack {
                                Image(systemName: "square.grid.2x2.fill")
                                Text("Gestionar categorías")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .foregroundColor(.primary)
                            .cornerRadius(10)
                        }
                    }
                    .padding(.top, 16)

                    Spacer(minLength: 12)
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                Task { await loadSelect() }
            }
            .onChange(of: selectDate) { _ in
                Task { await loadSelect() }
            }
            .alert("Error", isPresented: $showError) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(dashboardVM.errorMessage ?? "Error desconocido")
            }
            .sheet(isPresented: $showTips) {
                ConsejosView(consejos: dashboardVM.consejos)
            }
        }
    }


    @ViewBuilder
    private func resumenCard(resumen: resumenMensual) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Saldo del mes: \(String(format: "%.2f", resumen.saldo))")
                .font(.headline)
                .foregroundColor(resumen.saldo >= 0 ? .green : .red)

            HStack {
                VStack(alignment: .leading) {
                    Text("Ingresos")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.2f", resumen.totalIngresos))
                        .font(.title3.bold())
                        .foregroundColor(.green)
                }

                Spacer()

                VStack(alignment: .leading) {
                    Text("Egresos")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.2f", resumen.totalEgresos))
                        .font(.title3.bold())
                        .foregroundColor(.red)
                }
            }

            if let proyeccion = resumen.saldoProximoMes {
                Divider().padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Proyección de saldo próximo mes")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(String(format: "%.2f", proyeccion))
                        .font(.headline)
                        .foregroundColor(proyeccion >= 0 ? .green : .red)

                    Text(
                        proyeccion >= 0
                        ? "Si mantienes este comportamiento, tu saldo proyectado sería positivo."
                        : "Si mantienes este comportamiento, tu saldo proyectado seguiría siendo negativo."
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    @ViewBuilder
    private func ingresosEgresosChart(resumen: resumenMensual) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ingresos vs Egresos")
                .font(.headline)

            let datos: [(label: String, valor: Double)] = [
                ("Ingresos", resumen.totalIngresos),
                ("Egresos", resumen.totalEgresos)
            ]

            Chart(datos, id: \.label) { item in
                BarMark(
                    x: .value("Tipo", item.label),
                    y: .value("Monto", item.valor)
                )
                .foregroundStyle(item.label == "Ingresos" ? .green : .red)
            }
            .frame(height: 220)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    @ViewBuilder
    private func gastosPorCategoriaChart(gastos: [GastoCategoria]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Gastos por categoría")
                .font(.headline)

            Chart(gastos) { item in
                BarMark(
                    x: .value("Total", item.total),
                    y: .value("Categoría", item.nombre ?? "Sin nombre")
                )
            }
            .frame(height: max(200, CGFloat(gastos.count) * 32))
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }


    private func loadSelect() async {
        let format = DateFormatter()
        format.dateFormat = "yyyy-MM"

        let month = format.string(from: selectDate)
        print("Seleccionado", month)

        await dashboardVM.datos(month: month)
        transaccionesVM.selectedMonth = month

        if dashboardVM.errorMessage != nil {
            showError = true
        }
    }
}

#Preview {
    DashboardView(auth: Auth())
}

