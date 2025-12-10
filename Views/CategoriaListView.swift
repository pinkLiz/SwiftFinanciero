//
//  CategoriaListView.swift
//  FinanzasApp
//
//  Created by Liz on 08/12/25.
//

import SwiftUI

struct CategoriasListView: View {
    @ObservedObject var auth: Auth
    @StateObject private var viewModel = CategoriasViewModel()
    @State private var mostrandoFormulario = false
    @State private var categoriaEditando: Categoria?
    @State private var mostrandoError = false

    var body: some View {
        List {
            if viewModel.categorias.isEmpty {
                Text("No hay categorias registradas")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.categorias) { cat in
                    Button {
                        categoriaEditando = cat
                        mostrandoFormulario = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(cat.nombre)
                                    .font(.headline)
                                Text(cat.tipo.capitalized)
                                    .font(.caption)
                                    .foregroundStyle(cat.tipo == "ingreso" ? .green : .red)
                            }
                            Spacer()
                        }
                    }
                }
                .onDelete { offsets in
                    Task {
                        await viewModel.eliminar(at: offsets)
                        if viewModel.errorMessage != nil {
                            mostrandoError = true
                        }
                    }
                }
            }
        }
        .navigationTitle("Categorias")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    categoriaEditando = nil
                    mostrandoFormulario = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $mostrandoFormulario) {
            CategoriaFormView(viewModel: viewModel, categoriaEditando: categoriaEditando)
        }
        .alert("Error", isPresented: $mostrandoError) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Error desconocido")
        }
        .task {
            if viewModel.categorias.isEmpty {
                await viewModel.cargar()
                if viewModel.errorMessage != nil {
                    mostrandoError = true
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        CategoriasListView(auth: Auth())
    }
}
