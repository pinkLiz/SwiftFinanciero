//
//  Resumen.swift
//  FinanzasApp
//
//  Created by Liz on 04/12/25.
//


import Foundation

struct resumenMensual: Codable {
    let month: String
    let totalIngresos: Double
    let totalEgresos: Double
    let saldo: Double
    let gastosCategoria: [GastoCategoria]
    let saldoProximoMes: Double?
}

struct GastoCategoria: Codable, Identifiable {
    let categoriaId: Int
    let nombre: String?
    let tipo: String?
    let total: Double
    let porcentaje: Double

    var id: Int { categoriaId }
}


