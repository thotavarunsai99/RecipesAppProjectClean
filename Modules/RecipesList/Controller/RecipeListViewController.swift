//
//  RecipeListViewController.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/27/26.
//

import UIKit

final class RecipeListViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!

    private var recipes: [Recipe] = []
    private let imageCache = NSCache<NSString, UIImage>()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Recipes"
        recipes = RecipeStore.loadRecipes()

        tableView.dataSource = self
        tableView.delegate = self
        tableView.reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Keep default selection highlight during push transition, then clear it
        // when returning from detail.
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: true)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Change record
        // Author: Jack Wulanbatu, Varun Thota
        // Date: 2026-03-02
        //
        // Bug cause:
        // Previously this check used "showList", which is the Home -> List segue ID,
        // not the List -> Detail segue ID. That made this block skip and the selected
        // recipe was never passed to RecipeDetailViewController.
        //
        // Fix:
        // Match the correct List -> Detail segue ID used in didSelectRowAt.
        guard segue.identifier == "showDetailFromList" else { return }

        // If your Detail VC is embedded in a Navigation Controller, handle that too:
        let destination = segue.destination
        let detailVC: RecipeDetailViewController?

        if let nav = destination as? UINavigationController {
            detailVC = nav.topViewController as? RecipeDetailViewController
        } else {
            detailVC = destination as? RecipeDetailViewController
        }

        // Change record
        // Author: Jack Wulanbatu, Varun Thota
        // Date: 2026-03-02
        //
        // Bug cause:
        // List item tap triggered two navigations: one from storyboard cell segue
        // and one from manual performSegue in didSelectRowAt.
        //
        // Fix:
        // Keep storyboard segue path and resolve recipe from either sender (manual)
        // or selected row (storyboard-triggered), so detail receives correct data.
        let selectedRecipe: Recipe?
        if let recipeFromSender = sender as? Recipe {
            selectedRecipe = recipeFromSender
        } else if let indexPath = tableView.indexPathForSelectedRow {
            selectedRecipe = recipes[indexPath.row]
        } else {
            selectedRecipe = nil
        }

        guard let vc = detailVC, let recipe = selectedRecipe else { return }
        vc.recipe = recipe
    }
}

// MARK: - UITableViewDataSource
extension RecipeListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        recipes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "RecipeCell", for: indexPath)

        let recipe = recipes[indexPath.row]
        cell.textLabel?.text = recipe.name
        cell.detailTextLabel?.text = "\(recipe.cuisine) • ⭐️ \(recipe.rating)"
        cell.accessoryType = .disclosureIndicator
        cell.imageView?.image = nil

        // Change record
        // Author: Jack Wulanbatu, Varun Thota
        // Date: 2026-03-02
        //
        // Rendering issue:
        // The list only showed text and did not render recipe images.
        //
        // Fix:
        // Load each recipe image URL asynchronously, cache it in-memory, and then
        // apply it to the matching visible cell to avoid reuse-related wrong images.
        loadImage(for: recipe, at: indexPath)

        return cell
    }
}

// MARK: - UITableViewDelegate
extension RecipeListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Change record
        // Author: Jack Wulanbatu, Varun Thota
        // Date: 2026-03-03
        //
        // Keep this method for selection handling only.
        // We intentionally comment out manual navigation to avoid duplicate pushes,
        // because storyboard cell segue already navigates to detail.
        // let recipe = recipes[indexPath.row]
        // tableView.deselectRow(at: indexPath, animated: true)
        // performSegue(withIdentifier: "showDetailFromList", sender: recipe)
    }
}

// MARK: - Image Loading
private extension RecipeListViewController {
    func loadImage(for recipe: Recipe, at indexPath: IndexPath) {
        let key = recipe.image as NSString

        if let cachedImage = imageCache.object(forKey: key) {
            tableView.cellForRow(at: indexPath)?.imageView?.image = cachedImage
            tableView.cellForRow(at: indexPath)?.setNeedsLayout()
            return
        }

        guard let url = URL(string: recipe.image) else { return }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard
                let self,
                let data,
                let image = UIImage(data: data)
            else { return }

            self.imageCache.setObject(image, forKey: key)

            DispatchQueue.main.async {
                guard
                    indexPath.row < self.recipes.count,
                    self.recipes[indexPath.row].id == recipe.id,
                    let visibleCell = self.tableView.cellForRow(at: indexPath)
                else { return }

                visibleCell.imageView?.image = image
                visibleCell.setNeedsLayout()
            }
        }.resume()
    }
}
