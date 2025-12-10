//
//  Client.swift
//  FinanzasApp
//
//  Created by Liz on 02/12/25.
//

import Foundation

enum apiError: Error, LocalizedError {
    case invalidUrl
    case notData
    case invalidResponse
    case server(String)
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidUrl:
            return "URL invalida"
        case .notData:
            return "No se recibio información"
        case .invalidResponse:
            return "Respuesta invalida"
        case .server(let message):
            return message
        case .unauthorized:
            return "Sesion no autoriizada"
        }
    }
}

struct authResponse: Codable {
    let estatus: Int
    let mensaje: String
    let user: User
    let accessToken: String
    
    enum keys: String, CodingKey {
        case estatus, mensaje, user, accessToken = "access_token"
    }
}

struct categoriasResponse: Codable {
    let estatus: Int
    let categorias: [Categoria]
}

struct categoriaCreateR: Codable {
    let estatus: Int?
    let mensaje: String?
    let categoria: Categoria?
}

struct transaccionesResponse: Codable {
    let estatus: Int
    let transacciones: [Transaccion]
}

struct TransaccionRaw: Decodable {
    let id: Int
    let categoriaId: Int
    let tipo: String
    let monto: String
    let fecha: String
    let descripcion: String?
    let categoria: Categoria?

    enum CodingKeys: String, CodingKey {
        case id
        case categoriaId = "categoria_id"
        case tipo
        case monto
        case fecha
        case descripcion
        case categoria
    }
}

struct TransaccionesRawResponse: Decodable {
    let estatus: Int
    let transacciones: [TransaccionRaw]
}

struct configuracionResponse: Codable {
    let estatus: Int
    let mensaje: String
    let configuracion: Configuracion
}

struct dashboardResponse: Codable {
    let estatus: Int
    let mensaje: String
    let resumen: resumenMensual
}

struct consejosResponse: Codable {
    let estatus: Int
    let mensaje: String
    let consejos: [Consejo]
}

struct transaccionCreateR: Codable {
    let estatus: Int
    let mensaje: String
    let transaccion: Transaccion
}

final class apiClient {
    static let shared = apiClient()
    private init() {}
    
    private let token = "auth_token"
    
    var accessToken: String? {
        get { UserDefaults.standard.string(forKey: token) }
        set { UserDefaults.standard.setValue(newValue, forKey: token) }
    }
    
    private func url(path: String) -> URL {
        Api.baseUrl.appendingPathComponent(path)
    }
    
    private func Request(path: String, method: String = "GET", body: Data? = nil, auth: Bool = false) throws -> URLRequest {
        let url = url(path: path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        if let body = body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        if auth {
            guard let token = accessToken else {
                throw apiError.unauthorized
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }
    
    private func decodeResponse<T: Decodable>(_ data: Data) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }
}

extension apiClient {
    func register(name: String, email: String, password: String) async throws -> authResponse {
        let dataload: [String: Any] = [
            "name": name,
            "email": email,
            "password": password
        ]
        
        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])
        let request = try Request(path: "register", method: "POST", body: body, auth: false)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }
        
        if http.statusCode == 401 {
            throw apiError.unauthorized
        }
        
        if !(200...299).contains(http.statusCode) {
            if let error = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = error["message"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }
        let authR: authResponse = try decodeResponse(data)
        self.accessToken = authR.accessToken
        return authR
    }
    
    func login(email: String, password: String) async throws -> authResponse {
        let dataload: [String: Any] = [
            "email": email,
            "password": password
        ]

        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])

        let request = try Request(
            path: "login",
            method: "POST",
            body: body,
            auth: false
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }

        if http.statusCode == 401 {
            throw apiError.unauthorized
        }

        if !(200...299).contains(http.statusCode) {
            if let errorDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = errorDict["mensaje"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }
        
        let authR: authResponse = try decodeResponse(data)
        self.accessToken = authR.accessToken
        return authR
    }
    
    func logout() async throws {
        let request = try Request(
            path: "logout",
            method: "POST",
            body: nil,
            auth: true
        )

        _ = try await URLSession.shared.data(for: request)
        self.accessToken = nil
    }
}


extension apiClient {
    func categorias() async throws -> [Categoria] {
        let request = try Request(
            path: "categorias",
            method: "GET",
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard
            let http = response as? HTTPURLResponse,
            (200...299).contains(http.statusCode)
        else {
            throw apiError.invalidResponse
        }

        let result: categoriasResponse = try decodeResponse(data)
        return result.categorias
    }
    
    func createCategoria(nombre: String, tipo: String) async throws -> Categoria {
        let dataload: [String: Any] = [
            "nombre": nombre,
            "tipo": tipo
        ]

        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])
        let request = try Request(
            path: "categorias",
            method: "POST",
            body: body,
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }

        if !(200...299).contains(http.statusCode) {
            if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = dict["message"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }

        if let jsonString = String(data: data, encoding: .utf8) {
            print("createCategoria JSON:\n\(jsonString)")
        }


        if let wrapper: categoriaCreateR = try? decodeResponse(data),
           let categoria = wrapper.categoria {
            return categoria
        }

        if let cat: Categoria = try? decodeResponse(data) {
            return cat
        }

        throw apiError.server("Formato inesperado al crear la categoria.")
    }

    
    
    func updateCategoria(id: Int, nombre: String, tipo: String) async throws -> Categoria {
        let dataload: [String: Any] = [
            "nombre": nombre,
            "tipo": tipo
        ]

        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])
        let request = try Request(
            path: "categorias/\(id)",
            method: "PUT",
            body: body,
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }

        if !(200...299).contains(http.statusCode) {
            if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = dict["message"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }

        if let jsonString = String(data: data, encoding: .utf8) {
            print("updateCategoria JSON:\n\(jsonString)")
        }

        if let wrapper: categoriaCreateR = try? decodeResponse(data),
           let categoria = wrapper.categoria {
            return categoria
        }

        if let cat: Categoria = try? decodeResponse(data) {
            return cat
        }

        throw apiError.server("Formato inesperado al actualizar la categoria.")
    }

    
    
    func deleteCategoria(id: Int) async throws {
        let request = try Request(
            path: "categorias/\(id)",
            method: "DELETE",
            auth: true
        )

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw apiError.invalidResponse
        }
    }
}

extension apiClient {
    func transacciones(month: String? = nil) async throws -> [Transaccion] {
        var components = URLComponents(
            url: Api.baseUrl.appendingPathComponent("transacciones"),
            resolvingAgainstBaseURL: false
        )

        if let month = month {
            components?.queryItems = [
                URLQueryItem(name: "month", value: month)
            ]
        }

        guard let url = components?.url else {
            throw apiError.invalidUrl
        }

        var request = try Request(
            path: "transacciones",
            method: "GET",
            auth: true
        )
        request.url = url

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw apiError.invalidResponse
        }

        print("GET transacciones",
              String(data: data, encoding: .utf8) ?? "no legible")

        let decoder = JSONDecoder()
        let rawResponse = try decoder.decode(TransaccionesRawResponse.self, from: data)

        let items: [Transaccion] = rawResponse.transacciones.map { raw in
            Transaccion(
                id: raw.id,
                categoriaId: raw.categoriaId,
                tipo: raw.tipo,
                monto: Double(raw.monto) ?? 0,
                fecha: raw.fecha,
                descripcion: raw.descripcion,
                categoria: raw.categoria
            )
        }

        return items
    }

    
    
    func createTransaccion(
        categoriaId: Int,
        tipo: String,
        monto: Double,
        fecha: String,
        descripcion: String?
    ) async throws -> Transaccion {
        var dataload: [String: Any] = [
            "categoria_id": categoriaId,
            "tipo": tipo,
            "monto": monto,
            "fecha": fecha
        ]

        if let descripcion = descripcion {
            dataload["descripcion"] = descripcion
        }

        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])

        let request = try Request(
            path: "transacciones",
            method: "POST",
            body: body,
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }

        if !(200...299).contains(http.statusCode) {
            if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = dict["message"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }

        if let jsonString = String(data: data, encoding: .utf8) {
            print("createTransaccion JSON:\n\(jsonString)")
        }

        guard let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let transDict = dict["transaccion"] as? [String: Any] else {
            throw apiError.server("No se encontró el objeto 'transaccion' en la respuesta.")
        }

        return try mapTransaccion(from: transDict)
    }
 

    
    func updateTransaccion(
        id: Int,
        categoriaId: Int,
        tipo: String,
        monto: Double,
        fecha: String,
        descripcion: String?
    ) async throws -> Transaccion {
        var dataload: [String: Any] = [
            "categoria_id": categoriaId,
            "tipo": tipo,
            "monto": monto,
            "fecha": fecha
        ]

        if let descripcion = descripcion {
            dataload["descripcion"] = descripcion
        }

        let body = try JSONSerialization.data(withJSONObject: dataload, options: [])

        let request = try Request(
            path: "transacciones/\(id)",
            method: "PUT",
            body: body,
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }

        if !(200...299).contains(http.statusCode) {
            if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = dict["message"] as? String {
                throw apiError.server(message)
            }
            throw apiError.invalidResponse
        }

        if let jsonString = String(data: data, encoding: .utf8) {
            print("updateTransaccion JSON:\n\(jsonString)")
        }

        guard let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let transDict = dict["transaccion"] as? [String: Any] else {
            throw apiError.server("No se encontró el objeto 'transaccion' en la respuesta.")
        }

        return try mapTransaccion(from: transDict)
    }


    
    func deleteTransaccion(id: Int) async throws {
        let request = try Request(
            path: "transacciones/\(id)",
            method: "DELETE",
            auth: true
        )

        let (_, response) = try await URLSession.shared.data(for: request)

        guard
            let http = response as? HTTPURLResponse,
            (200...299).contains(http.statusCode)
        else {
            throw apiError.invalidResponse
        }
    }
    
    private func mapTransaccion(from dict: [String: Any]) throws -> Transaccion {
        let id = dict["id"] as? Int ?? 0
        let categoriaId = dict["categoria_id"] as? Int ?? 0
        let tipo = dict["tipo"] as? String ?? ""
        let fecha = dict["fecha"] as? String ?? ""
        let descripcion = dict["descripcion"] as? String
        let monto: Double
        
        if let d = dict["monto"] as? Double {
            monto = d
        } else if let s = dict["monto"] as? String,
                  let d = Double(s) {
            monto = d
        } else {
            monto = 0
        }

        var categoria: Categoria? = nil
        if let catDict = dict["categoria"] as? [String: Any],
           let catId = catDict["id"] as? Int,
           let nombre = catDict["nombre"] as? String,
           let tipoCat = catDict["tipo"] as? String {
            categoria = Categoria(id: catId, nombre: nombre, tipo: tipoCat)
        }

        return Transaccion(
            id: id,
            categoriaId: categoriaId,
            tipo: tipo,
            monto: monto,
            fecha: fecha,
            descripcion: descripcion,
            categoria: categoria
        )
    }

}

extension apiClient {
    func configuracion() async throws -> Configuracion {
        let request = try Request(
            path: "configuracion",
            method: "GET",
            auth: true
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw apiError.invalidResponse
        }

        let result: configuracionResponse = try decodeResponse(data)
        return result.configuracion
    }
}

extension apiClient {
    func consejos(month: String? = nil) async throws -> [Consejo] {
        var components = URLComponents(
            url: Api.baseUrl.appendingPathComponent("consejos"),
            resolvingAgainstBaseURL: false
        )

        if let month = month {
            components?.queryItems = [
                URLQueryItem(name: "month", value: month)
            ]
        }

        guard let url = components?.url else {
            throw apiError.invalidUrl
        }

        var request = try Request(
            path: "consejos",
            method: "GET",
            auth: true
        )
        request.url = url

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw apiError.invalidResponse
        }
        
        if http.statusCode == 204 || data.isEmpty {
            return []
        }
        
        guard (200...299).contains(http.statusCode) else {
            throw apiError.invalidResponse
        }

        let result: consejosResponse = try decodeResponse(data)
        return result.consejos
    }
}

extension apiClient {
    func dashboard(month: String? = nil) async throws -> resumenMensual {
        var components = URLComponents(
            url: Api.baseUrl.appendingPathComponent("dashboard/resumen"),
            resolvingAgainstBaseURL: false
        )
        
        if let month = month {
            components?.queryItems = [
                URLQueryItem(name: "month", value: month)
            ]
        }
        
        guard let url = components?.url else {
            throw apiError.invalidUrl
        }
        
        var request = try Request(
            path: "dashboard/resumen",
            method: "GET",
            auth: true
        )
        request.url = url
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard
            let http = response as? HTTPURLResponse,
            (200...299).contains(http.statusCode)
        else {
            throw apiError.invalidResponse
        }
        
        
        let result: dashboardResponse = try decodeResponse(data)
        return result.resumen
    }
}

