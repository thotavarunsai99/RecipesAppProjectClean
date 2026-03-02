//
//  RecipeStore.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/27/26.
//
import Foundation

enum RecipeStore {
    static func loadRecipes() -> [Recipe] {
        guard let url = Bundle.main.url(forResource: "recipes", withExtension: "json") else {
            print(" recipes.json not found in bundle")
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(RecipesResponse.self, from: data)
            return decoded.recipes
        } catch {
            print(" Decode error:", error)
            return []
        }
    }
}
