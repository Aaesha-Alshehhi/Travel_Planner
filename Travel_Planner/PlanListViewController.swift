//
//  PlanListViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 09/03/2025.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class PlanListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PlanCell", for: indexPath)
        
        let note = notes[indexPath.row]
        
        cell.textLabel?.text = note.id
        
        if let content = note.data["content"] as? String {
            let snippet = content.count > 50 ? String(content.prefix(50)) + "..." : content
            cell.detailTextLabel?.text = snippet
        } else {
            cell.detailTextLabel?.text = ""
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedPlan = notes[indexPath.row]
        performSegue(withIdentifier: "goToPlanView", sender: selectedPlan)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "goToPlanView",
           let planVC = segue.destination as? PlanViewController,
           let selectedPlan = sender as? (id: String, data: [String: Any]) {
            planVC.noteId = selectedPlan.id
            planVC.noteData = selectedPlan.data
        }
    }
    
    var notes: [(id: String, data: [String: Any])] = []

    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
        
        fetchNotes()
    }
    
    func fetchNotes() {
        guard let user = Auth.auth().currentUser else {
            print("No user logged in")
            return
        }

        let db = Firestore.firestore()
        let userId = user.uid
        let userNotesRef = db.collection("users").document(userId).collection("notes")

        userNotesRef.getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching notes: \(error.localizedDescription)")
                return
            }

            self.notes = snapshot?.documents.map { doc in
                return (id: doc.documentID, data: doc.data())
            } ?? []
            
            self.notes.sort { first, second in
                let firstTimestamp = Int(first.id.replacingOccurrences(of: "Note_", with: "")) ?? 0
                let secondTimestamp = Int(second.id.replacingOccurrences(of: "Note_", with: "")) ?? 0
                return firstTimestamp > secondTimestamp // newest first
            }

            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "goToPlanView" {
            // Logic to prevent navigation
            print("Navigation prevented.")
            return false
        }
        return true // Allow other segues to proceed
    }
}
