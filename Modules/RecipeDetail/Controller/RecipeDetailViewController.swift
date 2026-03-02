//
//  RecipeDetailViewController.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/28/26.
//

import UIKit

final class RecipeDetailViewController: UIViewController {

    var recipe: Recipe?

    @IBOutlet private weak var recipeImageView: UIImageView!
    @IBOutlet private weak var recipeNameLabel: UILabel!
    @IBOutlet private weak var recipeMetaLabel: UILabel!
    @IBOutlet private weak var instructionsTextView: UITextView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }

    private func configure() {
        guard let recipe else { return }

        title = "Details"

        // Basic UI
        recipeNameLabel.text = recipe.name
        recipeMetaLabel.text = "\(recipe.cuisine) • ⭐️ \(recipe.rating) • \(recipe.difficulty)"

        // Ingredients + Instructions
        let ingredientsText = recipe.ingredients.map { "• \($0)" }.joined(separator: "\n")
        let instructionsText = recipe.instructions.enumerated()
            .map { "\($0.offset + 1). \($0.element)" }
            .joined(separator: "\n\n")

        instructionsTextView.text =
        """
        Ingredients:
        \(ingredientsText)

        Instructions:
        \(instructionsText)
        """

        // Optional: nicer text view behavior
        instructionsTextView.isEditable = false
        instructionsTextView.isSelectable = true

        setImage(from: recipe.image)
    }

    private func setImage(from imageString: String) {
        // Try as an Asset name first
        if let img = UIImage(named: imageString) {
            recipeImageView.image = img
            return
        }

        // Try as a URL next
        guard let url = URL(string: imageString) else {
            recipeImageView.image = nil
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, let data, let img = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self.recipeImageView.image = img
            }
        }.resume()
    }
}
