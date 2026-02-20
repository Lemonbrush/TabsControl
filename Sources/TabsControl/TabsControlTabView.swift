//
//  TabItemView.swift
//  GEEX
//
//  Created by Alexander Rubtsov on 19.02.2026.
//

import UIKit

final class TabsControlTabView: UIControl {

    enum ChevronState { case hidden, down, up }

    private(set) var itemID: AnyHashable!

    override var isEnabled: Bool {
        didSet { button.isEnabled = isEnabled }
    }

    // MARK: - Interaction
    fileprivate let button = UIButton(type: .system)

    // MARK: - Layout (inner content)
    private let iconImageView = UIImageView()
    private let chevronImageView = UIImageView()

    private let badgeLabel = UILabel()
    private let badgeDot = UIView()

    // MARK: - State
    private var isCurrentlySelected: Bool = false
    private var currentContent: TabsControlItem.Content = .icon(UIImage())
    private var currentBadge: TabsControlItem.Badge = .none
    
    private var tabIconHeightConstraint: NSLayoutConstraint!
    private var tabIconWidthConstraint: NSLayoutConstraint!

    // MARK: - Construction
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Public API

    func configure(item: TabsControlItem, style: TabsControlStyle, target: Any?, action: Selector) {
        itemID = item.id
        isEnabled = item.isEnabled
        currentContent = item.content
        currentBadge = item.badge

        button.removeTarget(nil, action: nil, for: .allEvents)
        button.addTarget(target, action: action, for: .touchUpInside)

        setMenu(item.menu)
        applyStyle(style)
        applyContentForCurrentState(style: style)
        setBadge(item.badge, style: style)
        setChevronState(.hidden, style: style)
    }

    func applyStyle(_ style: TabsControlStyle) {
        iconImageView.tintColor = style.normalColor
        chevronImageView.tintColor = style.normalColor

        badgeLabel.font = style.badgeFont
        badgeLabel.textColor = style.badgeTextColor
        
        tabIconWidthConstraint.constant = style.tabIconSize
        tabIconHeightConstraint.constant = style.tabIconSize

        badgeDot.layer.cornerRadius = 4
    }

    func setSelected(_ selected: Bool, style: TabsControlStyle) {
        isCurrentlySelected = selected
        let color = selected ? style.selectedColor : style.normalColor
        iconImageView.tintColor = color
        chevronImageView.tintColor = color

        applyContentForCurrentState(style: style)
        applyLastBadgeVisibility(style: style)
    }

    func updateContent(_ content: TabsControlItem.Content, style: TabsControlStyle) {
        currentContent = content
        applyContentForCurrentState(style: style)
    }

    func setBadge(_ badge: TabsControlItem.Badge, style: TabsControlStyle) {
        currentBadge = badge
        applyLastBadgeVisibility(style: style)
    }

    func setChevronState(_ state: ChevronState, style: TabsControlStyle) {
        switch state {
        case .hidden:
            chevronImageView.isHidden = true
        case .down:
            chevronImageView.isHidden = false
            chevronImageView.image = UIImage(systemName: "chevron.down")
        case .up:
            chevronImageView.isHidden = false
            chevronImageView.image = UIImage(systemName: "chevron.up")
        }
        chevronImageView.tintColor = iconImageView.tintColor ?? style.normalColor
        chevronImageView.contentMode = .scaleAspectFit
        applyLastBadgeVisibility(style: style) // hide badge if chevron visible
    }

    /// Underline should match the *icon* width (not the full stretched tab)
    func underlineRect(in tabsView: UIView) -> CGRect {
        iconImageView.convert(iconImageView.bounds, to: tabsView)
    }

    func setMenu(_ menu: UIMenu?) {
        button.menu = menu
        button.showsMenuAsPrimaryAction = false
    }

    func presentNativeMenu(style: TabsControlStyle) {
        guard button.menu != nil else { return }

        setChevronState(.up, style: style)

        button.showsMenuAsPrimaryAction = true
        if #available(iOS 17.4, *) {
            button.performPrimaryAction()
        }
        DispatchQueue.main.async { [weak self] in
            self?.button.showsMenuAsPrimaryAction = false
        }

        // still no real dismiss callback for UIButton.menu -> keep your pragmatic reset
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.setChevronState(.down, style: style)
        }
    }

    // MARK: - Setup

    private func setupView() {
        addSubview(button)
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.topAnchor.constraint(equalTo: topAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        
        addSubview(iconImageView)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        tabIconHeightConstraint = iconImageView.heightAnchor.constraint(equalToConstant: 24)
        tabIconWidthConstraint = iconImageView.widthAnchor.constraint(equalToConstant: 24)
        NSLayoutConstraint.activate([
            iconImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            tabIconHeightConstraint,
            tabIconWidthConstraint
        ])

        addSubview(chevronImageView)
        chevronImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            chevronImageView.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 4),
            chevronImageView.topAnchor.constraint(equalTo: iconImageView.topAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 14),
            chevronImageView.heightAnchor.constraint(equalToConstant: 14)
        ])
        
        addSubview(badgeLabel)
        addSubview(badgeDot)
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeDot.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            badgeLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 4),
            badgeLabel.topAnchor.constraint(equalTo: iconImageView.topAnchor),
            
            badgeDot.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 4),
            badgeDot.topAnchor.constraint(equalTo: iconImageView.topAnchor),
            badgeDot.widthAnchor.constraint(equalToConstant: 8),
            badgeDot.heightAnchor.constraint(equalToConstant: 8)
        ])

        badgeLabel.isHidden = true
        badgeDot.isHidden = true
        chevronImageView.isHidden = true
        
        button.setTitle(nil, for: .normal)
        button.setImage(nil, for: .normal)
    }

    // MARK: - Content

    private func applyContentForCurrentState(style: TabsControlStyle) {
        switch currentContent {
        case .icon(let image):
            iconImageView.image = image.withRenderingMode(.alwaysTemplate)
        case .stateIcon(let normal, let selected):
            let img = isCurrentlySelected ? selected : normal
            iconImageView.image = img.withRenderingMode(.alwaysTemplate)
        }
    }

    // MARK: - Badge visibility

    private func applyLastBadgeVisibility(style: TabsControlStyle) {
        if !chevronImageView.isHidden {
            badgeLabel.isHidden = true
            badgeDot.isHidden = true
            return
        }

        badgeLabel.isHidden = true
        badgeDot.isHidden = true

        switch currentBadge {
        case .none:
            break
        case .dot:
            badgeDot.isHidden = false
        case .text(let text):
            badgeLabel.text = text
            badgeLabel.isHidden = false
        }

        badgeLabel.textColor = style.badgeTextColor
        // If you have badge bg color in style, set it here too
        // badgeLabel.backgroundColor = style.badgeBackgroundColor
        // badgeDot.backgroundColor = style.badgeBackgroundColor
    }
}
