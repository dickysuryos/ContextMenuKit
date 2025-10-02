//
//  ContextMenuConfiguration.swift
//  ContextMenuKit
//
//  Created by dicky suryo on 02/10/25.
//

import SwiftUI

public struct ContextMenuPreview<Preview: View> {
    public let content: () -> Preview
    public init(@ViewBuilder content: @escaping () -> Preview) {
        self.content = content
    }
}

/// Configuration used by both SwiftUI and UIKit adapters.
public struct ContextMenuConfiguration<Preview: View> {
    public var actions: [ContextMenuAction]
    public var preview: ContextMenuPreview<Preview>?
    public var haptics: Bool

    public init(
        actions: [ContextMenuAction],
        preview: ContextMenuPreview<Preview>? = nil,
        haptics: Bool = true
    ) {
        self.actions = actions
        self.preview = preview
        self.haptics = haptics
    }
}
