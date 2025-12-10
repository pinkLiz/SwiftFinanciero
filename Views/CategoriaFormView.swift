//
//  CategoriaFormView.swift
//  FinanzasApp
//
//  Created by Liz on 08/12/25.
//

import SwiftUI

struct CategoriaFormView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CategoriasViewModel
    let categoriaEditando: Categoria?
    @State private var nombre: String = ""
    @State private var tipo: String = "egreso"

    var esEdicion: Bool { categoriaEditando != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos de la categoria") {
                    TextField("Nombre", text: $nombre)

                    Picker("Tipo", selection: $tipo) {
                        Text("Ingreso").tag("ingreso")
                        Text("Egreso").tag("egreso")
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle(esEdicion ? "Editar categoria" : "Nueva categoria")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(esEdicion ? "Guardar" : "Crear") {
                        Task { await guardar() }
                    }
                    .disabled(nombre.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let cat = categoriaEditando {
                    nombre = cat.nombre
                    tipo = cat.tipo
                }
            }
        }
    }

    private func guardar() async {
        let nombreTrim = nombre.trimmingCharacters(in: .whitespaces)
        guard !nombreTrim.isEmpty else { return }

        if let cat = categoriaEditando {
            await viewModel.actualizar(categoria: cat, nombre: nombreTrim, tipo: tipo)
        } else {
            await viewModel.crear(nombre: nombreTrim, tipo: tipo)
        }

        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}
