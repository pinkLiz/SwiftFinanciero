//
//  Categorias.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//

import Foundation
import Combine

@MainActor
final class CategoriasViewModel: ObservableObject {
    @Published var categorias: [Categoria] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func cargar() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data = try await apiClient.shared.categorias()
            self.categorias = data
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func crear(nombre: String, tipo: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let nueva = try await apiClient.shared.createCategoria(nombre: nombre, tipo: tipo)
            categorias.append(nueva)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func actualizar(categoria: Categoria, nombre: String, tipo: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let actualizada = try await apiClient.shared.updateCategoria(
                id: categoria.id,
                nombre: nombre,
                tipo: tipo
            )

            if let index = categorias.firstIndex(where: { $0.id == categoria.id }) {
                categorias[index] = actualizada
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func eliminar(at offsets: IndexSet) async {
        guard let index = offsets.first else { return }
        let cat = categorias[index]

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await apiClient.shared.deleteCategoria(id: cat.id)
            categorias.remove(at: index)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
