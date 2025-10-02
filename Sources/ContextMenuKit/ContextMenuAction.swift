//
//  ContextMenuAction.swift
//  ContextMenuKit
//
//  Created by dicky suryo on 02/10/25.
//

import Foundation

public enum ContextMenuRole: Equatable {
    case normal
    case destructive
}

public struct ContextMenuAction: Identifiable {
    public let id: UUID
    public var title: String
    public var systemImage: String?
    public var role: ContextMenuRole
    public var isEnabled: Bool
    public var handler: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        role: ContextMenuRole = .normal,
        isEnabled: Bool = true,
        id: UUID = UUID(),
        handler: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.isEnabled = isEnabled
        self.handler = handler
    }
}

// Manual conformance: compare everything EXCEPT the closure.
extension ContextMenuAction: Equatable {
    public static func == (lhs: ContextMenuAction, rhs: ContextMenuAction) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.systemImage == rhs.systemImage &&
        lhs.role == rhs.role &&
        lhs.isEnabled == rhs.isEnabled
    }
}
