//
//  Categoria.swift
//  FinanzasApp
//
//  Created by Liz on 04/12/25.
//

import Foundation

struct Categoria: Codable, Identifiable, Hashable {
    let id: Int
    let nombre: String
    let tipo: String
}
