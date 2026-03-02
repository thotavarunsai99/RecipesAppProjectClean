//
//  HomeViewController.swift
//  RecipesAppProject
//
//  Created by Varun Thota on 2/27/26.
//

import UIKit

final class HomeViewController: UIViewController {

    @IBAction func didTapList(_ sender: UIButton) {
        performSegue(withIdentifier: "showList", sender: nil)
    }

    @IBAction func didTapGrid(_ sender: UIButton) {
        performSegue(withIdentifier: "showGrid", sender: nil)
    }
}
