//
//  TabsStyle.swift
//  GEEX
//
//  Created by Alexander Rubtsov on 19.02.2026.
//

import UIKit

public struct TabsControlStyle {
    
    // MARK: - Properties
    
    public let contentInsets: NSDirectionalEdgeInsets
    public let itemSpacing: CGFloat
    public let indicatorTopPadding: CGFloat
    public let indicatorHeight: CGFloat
    public let indicatorWidth: CGFloat

    public let selectedColor: UIColor
    public let normalColor: UIColor
    public let indicatorColor: UIColor
    
    public let badgeTextColor: UIColor
    public let badgeFont: UIFont
    public let chevronOpenImage: UIImage?
    public let chevronClosedImage: UIImage?
    public let tabIconSize: CGFloat

    // MARK: - Construction
    
    public init(
        contentInsets: NSDirectionalEdgeInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 0),
        itemSpacing: CGFloat = 0,
        indicatorTopPadding: CGFloat = 8,
        indicatorHeight: CGFloat = 2,
        indicatorWidth: CGFloat = 52,
        selectedColor: UIColor = .label,
        normalColor: UIColor = .secondaryLabel,
        indicatorColor: UIColor = .systemBlue,
        badgeTextColor: UIColor = .label,
        badgeFont: UIFont = .systemFont(ofSize: 12, weight: .bold),
        chevronOpenImage: UIImage? = nil,
        chevronClosedImage: UIImage? = nil,
        tabIconSize: CGFloat = 24
    ) {
        self.contentInsets = contentInsets
        self.itemSpacing = itemSpacing
        self.indicatorTopPadding = indicatorTopPadding
        self.indicatorHeight = indicatorHeight
        self.indicatorWidth = indicatorWidth
        self.selectedColor = selectedColor
        self.normalColor = normalColor
        self.indicatorColor = indicatorColor
        self.badgeTextColor = badgeTextColor
        self.badgeFont = badgeFont
        self.chevronOpenImage = chevronOpenImage
        self.chevronClosedImage = chevronClosedImage
        self.tabIconSize = tabIconSize
    }
}
