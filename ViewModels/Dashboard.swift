//
//  Dashboard.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//

import Foundation
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var resumen: resumenMensual?
    @Published var transacciones: [Transaccion] = []
    @Published var consejos: [Consejo] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func datos(month: String? = nil) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {

            let resumen = try await apiClient.shared.dashboard(month: month)
            self.resumen = resumen
            
            let trans = try await apiClient.shared.transacciones(month: month)
            self.transacciones = trans
            
            let consejos = try await apiClient.shared.consejos(month: month)
            self.consejos = consejos
            
        } catch let error as apiError {
            self.errorMessage = error.localizedDescription
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}

