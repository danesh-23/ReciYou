//
//  FilterView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import SwiftUI

struct FilterView: View {
    @Bindable var viewModel: RecipeListViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var newIncludedIngredient = ""
    @State private var newExcludedIngredient = ""
    @State private var minServings: Double = 1
    @State private var maxServings: Double = 8
    @State private var useServingsFilter = false

    var body: some View {
        NavigationStack {
            Form {
                // Dietary Filters Section
                Section {
                    ForEach(DietaryAttribute.allCases, id: \.self) { attribute in
                        Toggle(isOn: Binding(
                            get: { viewModel.searchCriteria.dietaryFilters.contains(attribute) },
                            set: { _ in viewModel.toggleDietaryFilter(attribute) }
                        )) {
                            HStack {
                                Image(systemName: attribute.icon)
                                    .foregroundStyle(
                                        viewModel.searchCriteria.dietaryFilters.contains(attribute)
                                        ? .green
                                        : .secondary
                                    )
                                Text(attribute.displayName)
                            }
                        }
                    }
                } header: {
                    Text("Dietary Preferences")
                } footer: {
                    Text("Recipes must match ALL selected dietary attributes")
                }

                // Servings Filter Section
                Section {
                    Toggle("Filter by servings", isOn: $useServingsFilter)
                        .onChange(of: useServingsFilter) { _, newValue in
                            if newValue {
                                let range = Int(minServings)...Int(maxServings)
                                viewModel.updateServingsFilter(range)
                            } else {
                                viewModel.updateServingsFilter(nil)
                            }
                        }

                    if useServingsFilter {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Servings: \(Int(minServings)) - \(Int(maxServings))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            HStack {
                                Text("\(Int(minServings))")
                                    .frame(width: 30)

                                Slider(value: $minServings, in: 1...maxServings, step: 1)
                                    .onChange(of: minServings) { _, _ in
                                        updateServingsFilter()
                                    }

                                Text("\(Int(maxServings))")
                                    .frame(width: 30)
                            }

                            Slider(value: $maxServings, in: minServings...12, step: 1)
                                .onChange(of: maxServings) { _, _ in
                                    updateServingsFilter()
                                }
                        }
                    }
                } header: {
                    Text("Servings")
                } footer: {
                    Text("Filter recipes by number of servings")
                }

                // Included Ingredients Section
                Section {
                    ForEach(Array(viewModel.searchCriteria.includedIngredients), id: \.self) { ingredient in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text(ingredient)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Button(action: {
                                viewModel.removeIncludedIngredient(ingredient)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        TextField("Add ingredient to include", text: $newIncludedIngredient)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                        Button(action: addIncludedIngredient) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.green)
                        }
                        .disabled(newIncludedIngredient.isEmpty)
                    }
                } header: {
                    Text("Must Include Ingredients")
                } footer: {
                    Text("Recipes must contain ALL these ingredients")
                }

                // Excluded Ingredients Section
                Section {
                    ForEach(Array(viewModel.searchCriteria.excludedIngredients), id: \.self) { ingredient in
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.red)
                            Text(ingredient)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Button(action: {
                                viewModel.removeExcludedIngredient(ingredient)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        TextField("Add ingredient to exclude", text: $newExcludedIngredient)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                        Button(action: addExcludedIngredient) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.green)
                        }
                        .disabled(newExcludedIngredient.isEmpty)
                    }
                } header: {
                    Text("Must NOT Include Ingredients")
                } footer: {
                    Text("Recipes must NOT contain any of these ingredients")
                }

                // Clear Filters Section
                if viewModel.hasActiveFilters {
                    Section {
                        Button(role: .destructive, action: clearAllFilters) {
                            HStack {
                                Image(systemName: "xmark.circle.fill")
                                Text("Clear All Filters")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        viewModel.doneButtonTapped()
                        dismiss()
                    }
                }
            }
            .onAppear {
                setupServingsFilter()
            }
        }
    }

    // MARK: - Helper Methods

    private func addIncludedIngredient() {
        viewModel.addIncludedIngredient(newIncludedIngredient)
        newIncludedIngredient = ""
    }

    private func addExcludedIngredient() {
        viewModel.addExcludedIngredient(newExcludedIngredient)
        newExcludedIngredient = ""
    }

    private func updateServingsFilter() {
        if useServingsFilter {
            let range = Int(minServings)...Int(maxServings)
            viewModel.updateServingsFilter(range)
        }
    }

    private func setupServingsFilter() {
        if let range = viewModel.searchCriteria.servingsRange {
            useServingsFilter = true
            minServings = Double(range.lowerBound)
            maxServings = Double(range.upperBound)
        }
    }

    private func clearAllFilters() {
        viewModel.clearFilters()
        useServingsFilter = false
        minServings = 1
        maxServings = 8
        dismiss()
    }
}

// MARK: - Previews

//#Preview("Filter View") {
//    FilterView(
//        viewModel: RecipeListViewModel(
//            repository: MockRecipesListRepository()
//        )
//    )
//}
//
//#Preview("Filter View with Active Filters") {
//    FilterView(
//        viewModel: {
//            let vm = RecipeListViewModel(repository: MockRecipesListRepository())
//            vm.searchCriteria.dietaryFilters = [.vegetarian, .glutenFree]
//            vm.searchCriteria.includedIngredients = ["tomato", "basil"]
//            vm.searchCriteria.excludedIngredients = ["nuts"]
//            return vm
//        }()
//    )
//}
