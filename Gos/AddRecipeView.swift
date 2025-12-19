//
//  AddRecipeView.swift
//  Gos
//
//  Recipe Portion Converter - Add Recipe Form
//

import SwiftUI
import SwiftData

struct AddRecipeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var recipeName = ""
    @State private var baseServings = 4
    @State private var ingredients: [IngredientInput] = []
    @State private var showingUnitPicker = false
    @State private var selectedIngredientIndex: Int?
    
    // Доступные единицы измерения
    private let units = ["шт", "г", "кг", "мл", "л", "ст.л.", "ч.л.", "стакан", "щепотка", "по вкусу"]
    
    var body: some View {
        NavigationStack {
            Form {
                // Основная информация о рецепте
                Section {
                    TextField("Название рецепта", text: $recipeName)
                        .textInputAutocapitalization(.words)
                    
                    Stepper(value: $baseServings, in: 1...20) {
                        HStack {
                            Text("Порций")
                            Spacer()
                            Text("\(baseServings)")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Основная информация")
                }
                
                // Список ингредиентов
                Section {
                    if ingredients.isEmpty {
                        Text("Нажмите + чтобы добавить ингредиент")
                            .foregroundStyle(.secondary)
                            .italic()
                    } else {
                        ForEach(ingredients.indices, id: \.self) { index in
                            IngredientInputRow(
                                ingredient: $ingredients[index],
                                units: units,
                                onDelete: {
                                    ingredients.remove(at: index)
                                }
                            )
                        }
                    }
                } header: {
                    HStack {
                        Text("Ингредиенты")
                        Spacer()
                        Button {
                            addIngredient()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Новый рецепт")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        saveRecipe()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
    
    // MARK: - Methods
    
    private func addIngredient() {
        ingredients.append(IngredientInput(name: "", quantity: 1.0, unit: "г"))
    }
    
    private func saveRecipe() {
        // Создаем рецепт
        let recipe = Recipe(name: recipeName, originalServings: baseServings)
        
        // Создаем ингредиенты
        for input in ingredients where !input.name.isEmpty {
            let ingredient = Ingredient(
                name: input.name,
                quantity: input.quantity,
                unit: input.unit
            )
            ingredient.recipe = recipe
            recipe.ingredients.append(ingredient)
        }
        
        // Сохраняем в базу данных
        modelContext.insert(recipe)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Ошибка сохранения рецепта: \(error)")
        }
    }
    
    // MARK: - Computed Properties
    
    private var isFormValid: Bool {
        !recipeName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !ingredients.isEmpty &&
        ingredients.allSatisfy { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
    }
}

// MARK: - Ingredient Input Model

struct IngredientInput: Identifiable {
    let id = UUID()
    var name: String
    var quantity: Double
    var unit: String
}

// MARK: - Ingredient Input Row Component

struct IngredientInputRow: View {
    @Binding var ingredient: IngredientInput
    let units: [String]
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Название ингредиента
            TextField("Название", text: $ingredient.name)
                .textInputAutocapitalization(.words)
            
            // Количество
            TextField("Кол-во", value: $ingredient.quantity, format: .number)
                .keyboardType(.decimalPad)
                .frame(width: 80)
            
            // Единица измерения
            Picker("Единица", selection: $ingredient.unit) {
                ForEach(units, id: \.self) { unit in
                    Text(unit).tag(unit)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 100)
            
            // Кнопка удаления
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
        }
    }
}

#Preview {
    AddRecipeView()
        .modelContainer(for: Recipe.self, inMemory: true)
}

