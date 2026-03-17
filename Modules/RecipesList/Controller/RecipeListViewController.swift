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
    private let filteredTitles = ["ALL", "TRENDING", "NEW", "POPULAR"]

    override func viewDidLoad() {
        super.viewDidLoad()

        recipes = RecipeStore.loadRecipes()

        view.backgroundColor = UIColor(white: 0.92, alpha: 1)
        tableView.backgroundColor = UIColor(white: 0.92, alpha: 1)
        tableView.separatorStyle = .none
        tableView.rowHeight = 240
        tableView.estimatedRowHeight = 240
        tableView.dataSource = self
        tableView.delegate = self
        tableView.tableHeaderView = buildFeedHeader()
        tableView.reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        // Keep default selection highlight during push transition, then clear it
        // when returning from detail.
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: true)
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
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

        guard let detailViewController = detailVC, let recipe = selectedRecipe else { return }
        detailViewController.recipe = recipe
    }
}

private extension RecipeListViewController {
    func buildFeedHeader() -> UIView {
        let headerHeight: CGFloat = 132
        let header = UIView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: headerHeight))
        header.backgroundColor = UIColor(white: 0.92, alpha: 1)

        let topBar = UIView(frame: CGRect(x: 0, y: 0, width: header.bounds.width, height: 76))
        topBar.backgroundColor = UIColor(red: 1, green: 0.32, blue: 0.32, alpha: 1)

        let titleLabel = UILabel(frame: CGRect(x: 90, y: 24, width: header.bounds.width - 180, height: 40))
        titleLabel.text = "Delicious"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 44, weight: .regular)
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.5

        let menuButton = UIButton(type: .system)
        menuButton.frame = CGRect(x: 12, y: 22, width: 36, height: 36)
        menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        menuButton.tintColor = .white

        let searchButton = UIButton(type: .system)
        searchButton.frame = CGRect(x: header.bounds.width - 48, y: 22, width: 36, height: 36)
        searchButton.autoresizingMask = [.flexibleLeftMargin]
        searchButton.setImage(UIImage(systemName: "magnifyingglass"), for: .normal)
        searchButton.tintColor = .white

        topBar.addSubview(menuButton)
        topBar.addSubview(titleLabel)
        topBar.addSubview(searchButton)

        let chipScroll = UIScrollView(frame: CGRect(x: 0, y: 76, width: header.bounds.width, height: 56))
        chipScroll.showsHorizontalScrollIndicator = false
        chipScroll.backgroundColor = UIColor(red: 0.2, green: 0.16, blue: 0.18, alpha: 1)

        var chipXPosition: CGFloat = 12
        for (idx, title) in filteredTitles.enumerated() {
            let chip = makeChip(title: title, isSelected: idx == 0)
            chip.frame = CGRect(x: chipXPosition, y: 10, width: chip.frame.width, height: 36)
            chipScroll.addSubview(chip)
            chipXPosition += chip.frame.width + 10
        }
        chipScroll.contentSize = CGSize(width: chipXPosition + 12, height: 56)

        header.addSubview(topBar)
        header.addSubview(chipScroll)

        return header
    }

    func makeChip(title: String, isSelected: Bool) -> UIButton {
        let button = UIButton(type: .system)

        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.title = title
            config.baseForegroundColor = .white
            config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20)
            button.configuration = config
        } else {
            button.setTitle(title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 20, bottom: 8, right: 20)
        }

        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = isSelected
            ? UIColor(red: 1, green: 0.32, blue: 0.32, alpha: 1)
            : UIColor(red: 0.35, green: 0.31, blue: 0.33, alpha: 1)
        button.layer.cornerRadius = 18
        button.sizeToFit()
        return button
    }
}

// MARK: - UITableViewDataSource
extension RecipeListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        recipes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let recipe = recipes[indexPath.row]

        let cell = tableView.dequeueReusableCell(withIdentifier: "RecipeCell", for: indexPath)
        if let recipeCell = cell as? RecipeListTableViewCell {
            recipeCell.configure(with: recipe)
            recipeCell.setRecipeImage(nil)
            loadImage(for: recipe, into: recipeCell)
        } else {
            // Fallback for misconfigured storyboard cells.
            cell.textLabel?.text = recipe.name
            cell.detailTextLabel?.text = "\(recipe.cuisine) • ⭐️ \(recipe.rating)"
            cell.accessoryType = .disclosureIndicator
        }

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
    func loadImage(for recipe: Recipe, into cell: RecipeListTableViewCell) {
        let key = recipe.image as NSString

        if let cachedImage = imageCache.object(forKey: key) {
            cell.setRecipeImage(cachedImage)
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
                // Only apply if this cell is still representing the same recipe.
                if cell.representedRecipeID == recipe.id {
                    cell.setRecipeImage(image)
                }
            }
        }.resume()
    }
}
