//
//  RecipeModels.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/27/26.
//

import Foundation

struct RecipesResponse: Codable {
    let recipes: [Recipe]
}

struct Recipe: Codable {
    let id: Int
    let name: String
    let ingredients: [String]
    let instructions: [String]
    let prepTimeMinutes: Int
    let cookTimeMinutes: Int
    let servings: Int
    let difficulty: String
    let cuisine: String
    let caloriesPerServing: Int
    let tags: [String]
    let image: String
    let rating: Double
    let reviewCount: Int
    let mealType: [String]
}
