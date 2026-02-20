// The Swift Programming Language
// https://docs.swift.org/swift-book

import UIKit

@MainActor
public protocol TabsControlDelegate: AnyObject {
    func tabsView(_ tabsView: TabsControl, didSelect item: TabsControlItem)
    func tabsView(_ tabsView: TabsControl, didOpenMenuFor item: TabsControlItem)
}

public final class TabsControl: UIView {
    
    // MARK: - Properties
    
    public weak var delegate: TabsControlDelegate?
    
    public var style: TabsControlStyle = .init()
    
    public private(set) var items: [TabsControlItem] = []
    public private(set) var selectedID: AnyHashable?
    
    // MARK: - Private properties
    
    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    private let tabsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    private let indicatorZoneView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    private let indicatorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var indicatorLeading: NSLayoutConstraint!
    private var indicatorWidth: NSLayoutConstraint!
    
    private var containerCenterX: NSLayoutConstraint!
    private var containerMinWidth: NSLayoutConstraint!
    
    private var stackInsetLeading: NSLayoutConstraint!
    private var stackInsetTrailing: NSLayoutConstraint!
    private var stackInsetTop: NSLayoutConstraint!
    private var stackInsetBottom: NSLayoutConstraint!
    
    private var itemViews: [TabsControlTabView] {
        tabsStackView.arrangedSubviews.compactMap { $0 as? TabsControlTabView }
    }
    
    // MARK: - Construction
    
    public init() {
        super.init(frame: .zero)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Functions
    
    public func configure(items: [TabsControlItem], selectedID: AnyHashable?) {
        self.items = items
        rebuildTabsControl()
        
        setSelected(id: selectedID, animated: false)
    }
    
    public func setSelected(id: AnyHashable?, animated: Bool) {
        let resolvedID: AnyHashable? = {
            if let selectedID,
               items.contains(where: { $0.id == selectedID }) {
                return selectedID
            }
            return items.first?.id
        }()
        
        self.selectedID = resolvedID
        updateSelection(animated: false)
    }
    
    public func updateBadge(for id: AnyHashable, badge: TabsControlItem.Badge) {
        guard let idx = items.firstIndex(where: { $0.id == id }),
              idx < itemViews.count else {
            return
        }
        
        items[idx].badge = badge
        itemViews[idx].setBadge(badge, style: style)
    }
    
    public func updateMenu(for id: AnyHashable, menu: UIMenu?) {
        guard let idx = items.firstIndex(where: { $0.id == id }),
              idx < itemViews.count else {
            return
        }
        items[idx].menu = menu
        itemViews[idx].setMenu(menu)
        updateSelection(animated: false)
    }
    
    public func updateContent(for id: AnyHashable, content: TabsControlItem.Content) {
        guard let idx = items.firstIndex(where: { $0.id == id }),
              idx < itemViews.count else {
            return
        }
        items[idx].content = content
        itemViews[idx].updateContent(content, style: style)
        updateSelection(animated: false)
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        updateSelection(animated: false)
    }
    
    public func configureStyle(_ style: TabsControlStyle) {
        self.style = style
        
        tabsStackView.spacing = style.itemSpacing
        indicatorView.backgroundColor = style.indicatorColor
        
        stackInsetLeading.constant = style.contentInsets.leading
        stackInsetTrailing.constant = -style.contentInsets.trailing
        stackInsetTop.constant = style.contentInsets.top
        stackInsetBottom.constant = -style.contentInsets.bottom
        
        contentStackView.spacing = style.indicatorTopPadding
        
        indicatorView.constraints
            .first(where: { $0.firstAttribute == .height })?
            .constant = style.indicatorHeight
        indicatorView.layer.cornerRadius = style.indicatorHeight / 2
        
        for (idx, v) in itemViews.enumerated() {
            guard idx < items.count else { continue }
            v.applyStyle(style)
            v.updateContent(items[idx].content, style: style)
            v.setBadge(items[idx].badge, style: style)
            v.setMenu(items[idx].menu)
        }
        
        updateSelection(animated: false)
    }
}

private extension TabsControl {
    func setupView() {
        backgroundColor = .clear
        
        tabsStackView.spacing = style.itemSpacing
        contentStackView.addArrangedSubview(tabsStackView)
        contentStackView.addArrangedSubview(indicatorZoneView)
        contentStackView.spacing = style.indicatorTopPadding
        addSubview(contentStackView)
        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(equalTo: topAnchor),
            contentStackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        stackInsetLeading = contentStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: style.contentInsets.leading)
        stackInsetTrailing = contentStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -style.contentInsets.trailing)
        stackInsetTop = contentStackView.topAnchor.constraint(equalTo: topAnchor, constant: style.contentInsets.top)
        stackInsetBottom = contentStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -style.contentInsets.bottom)
        NSLayoutConstraint.activate([
            stackInsetLeading,
            stackInsetTrailing,
            stackInsetTop,
            stackInsetBottom
        ])
        
        indicatorZoneView.addSubview(indicatorView)
        indicatorView.backgroundColor = style.indicatorColor
        indicatorLeading = indicatorView.leadingAnchor.constraint(equalTo: indicatorZoneView.leadingAnchor)
        indicatorWidth = indicatorView.widthAnchor.constraint(equalToConstant: style.indicatorWidth)
        NSLayoutConstraint.activate([
            indicatorLeading,
            indicatorWidth,
            indicatorView.heightAnchor.constraint(equalToConstant: style.indicatorHeight),
            indicatorView.bottomAnchor.constraint(equalTo: indicatorZoneView.bottomAnchor),
            indicatorView.topAnchor.constraint(equalTo: indicatorZoneView.topAnchor),
        ])
    }
    
    func rebuildTabsControl() {
        tabsStackView.arrangedSubviews.forEach { v in
            tabsStackView.removeArrangedSubview(v)
            v.removeFromSuperview()
        }
        for item in items {
            let v = TabsControlTabView()
            v.configure(item: item, style: style, target: self, action: #selector(onTapTab(_:)))
            tabsStackView.addArrangedSubview(v)
        }
    }
}

extension TabsControl {
    func updateSelection(animated: Bool) {
        guard let selectedID,
              let idx = items.firstIndex(where: { $0.id == selectedID }),
              idx < itemViews.count else {
            return
        }
        
        for (i, v) in itemViews.enumerated() {
            let selected = (i == idx)
            v.setSelected(selected, style: style)
            
            let hasMenu = (items[i].menu != nil)
            if selected && hasMenu {
                v.setChevronState(.down, style: style)
            } else {
                v.setChevronState(.hidden, style: style)
            }
        }
        
        let selectedView = itemViews[idx]
        let underlineRect = selectedView.underlineRect(in: self)
        
        let underlineWidth: CGFloat = style.indicatorWidth
        
        let centerX = underlineRect.midX
        let leading = (centerX - underlineWidth / 2) - style.contentInsets.leading
        
        let updates = {
            self.indicatorLeading.constant = leading
            self.indicatorWidth.constant = underlineWidth
            self.layoutIfNeeded()
        }
        
        if animated {
            UIView.animate(withDuration: 0.2, animations: updates)
        } else {
            updates()
        }
    }
    
    @objc func onTapTab(_ sender: UIButton) {
        guard let tabView = sender.superview as? TabsControlTabView,
              let idx = items.firstIndex(where: { $0.id == tabView.itemID }) else {
            return
        }
        let item = items[idx]
        let isAlreadySelected = (selectedID == item.id)
        let hasMenu = (item.menu != nil)
        
        if !isAlreadySelected {
            selectedID = item.id
            updateSelection(animated: true)
            delegate?.tabsView(self, didSelect: item)
            return
        }
        
        // 2nd tap opens native menu
        if hasMenu {
            tabView.presentNativeMenu(style: style)
            delegate?.tabsView(self, didOpenMenuFor: item)
        }
    }
}
