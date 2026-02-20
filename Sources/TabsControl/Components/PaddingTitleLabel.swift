//
//  PaddingTitleLabel.swift
//  TabsControl
//
//  Created by Alexander Rubtsov on 20.02.2026.
//

import UIKit

final class PaddingTitleLabel: UILabel {
    
    // MARK: - Properties
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + insets.left + insets.right,
            height: size.height + insets.top + insets.bottom
        )
    }
    
    // MARK: - Private properties
    
    private let insets: UIEdgeInsets

    // MARK: - Construction
    
    init(insets: UIEdgeInsets) {
        self.insets = insets
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Functions
    
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }
}
