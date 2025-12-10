//
//  Configuracion.swift
//  FinanzasApp
//
//  Created by Liz on 04/12/25.
//

import Foundation

struct Configuracion: Codable {
    let id: Int
    let max_porcentaje_gasto_total: Double
    let max_incremento_mensual: Double
}
