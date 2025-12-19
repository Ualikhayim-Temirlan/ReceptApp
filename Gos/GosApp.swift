//
//  GosApp.swift
//  Gos
//
//  Created by Тамерлан Уалихайим on 19.12.2025.
//

import SwiftUI
import SwiftData

@main
struct GosApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Recipe.self, Ingredient.self])
    }
}
