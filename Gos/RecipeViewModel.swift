//
//  RecipeViewModel.swift
//  Gos
//
//  Recipe Portion Converter - ViewModel (MVVM Architecture)
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel для управления рецептами
@Observable
final class RecipeViewModel {
    var searchText: String = ""
    var recipes: [Recipe] = []
    
    private var modelContext: ModelContext?
    
    init(modelContext: ModelContext? = nil) {
        self.modelContext = modelContext
    }
    
    /// Загружает все рецепты из базы данных
    func loadRecipes(from context: ModelContext) {
        self.modelContext = context
        let descriptor = FetchDescriptor<Recipe>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            recipes = try context.fetch(descriptor)
        } catch {
            print("Ошибка загрузки рецептов: \(error)")
            recipes = []
        }
    }
    
    /// Фильтрует рецепты по поисковому запросу
    var filteredRecipes: [Recipe] {
        if searchText.isEmpty {
            return recipes
        }
        return recipes.filter { recipe in
            recipe.name.localizedCaseInsensitiveContains(searchText) ||
            recipe.ingredients.contains { ingredient in
                ingredient.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    /// Удаляет рецепт
    func deleteRecipe(_ recipe: Recipe, from context: ModelContext) {
        context.delete(recipe)
        loadRecipes(from: context)
    }
    
    /// Обновляет список рецептов после изменений
    func refreshRecipes(from context: ModelContext) {
        loadRecipes(from: context)
    }
}

