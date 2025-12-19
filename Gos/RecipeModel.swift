//
//  RecipeModel.swift
//  Gos
//
//  Recipe Portion Converter - Data Models
//

import Foundation
import SwiftData

/// Модель рецепта с ингредиентами
@Model
final class Recipe {
    var name: String
    var originalServings: Int
    var createdAt: Date
    @Relationship(deleteRule: .cascade) var ingredients: [Ingredient]
    
    init(name: String, originalServings: Int, ingredients: [Ingredient] = []) {
        self.name = name
        self.originalServings = originalServings
        self.createdAt = Date()
        self.ingredients = ingredients
    }
}

/// Модель ингредиента
@Model
final class Ingredient {
    var name: String
    var quantity: Double
    var unit: String
    var recipe: Recipe?
    
    init(name: String, quantity: Double, unit: String) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
    }
    
    /// Вычисляет новое количество на основе количества порций
    /// Формула: NewQuantity = (OriginalQuantity / OriginalServings) * CurrentServings
    func scaledQuantity(for servings: Int, originalServings: Int) -> Double {
        guard originalServings > 0 else { return quantity }
        return (quantity / Double(originalServings)) * Double(servings)
    }
    
    /// Форматирует количество с 2 знаками после запятой
    func formattedQuantity(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.2f", value)
    }
}

