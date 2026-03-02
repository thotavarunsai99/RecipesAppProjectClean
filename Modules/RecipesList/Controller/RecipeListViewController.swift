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

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Recipes"
        recipes = RecipeStore.loadRecipes()

        tableView.dataSource = self
        tableView.delegate = self
        tableView.reloadData()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showList" else { return }

        // If your Detail VC is embedded in a Navigation Controller, handle that too:
        let destination = segue.destination
        let detailVC: RecipeDetailViewController?

        if let nav = destination as? UINavigationController {
            detailVC = nav.topViewController as? RecipeDetailViewController
        } else {
            detailVC = destination as? RecipeDetailViewController
        }

        guard let vc = detailVC, let recipe = sender as? Recipe else { return }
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

        return cell
    }
}

// MARK: - UITableViewDelegate
extension RecipeListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let recipe = recipes[indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
        performSegue(withIdentifier: "showDetailFromList", sender: recipe)
    }
}
