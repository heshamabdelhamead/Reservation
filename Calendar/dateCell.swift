//
//  dateCell.swift
//  Calendar
//
//  Created by hesham abd elhamead on 14/11/2023.
//

import UIKit

class dateCell: UICollectionViewCell {

    @IBOutlet weak var price: UILabel!
    @IBOutlet weak var day: UILabel!
    
    @IBOutlet weak var actaulDate: UILabel!
    var isPriceLabelShown = false

    


    
    override init(frame: CGRect) {
        
           super.init(frame: frame)
       
            
            self.commonInit()

       
       }

       required init?(coder aDecoder: NSCoder) {
           super.init(coder: aDecoder)
           
               
               commonInit()
           
       }

      
    private func commonInit() {
           // Customize cell appearance here
        
            isUserInteractionEnabled = true
            
            layer.borderWidth = 1   // Set the border width
            layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor  // Set the border color with reduced opacity

        
       }
    override func layoutSubviews() {
        super.layoutSubviews()
        updateCornerRadius()
    }

    private func updateCornerRadius() {
        // Make the cell circular
        
            
            layer.cornerRadius = min(bounds.width, bounds.height) / 2.0
            clipsToBounds = true  // Ensure content within the cell doesn't exceed rounded corners
        
        
    }
}
