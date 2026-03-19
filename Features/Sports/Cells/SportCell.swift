//
//  SportCell.swift
//
//  Created by Monika Stoyanova on 17.03.26.
//

import UIKit

struct SportCellViewModel {
    let title: String
    var isExpanded: Bool
    var events: [EventCellViewModel]
}

final class SportCell: UITableViewCell {
    static let reuseIdentifier = "SportCell"

    private enum Layout {
        static let headerTopPadding: CGFloat = 12
        static let headerHorizontalPadding: CGFloat = 16
        static let chevronSize: CGFloat = 20
        static let collectionTopPadding: CGFloat = 12
        static let collectionBottomPadding: CGFloat = 12
        static let collectionHeight: CGFloat = 120
        static let headerFontSize: CGFloat = 18
        static let expandAnimationDuration: CGFloat = 0.25
        static let collectionItemWidth: CGFloat = 160
        static let collectionItemHeight: CGFloat = 100
        static let collectionItemSpacing: CGFloat = 12
        static let collectionSectionInset: CGFloat = 16
    }

    private enum Colors {
        static let headerBackground = UIColor(hexString: "#1e2435")
        static let background = UIColor(hexString: "#1e2435")
        static let collectionBackground = UIColor(hexString: "#151929")
        static let headerText = UIColor.white
        static let chevron = UIColor.white
    }

    private let headerButton: UIButton = {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .left
        button.titleLabel?.font = .systemFont(ofSize: Layout.headerFontSize, weight: .bold)
        button.setTitleColor(Colors.headerText, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let chevronImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "chevron.up"))
        imageView.tintColor = Colors.chevron
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = Colors.headerBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = Layout.collectionItemSpacing
        layout.minimumLineSpacing = Layout.collectionItemSpacing
        layout.sectionInset = UIEdgeInsets(top: 0, left: Layout.collectionSectionInset,
                                           bottom: 0, right: Layout.collectionSectionInset)
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.allowsSelection = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()

    private var events: [EventCellViewModel] = []
    private var onToggleExpand: (() -> Void)?
    private var onFavoriteTapped: ((String) -> Void)?
    private var onScroll: ((CGFloat) -> Void)?
    private var collectionViewHeightConstraint: NSLayoutConstraint?

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        events = []
        onToggleExpand = nil
        onFavoriteTapped = nil
        onScroll = nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }

    // MARK: - Public

    func configure(with model: SportCellViewModel,
                   onToggleExpand: @escaping () -> Void,
                   onFavoriteTapped: @escaping (String) -> Void) {
        headerButton.setTitle(model.title, for: .normal)
        self.onToggleExpand = onToggleExpand
        self.onFavoriteTapped = onFavoriteTapped

        let eventsChanged = model.events != self.events
        self.events = model.events

        UIView.animate(withDuration: Layout.expandAnimationDuration) {
            self.chevronImageView.transform = model.isExpanded
                ? .identity
                : CGAffineTransform(rotationAngle: .pi / 2)
        }

        collectionViewHeightConstraint?.constant = model.isExpanded ? Layout.collectionHeight : 0
        collectionView.isHidden = !model.isExpanded

        if eventsChanged {
            collectionView.reloadData()
        }
    }

    func performBatchUpdate(with newEvents: [EventCellViewModel]) {
        guard newEvents != self.events else { return }
        let oldEvents = self.events
        self.events = newEvents

        collectionView.performBatchUpdates {
            for (newIndex, event) in newEvents.enumerated() {
                if let oldIndex = oldEvents.firstIndex(where: { $0.id == event.id }),
                   oldIndex != newIndex {
                    collectionView.moveItem(
                        at: IndexPath(item: oldIndex, section: 0),
                        to: IndexPath(item: newIndex, section: 0)
                    )
                }
            }
        }
    }

    func refreshCountdowns() {
        for case let cell as EventCell in collectionView.visibleCells {
            guard let indexPath = collectionView.indexPath(for: cell),
                  indexPath.item < events.count else { continue }
            cell.updateCountdown(events[indexPath.item].countdown)
        }
    }

    // MARK: - Private

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = Colors.background
        contentView.backgroundColor = Colors.collectionBackground

        contentView.addSubview(headerView)
        headerView.addSubview(headerButton)
        headerView.addSubview(chevronImageView)
        contentView.addSubview(collectionView)

        headerButton.addTarget(self, action: #selector(headerTapped), for: .touchUpInside)

        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(EventCell.self, forCellWithReuseIdentifier: EventCell.reuseIdentifier)

        let heightConstraint = collectionView.heightAnchor.constraint(equalToConstant: Layout.collectionHeight)
        collectionViewHeightConstraint = heightConstraint

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            headerButton.topAnchor.constraint(equalTo: headerView.topAnchor, constant: Layout.headerTopPadding),
            headerButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: Layout.headerHorizontalPadding),
            headerButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -Layout.headerHorizontalPadding),
            headerButton.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -Layout.headerTopPadding),

            chevronImageView.centerYAnchor.constraint(equalTo: headerButton.centerYAnchor),
            chevronImageView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -Layout.headerHorizontalPadding),
            chevronImageView.widthAnchor.constraint(equalToConstant: Layout.chevronSize),
            chevronImageView.heightAnchor.constraint(equalToConstant: Layout.chevronSize),

            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: Layout.collectionTopPadding),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Layout.collectionBottomPadding),
            heightConstraint
        ])
    }

    @objc private func headerTapped() {
        onToggleExpand?()
    }
}

// MARK: - UICollectionView

extension SportCell: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        events.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: EventCell.reuseIdentifier,
                                                            for: indexPath) as? EventCell else {
            return UICollectionViewCell()
        }
        let event = events[indexPath.item]
        cell.configure(
            title: event.subtitle,
            countdown: event.countdown,
            isFavorite: event.isFavorite,
            onFavoriteTapped: { [weak self] in
                self?.onFavoriteTapped?(event.id)
            }
        )
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: Layout.collectionItemWidth, height: Layout.collectionItemHeight)
    }
    
}
