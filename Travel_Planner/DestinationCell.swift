//
//  DestinationCell.swift
//  Travel_Planner
//
//  Created by Lomi on 23/02/2025.
//

import UIKit

class DestinationCell: UITableViewCell {
    @IBOutlet weak var destinationImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    func configure(with destination: Destination) {
        nameLabel.text = destination.name
        if let url = URL(string: destination.imageUrl) {
            DispatchQueue.global().async {
                if let data = try? Data(contentsOf: url) {
                    DispatchQueue.main.async {
                        self.destinationImageView.image = UIImage(data: data)
                    }
                }
            }
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

