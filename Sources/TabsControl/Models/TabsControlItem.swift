//
//  TabsItem.swift
//  GEEX
//
//  Created by Alexander Rubtsov on 19.02.2026.
//

import UIKit

public struct TabsControlItem {
    
    // MARK: - Types
    
    public enum Content {
        case icon(UIImage)
        case stateIcon(normal: UIImage, selected: UIImage)
    }

    public enum Badge {
        case none
        case dot
        case text(String)
    }

    // MARK: - Properties
    
    public let id: AnyHashable
    public var content: Content
    public var badge: Badge
    public var isEnabled: Bool
    public var menu: UIMenu?

    // MARK: - Construction
    
    public init(
        id: AnyHashable,
        content: Content,
        badge: Badge = .none,
        isEnabled: Bool = true,
        menu: UIMenu? = nil
    ) {
        self.id = id
        self.content = content
        self.badge = badge
        self.isEnabled = isEnabled
        self.menu = menu
    }
}
