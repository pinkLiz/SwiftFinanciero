📱 FinanzasApp – Aplicación iOS en SwiftUI

FinanzasApp es una aplicación móvil desarrollada en SwiftUI, diseñada para ayudar al usuario a tomar control de sus finanzas personales.
La app se conecta a una API en Laravel y permite gestionar ingresos, egresos, categorías, visualizar gráficas y recibir consejos inteligentes basados en reglas.

🚀 Características principales

🔐 Registro e inicio de sesión seguro (API + tokens).

💸 CRUD completo de transacciones (ingresos y egresos).

🏷 Gestión de categorías (crear, editar y eliminar).

📊 Dashboard con gráficas usando Charts:

Ingresos vs egresos

Gastos por categoría

Saldo mensual

Proyección del saldo futuro

💡 Consejos de ahorro basados en una IA de reglas.

🎨 UI limpia y moderna usando SwiftUI + MVVM.

🍎 App compatible con iOS 17+.

📂 Tecnologías usadas

Swift 5.9

SwiftUI

MVVM Architecture

Charts Framework

URLSession / async-await

Keychain/StateObject/ObservedObject

Laravel API (backend externo)

📦 Requisitos

Xcode 15+

iOS 17+

macOS Ventura o superior

Backend configurado (API en Laravel)  


▶️ Funcionalidades principales
🔐 Login / Registro

La vista Login.swift permite:

Crear cuenta → POST /register

Iniciar sesión → POST /login

Después del login, el usuario entra directamente al dashboard.

💵 CRUD de Transacciones

Incluye:

Listado por mes

Crear transacción

Editar transacción

Eliminar transacción

📊 Dashboard con gráficas

Usa Charts para mostrar:

Ingresos vs Egresos

Gastos por categoría

Saldo mensual

Proyección del próximo mes

🔌 Configuración de la API
Edita este archivo:

ApiClient.swift


Y cambia la URL base:

static let baseURL = "http://127.0.0.1:8000/api"


Si usas un dispositivo físico, coloca la IP de tu máquina:

static let baseURL = "http://192.168.1.100:8000/api"
