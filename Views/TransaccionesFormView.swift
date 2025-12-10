//
//  TransaccionesFormView.swift
//  FinanzasApp
//
//  Created by Liz on 09/12/25.
//
import SwiftUI

struct TransaccionFormView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: TransaccionesViewModel
    let transaccionEditando: Transaccion?

    @StateObject private var categoriasVM = CategoriasViewModel()

    @State private var categoriaSeleccionada: Categoria?
    @State private var tipo: String = "egreso"
    @State private var monto: String = ""
    @State private var fecha: Date = Date()
    @State private var descripcion: String = ""
    @State private var mostrarError = false

    var esEdicion: Bool {
        transaccionEditando != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos") {
                    Picker("Categoria", selection: $categoriaSeleccionada) {
                        Text("Selecciona una categoria")
                            .tag(Optional<Categoria>.none)

                        ForEach(categoriasVM.categorias) { cat in
                            Text(cat.nombre)
                                .tag(Optional(cat))
                        }
                    }

                    Picker("Tipo", selection: $tipo) {
                        Text("Ingreso").tag("ingreso")
                        Text("Egreso").tag("egreso")
                    }
                    .pickerStyle(.segmented)

                    TextField("Monto", text: $monto)
                        .keyboardType(.decimalPad)

                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)

                    TextField("Descripción", text: $descripcion, axis: .vertical)
                }
            }
            .navigationTitle(esEdicion ? "Editar transacción" : "Nueva transacción")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(esEdicion ? "Guardar" : "Crear") {
                        Task { await guardar() }
                    }
                    .disabled(!validarFormulario)
                }
            }
            .onAppear {
                Task { await cargarCategoriasYSetup() }
            }
        }
    }

    private var validarFormulario: Bool {
        categoriaSeleccionada != nil &&
        !monto.isEmpty &&
        Double(monto) != nil
    }

    private func cargarCategoriasYSetup() async {
        if categoriasVM.categorias.isEmpty {
            await categoriasVM.cargar()
        }

        if let t = transaccionEditando {
            tipo = t.tipo
            monto = String(t.monto)
            descripcion = t.descripcion ?? ""

            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd"
            if let d = f.date(from: t.fecha) {
                fecha = d
            }

            if let cat = t.categoria {
                categoriaSeleccionada = categoriasVM.categorias.first(where: { $0.id == cat.id })
            } else {
                categoriaSeleccionada = categoriasVM.categorias.first(where: { $0.id == t.categoriaId })
            }
        }
    }

    private func guardar() async {
        print("Guardar transaccion")
        guard let montoDouble = Double(monto),
              let cat = categoriaSeleccionada else { return }

        if let t = transaccionEditando {
            await viewModel.actualizarTransaccion(
                transaccion: t,
                categoriaId: cat.id,
                tipo: tipo,
                monto: montoDouble,
                fecha: fecha,
                descripcion: descripcion.isEmpty ? nil : descripcion
            )
        } else {
            await viewModel.crearTransaccion(
                categoriaId: cat.id,
                tipo: tipo,
                monto: montoDouble,
                fecha: fecha,
                descripcion: descripcion.isEmpty ? nil : descripcion
            )
        }

        if let error = viewModel.errorMessage {
            print("Error al guardar: \(error)")
            mostrarError = true
        } else {
            print("Guardado")
            dismiss()
        }
    }
}
