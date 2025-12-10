//
//  TransaccionesListView.swift
//  FinanzasApp
//
//  Created by Liz on 09/12/25.
//

import SwiftUI

struct TransaccionesListView: View {
    @ObservedObject var auth: Auth
    @ObservedObject var viewModel: TransaccionesViewModel

    @State private var mostrandoFormulario = false
    @State private var transaccionEditando: Transaccion?
    @State private var mostrandoError = false

    var body: some View {
        List {
            if viewModel.transacciones.isEmpty {
                Text("No hay transacciones registradas.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.transacciones) { trans in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(trans.categoria?.nombre ?? "Sin categoria")
                                .font(.headline)
                            if let desc = trans.descripcion, !desc.isEmpty {
                                Text(desc)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(trans.fechaF)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Image(systemName: trans.esIngreso ? "arrow.down.circle.fill"
                                                             : "arrow.up.circle.fill")
                                .foregroundColor(trans.esIngreso ? .green : .red)

                            Text(String(format: "%.2f", trans.monto))
                                .font(.headline)
                                .foregroundColor(trans.esIngreso ? .green : .red)
                        }
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        transaccionEditando = trans
                        mostrandoFormulario = true
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            transaccionEditando = trans
                            mostrandoFormulario = true
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        .tint(.blue)

                        Button(role: .destructive) {
                            Task {
                                if let index = viewModel.transacciones.firstIndex(where: { $0.id == trans.id }) {
                                    let offsets = IndexSet(integer: index)
                                    await viewModel.eliminarTransaccion(at: offsets)
                                    if viewModel.errorMessage != nil {
                                        mostrandoError = true
                                    }
                                }
                            }
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .navigationTitle("Transacciones")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    transaccionEditando = nil
                    mostrandoFormulario = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $mostrandoFormulario) {
            TransaccionFormView(
                viewModel: viewModel,
                transaccionEditando: transaccionEditando
            )
        }
        .alert("Error", isPresented: $mostrandoError) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Error desconocido")
        }
        .task {
            if viewModel.transacciones.isEmpty {
                await viewModel.cargarTransacciones()
                if viewModel.errorMessage != nil {
                    mostrandoError = true
                }
            }
        }
    }
}

#Preview {
    let auth = Auth()
    let vm = TransaccionesViewModel()
    return NavigationStack {
        TransaccionesListView(auth: auth, viewModel: vm)
    }
}
