//
//  Transacciones.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//

import Foundation
import Combine


@MainActor
final class TransaccionesViewModel: ObservableObject {
    @Published var transacciones: [Transaccion] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedMonth: String? = nil

    func cargarTransacciones() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data = try await apiClient.shared.transacciones(month: selectedMonth)
            self.transacciones = data
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func crearTransaccion(
        categoriaId: Int,
        tipo: String,
        monto: Double,
        fecha: Date,
        descripcion: String?
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let fechaStr = formatter.string(from: fecha)

        do {
            let nueva = try await apiClient.shared.createTransaccion(
                categoriaId: categoriaId,
                tipo: tipo,
                monto: monto,
                fecha: fechaStr,
                descripcion: descripcion
            )
            transacciones.insert(nueva, at: 0)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func actualizarTransaccion(
        transaccion: Transaccion,
        categoriaId: Int,
        tipo: String,
        monto: Double,
        fecha: Date,
        descripcion: String?
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let fechaStr = formatter.string(from: fecha)

        do {
            let actualizada = try await apiClient.shared.updateTransaccion(
                id: transaccion.id,
                categoriaId: categoriaId,
                tipo: tipo,
                monto: monto,
                fecha: fechaStr,
                descripcion: descripcion
            )

            if let index = transacciones.firstIndex(where: { $0.id == transaccion.id }) {
                transacciones[index] = actualizada
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func eliminarTransaccion(at offsets: IndexSet) async {
        guard let index = offsets.first else { return }
        let trans = transacciones[index]

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await apiClient.shared.deleteTransaccion(id: trans.id)
            transacciones.remove(at: index)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
