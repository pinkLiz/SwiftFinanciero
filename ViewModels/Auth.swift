//
//  Auth.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//

import Foundation
import Combine

@MainActor
final class Auth: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage : String?
    @Published var isAuthenticated: Bool = false
    @Published var user: User?
    
    func login() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        do{
            let response = try await apiClient.shared.login(email: email, password: password)
            user = response.user
            isAuthenticated = true
        } catch let error as apiError {
            isAuthenticated = false
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
    }
    
    func register(name: String) async {
        errorMessage = nil
        isLoading = true
        
        defer { isLoading = false }
        
        do {
            let response = try await apiClient.shared.register(name: name, email: email, password: password)
            user = response.user
            isAuthenticated = true
        } catch let error as apiError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func logout() async {
        do {
            try await apiClient.shared.logout()
        } catch {
            
        }
        
        user = nil
        isAuthenticated = false
        email = ""
        password = ""
    }
        
}
