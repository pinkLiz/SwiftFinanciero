//
//  Transaccion.swift
//  FinanzasApp
//
//  Created by Liz on 04/12/25.
//

import Foundation

struct Transaccion: Codable, Identifiable {
    let id: Int
    let categoriaId: Int
    let tipo: String
    let monto: Double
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

    init(
        id: Int,
        categoriaId: Int,
        tipo: String,
        monto: Double,
        fecha: String,
        descripcion: String?,
        categoria: Categoria?
    ) {
        self.id = id
        self.categoriaId = categoriaId
        self.tipo = tipo
        self.monto = monto
        self.fecha = fecha
        self.descripcion = descripcion
        self.categoria = categoria
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        id = try c.decode(Int.self, forKey: .id)
        categoriaId = try c.decode(Int.self, forKey: .categoriaId)
        tipo = try c.decode(String.self, forKey: .tipo)
        fecha = try c.decode(String.self, forKey: .fecha)
        descripcion = try c.decodeIfPresent(String.self, forKey: .descripcion)
        categoria = try c.decodeIfPresent(Categoria.self, forKey: .categoria)

        if let d = try? c.decode(Double.self, forKey: .monto) {
            monto = d
        } else if let s = try? c.decode(String.self, forKey: .monto),
                  let d = Double(s) {
            monto = d
        } else {
            monto = 0
        }
    }

    var esIngreso: Bool {
        tipo == "ingreso"
    }

    var fechaF: String {
        let format = DateFormatter()
        format.dateFormat = "dd/MM/yyyy"
        format.locale = Locale(identifier: "es_MX")
        
        let outFormat = DateFormatter()
        outFormat.dateStyle = .short
        outFormat.locale = Locale(identifier: "es_MX")
        
        if let date = format.date(from: fecha) {
            return outFormat.string(from: date)
        } else {
            return fecha
        }
    }
}

