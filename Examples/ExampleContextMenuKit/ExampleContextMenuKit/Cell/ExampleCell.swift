//
//  ExampleCell.swift
//  ExampleContextMenuKit
//
//  Created by dicky suryo on 02/10/25.
//

import UIKit
import SwiftUI
import ContextMenuKit
class ExampleCell : UICollectionViewCell {
    @IBOutlet weak var lblText: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.backgroundColor  = .secondarySystemBackground
        
                 contentView.attachContextMenuKit(actions: { [
                     ContextMenuAction("Open", systemImage: "arrow.up.forward.app") { print("Open") },
                     ContextMenuAction("Rename", systemImage: "pencil") { print("Rename") },
                     ContextMenuAction("Remove", systemImage: "trash", role: .destructive) { print("Remove") }
                 ]}, previewProvider: {
                     CKKHostingPreview {
                         VStack(alignment: .leading) {
                             Text("Preview").font(.headline)
                             Text("From UIKit").foregroundStyle(.secondary)
                             Spacer()
                         }
                         .padding()
                     }
                 })
    }
    
    func setupCell() {
        
    }
    
}
