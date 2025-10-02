//
//  UIKitAdapter.swift
//  ContextMenuKit
//
//  Created by dicky suryo on 02/10/25.
//

import UIKit
import SwiftUI

@available(iOS 13.0, *)
public final class CKKContextInteraction: NSObject, UIContextMenuInteractionDelegate {
    private let actionsProvider: () -> [ContextMenuAction]
    private let previewProvider: (() -> UIViewController?)?

    public init(
        actions: @escaping () -> [ContextMenuAction],
        previewProvider: (() -> UIViewController?)? = nil
    ) {
        self.actionsProvider = actions
        self.previewProvider = previewProvider
    }

    public func contextMenuInteraction(_ interaction: UIContextMenuInteraction,
                                       configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: { [previewProvider] in previewProvider?() },
            actionProvider: { [actionsProvider] _ in
                let items = actionsProvider().map { act -> UIAction in
                    let attributes: UIMenuElement.Attributes = (act.role == .destructive) ? [.destructive] : []
                    let state: UIMenuElement.State = act.isEnabled ? .off : .mixed
                    return UIAction(
                        title: act.title,
                        image: act.systemImage.flatMap { UIImage(systemName: $0) },
                        identifier: nil,
                        attributes: attributes,
                        state: state
                    ) { _ in act.handler() }
                }
                return UIMenu(title: "", children: items)
            }
        )
    }
}

@available(iOS 13.0, *)
public extension UIView {
    /// Attach a system context menu using ContextMenuKit actions.
    func attachContextMenuKit(
        actions: @escaping () -> [ContextMenuAction],
        previewProvider: (() -> UIViewController?)? = nil
    ) {
        let interaction = UIContextMenuInteraction(delegate: CKKContextInteraction(actions: actions, previewProvider: previewProvider))
        addInteraction(interaction)
        isUserInteractionEnabled = true
    }
}

/// Simple helper to wrap a SwiftUI view as a UIKit preview controller.
@available(iOS 13.0, *)
public final class CKKHostingPreview<Content: View>: UIHostingController<Content> {
    public init(@ViewBuilder _ builder: () -> Content) {
        super.init(rootView: builder())
        preferredContentSize = CGSize(width: 260, height: 180)
    }
    @MainActor @objc required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
