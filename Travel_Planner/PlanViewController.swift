//
//  PlanViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 09/03/2025.
//

import UIKit

class PlanViewController: UIViewController {
    
    var noteId: String?
    var noteData: [String: Any]?
    
    
    @IBOutlet weak var noteTextView: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        displayNote()
    }
    
    func displayNote() {
        guard let data = noteData else {
            print("No note data")
            return
        }
        
        noteTextView.text = data["content"] as? String ?? ""
    }
    
    
}
