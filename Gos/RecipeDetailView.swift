//
//  RecipeDetailView.swift
//  Gos
//
//  Recipe Portion Converter - Detail View with Slider and Scaling Logic
//

import SwiftUI
import SwiftData

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var currentServings: Int
    @State private var showingEdit = false
    
    init(recipe: Recipe) {
        self.recipe = recipe
        _currentServings = State(initialValue: recipe.originalServings)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Заголовок рецепта
                recipeHeader
                
                // Слайдер порций
                servingsSliderSection
                
                // Список ингредиентов
                ingredientsSection
            }
            .padding()
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingEdit = true
                } label: {
                    Image(systemName: "pencil")
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditRecipeView(recipe: recipe)
        }
    }
    
    // MARK: - Views
    
    private var recipeHeader: some View {
        VStack(spacing: 8) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            
            Text(recipe.name)
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 16) {
                Label("\(recipe.originalServings) порций", systemImage: "person.2.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Label("\(recipe.ingredients.count) ингредиентов", systemImage: "list.bullet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    private var servingsSliderSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Количество порций")
                    .font(.headline)
                
                Spacer()
                
                Text("\(currentServings)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.orange)
                    .frame(minWidth: 50)
            }
            
            // Слайдер
            Slider(
                value: Binding(
                    get: { Double(currentServings) },
                    set: { currentServings = Int($0) }
                ),
                in: 1...20,
                step: 1
            )
            .tint(.orange)
            
            // Быстрые кнопки
            HStack(spacing: 12) {
                quickServingsButton(value: 1)
                quickServingsButton(value: 2)
                quickServingsButton(value: 4)
                quickServingsButton(value: 6)
                quickServingsButton(value: 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func quickServingsButton(value: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                currentServings = value
            }
        } label: {
            Text("\(value)")
                .font(.subheadline)
                .fontWeight(currentServings == value ? .bold : .regular)
                .foregroundStyle(currentServings == value ? .white : .primary)
                .frame(width: 44, height: 44)
                .background(currentServings == value ? Color.orange : Color(.systemGray5))
                .cornerRadius(10)
        }
    }
    
    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ингредиенты")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal, 4)
            
            if recipe.ingredients.isEmpty {
                Text("Нет ингредиентов")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(recipe.ingredients) { ingredient in
                    IngredientRow(
                        ingredient: ingredient,
                        currentServings: currentServings,
                        originalServings: recipe.originalServings
                    )
                }
            }
        }
    }
}

// MARK: - Ingredient Row Component

struct IngredientRow: View {
    let ingredient: Ingredient
    let currentServings: Int
    let originalServings: Int
    
    private var scaledQuantity: Double {
        ingredient.scaledQuantity(for: currentServings, originalServings: originalServings)
    }
    
    private var isQuantityChanged: Bool {
        currentServings != originalServings
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(.orange)
            }
            
            // Название ингредиента
            Text(ingredient.name)
                .font(.body)
                .foregroundStyle(.primary)
            
            Spacer()
            
            // Количество
            HStack(spacing: 4) {
                if isQuantityChanged {
                    // Показываем оригинальное количество зачеркнутым
                    Text(ingredient.formattedQuantity(ingredient.quantity))
                        .strikethrough()
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                
                Text(ingredient.formattedQuantity(scaledQuantity))
                    .font(.body)
                    .fontWeight(isQuantityChanged ? .semibold : .regular)
                    .foregroundStyle(isQuantityChanged ? .orange : .primary)
                
                Text(ingredient.unit)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Edit Recipe View

struct EditRecipeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let recipe: Recipe
    @State private var recipeName: String
    @State private var baseServings: Int
    @State private var ingredients: [IngredientInput]
    
    private let units = ["шт", "г", "кг", "мл", "л", "ст.л.", "ч.л.", "стакан", "щепотка", "по вкусу"]
    
    init(recipe: Recipe) {
        self.recipe = recipe
        _recipeName = State(initialValue: recipe.name)
        _baseServings = State(initialValue: recipe.originalServings)
        _ingredients = State(initialValue: recipe.ingredients.map {
            IngredientInput(name: $0.name, quantity: $0.quantity, unit: $0.unit)
        })
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Название рецепта", text: $recipeName)
                    Stepper(value: $baseServings, in: 1...20) {
                        HStack {
                            Text("Порций")
                            Spacer()
                            Text("\(baseServings)")
                        }
                    }
                } header: {
                    Text("Основная информация")
                }
                
                Section {
                    ForEach(ingredients.indices, id: \.self) { index in
                        IngredientInputRow(
                            ingredient: $ingredients[index],
                            units: units,
                            onDelete: {
                                ingredients.remove(at: index)
                            }
                        )
                    }
                    
                    Button {
                        ingredients.append(IngredientInput(name: "", quantity: 1.0, unit: "г"))
                    } label: {
                        Label("Добавить ингредиент", systemImage: "plus.circle")
                    }
                } header: {
                    Text("Ингредиенты")
                }
            }
            .navigationTitle("Редактировать")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        saveChanges()
                    }
                }
            }
        }
    }
    
    private func saveChanges() {
        recipe.name = recipeName
        recipe.originalServings = baseServings
        
        // Удаляем старые ингредиенты
        recipe.ingredients.removeAll()
        
        // Добавляем новые
        for input in ingredients where !input.name.isEmpty {
            let ingredient = Ingredient(
                name: input.name,
                quantity: input.quantity,
                unit: input.unit
            )
            ingredient.recipe = recipe
            recipe.ingredients.append(ingredient)
        }
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Ошибка сохранения: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: Recipe(
            name: "Борщ",
            originalServings: 4,
            ingredients: [
                Ingredient(name: "Свекла", quantity: 500, unit: "г"),
                Ingredient(name: "Капуста", quantity: 300, unit: "г"),
                Ingredient(name: "Морковь", quantity: 2, unit: "шт")
            ]
        ))
    }
    .modelContainer(for: Recipe.self, inMemory: true)
}

