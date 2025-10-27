//
//  CalendarCollectionViewCell.swift
//  Calendar
//
//  Created by hesham abd elhamead on 27/10/2025.
//

import UIKit

class CalendarCollectionViewCell: UICollectionViewCell {
    static let identifier: String = "CalendarCollectionViewCell"
    @IBOutlet weak var date: UILabel!
    
    @IBOutlet weak var price: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setupCell()
        
    }
    
    private func setupCell() {
        layer.borderWidth = 1   // Set the border width
        layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor  // Set the border color with reduced opacity
        clipsToBounds = true  // Ensure content within the cell doesn't exceed rounded corners
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        setupBorder()
    }
    private func setupBorder(){
        self.layer.cornerRadius = min(bounds.width, bounds.height) / 2.0
    }

}
