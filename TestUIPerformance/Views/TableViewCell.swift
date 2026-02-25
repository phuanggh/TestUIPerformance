//
//  TableViewCell.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/22.
//

import UIKit

final class TableViewCell: UITableViewCell {
    @IBOutlet var view1: UIView!
    @IBOutlet var view2: UIView!
    @IBOutlet var view3: UIView!
    @IBOutlet var view4: UIView!
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var descriptionLabel: UILabel!

    static let identifier = "TableViewCell"
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
}

private extension TableViewCell {
    func setupUI() {
        setupView2()
        setupView3()
        setupView4()
        setupLabels()
        selectionStyle = .none
    }
    
    func setupView2() {
        view2.translatesAutoresizingMaskIntoConstraints = false
        view2.layer.cornerRadius = 10
        view2.layer.maskedCorners = [.layerMaxXMinYCorner]
        view2.layer.masksToBounds = false
        view2.layer.shadowOpacity = 0.5
        view2.layer.shadowOffset = CGSize(width: 3, height: 3)
        view2.layer.shadowPath = UIBezierPath(
            roundedRect: view2.bounds,
            cornerRadius: 10
        ).cgPath
        view2.layer.shouldRasterize = true
        view2.layer.rasterizationScale = UIScreen.main.scale
    }
    
    func setupView3() {
        view3.translatesAutoresizingMaskIntoConstraints = false
        view3.layer.cornerRadius = 10
        view3.layer.maskedCorners = [.layerMinXMaxYCorner]
        view3.layer.masksToBounds = false
        view3.layer.shadowOpacity = 0.5
        view3.layer.shadowOffset = CGSize(width: 3, height: 3)
        view3.layer.shadowPath = UIBezierPath(
            roundedRect: view3.bounds,
            cornerRadius: 10
        ).cgPath
    }

    func setupView4() {
        view4.translatesAutoresizingMaskIntoConstraints = false
        view4.layer.cornerRadius = 30
        view4.layer.maskedCorners = [.layerMaxXMaxYCorner]
        
        view4.layer.masksToBounds = false
        view4.layer.shadowOpacity = 0.5
        view4.layer.shadowOffset = CGSize(width: 3, height: 3)
        view4.layer.shadowPath = UIBezierPath(
            roundedRect: view4.bounds,
            cornerRadius: 30
        ).cgPath
    }
    
    func setupLabels() {
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 0
        
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.numberOfLines = 0
    }
}
