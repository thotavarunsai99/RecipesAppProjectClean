//
//  RecipeListTableViewCell.swift
//  RecipesAppProjectClean
//
//  Created by Jack Wulanbatu on 3/2/26.
//

import UIKit

final class RecipeListTableViewCell: UITableViewCell {
    private let cardView = UIView()
    private let recipeImageView = UIImageView()
    private let bottomOverlayView = UIView()
    private let recipeNameLabel = UILabel()
    private let badgeLabel = UILabel()
    private var didSetupUI = false
    private(set) var representedRecipeID: Int?

    override func awakeFromNib() {
        super.awakeFromNib()
        if didSetupUI { return }
        didSetupUI = true
        setupUI()
    }

    func configure(with recipe: Recipe) {
        representedRecipeID = recipe.id
        recipeNameLabel.text = recipe.name

        let hasNewTag = recipe.tags.contains { $0.lowercased() == "new" }
        badgeLabel.isHidden = !hasNewTag
    }

    func setRecipeImage(_ image: UIImage?) {
        recipeImageView.image = image
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        representedRecipeID = nil
        recipeImageView.image = nil
        recipeNameLabel.text = nil
        badgeLabel.isHidden = true
    }
}

private extension RecipeListTableViewCell {
    func setupUI() {
        setupCellBase()
        setupViewProperties()
        buildHierarchy()
        activateConstraints()
    }

    func setupCellBase() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        accessoryType = .none

        textLabel?.isHidden = true
        detailTextLabel?.isHidden = true
        imageView?.isHidden = true
    }

    func setupViewProperties() {
        cardView.translatesAutoresizingMaskIntoConstraints = false
        recipeImageView.translatesAutoresizingMaskIntoConstraints = false
        bottomOverlayView.translatesAutoresizingMaskIntoConstraints = false
        recipeNameLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false

        cardView.layer.cornerRadius = 12
        cardView.clipsToBounds = true
        cardView.backgroundColor = .secondarySystemBackground

        recipeImageView.contentMode = .scaleAspectFill
        recipeImageView.clipsToBounds = true
        recipeImageView.backgroundColor = .systemGray5

        bottomOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.35)

        recipeNameLabel.textColor = .white
        recipeNameLabel.font = .systemFont(ofSize: 34, weight: .regular)
        recipeNameLabel.adjustsFontSizeToFitWidth = true
        recipeNameLabel.minimumScaleFactor = 0.6
        recipeNameLabel.numberOfLines = 1

        badgeLabel.text = "NEW"
        badgeLabel.textColor = UIColor(red: 1, green: 0.32, blue: 0.32, alpha: 1)
        badgeLabel.backgroundColor = .white
        badgeLabel.font = .systemFont(ofSize: 14, weight: .medium)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 4
        badgeLabel.clipsToBounds = true
    }

    func buildHierarchy() {
        contentView.addSubview(cardView)
        cardView.addSubview(recipeImageView)
        cardView.addSubview(bottomOverlayView)
        cardView.addSubview(recipeNameLabel)
        cardView.addSubview(badgeLabel)
    }

    func activateConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            recipeImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
            recipeImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            recipeImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            recipeImageView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),

            bottomOverlayView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            bottomOverlayView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            bottomOverlayView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),
            bottomOverlayView.heightAnchor.constraint(equalToConstant: 72),

            recipeNameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            recipeNameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -14),
            recipeNameLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),

            badgeLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            badgeLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            badgeLabel.widthAnchor.constraint(equalToConstant: 44),
            badgeLabel.heightAnchor.constraint(equalToConstant: 26)
        ])
    }
}
