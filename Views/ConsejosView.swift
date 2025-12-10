//
//  ConsejosView.swift
//  FinanzasApp
//
//  Created by Liz on 08/12/25.
//

import SwiftUI

struct ConsejosView: View {
    let consejos: [Consejo]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if consejos.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("No hay consejos para este mes.")
                            .font(.body)
                        Text("Cuando registres mas ingresos y egresos, veras recomendaciones personalizadas.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                } else {
                    ForEach(consejos, id: \.codigo) { consejo in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "lightbulb.max.fill")
                                .font(.title3)
                                .foregroundColor(.yellow)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(consejo.codigo.replacingOccurrences(of: "_", with: " "))
                                    .font(.caption.bold())
                                    .textCase(.uppercase)
                                    .foregroundStyle(.secondary)

                                Text(consejo.mensaje)
                                    .font(.body)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .navigationTitle("Consejos de ahorro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}
