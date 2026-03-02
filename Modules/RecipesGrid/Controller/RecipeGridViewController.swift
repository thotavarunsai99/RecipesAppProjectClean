//
//  RecipeGridViewController.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/27/26.
//

import UIKit

final class RecipeGridViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!

    private var recipes: [Recipe] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Recipes (Grid)"
        recipes = RecipeStore.loadRecipes()

        collectionView.dataSource = self
        collectionView.delegate = self
    }

    // MARK: - Navigation (THIS PASSES THE RECIPE TO DETAIL)

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        guard segue.identifier == "ShowDetailFromGrid" else { return }

        guard let detailVC = segue.destination as? RecipeDetailViewController,
              let selectedRecipe = sender as? Recipe else { return }

        detailVC.recipe = selectedRecipe
    }
}

// MARK: - Collection View DataSource & Delegate

extension RecipeGridViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return recipes.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "RecipeGridCell",
            for: indexPath
        )

        cell.contentView.backgroundColor = .systemGray5
        cell.layer.cornerRadius = 12

        return cell
    }

    //  THIS IS THE IMPORTANT PART
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {

        let selectedRecipe = recipes[indexPath.item]

        performSegue(
            withIdentifier: "ShowDetailFromGrid",
            sender: selectedRecipe
        )
    }
}
