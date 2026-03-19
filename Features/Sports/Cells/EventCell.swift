//
//  EventCell.swift
//
//  Created by Monika Stoyanova on 17.03.26.
//

import UIKit

struct EventCellViewModel: Equatable {
    let id: String
    let title: String
    let subtitle: String
    var isFavorite: Bool
    let eventDate: Date
    
    var countdown: String {
        eventDate.countdownString
    }
}

final class EventCell: UICollectionViewCell {
    static let reuseIdentifier = "EventCell"

    private enum Layout {
        static let cornerRadius: CGFloat = 12
        static let countdownCornerRadius: CGFloat = 6
        static let countdownBorderWidth: CGFloat = 1
        static let countdownHeight: CGFloat = 22
        static let countdownTopPadding: CGFloat = 10
        static let countdownHorizontalPadding: CGFloat = 8
        static let favoriteButtonSize: CGFloat = 28
        static let favoriteButtonTopPadding: CGFloat = 8
        static let titleTopPadding: CGFloat = 8
        static let titleHorizontalPadding: CGFloat = 8
        static let titleBottomPadding: CGFloat = 10
        static let countdownFontSize: CGFloat = 11
        static let titleFontSize: CGFloat = 12
    }

    private enum Colors {
        static let countdownText = UIColor.white
        static let countdownBorder = UIColor.white
        static let titleText = UIColor.white
        static let starUnfilled = UIColor(hexString: "#6b7280")
        static let starFilled = UIColor(hexString: "#FFD700")
    }

    private let countdownLabel: PaddedLabel = {
        let label = PaddedLabel()
        label.font = .systemFont(ofSize: Layout.countdownFontSize, weight: .semibold)
        label.textColor = Colors.countdownText
        label.textAlignment = .center
        label.layer.borderColor = Colors.countdownBorder.cgColor
        label.layer.borderWidth = Layout.countdownBorderWidth
        label.layer.cornerRadius = Layout.countdownCornerRadius
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let favoriteButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "star"), for: .normal)
        button.setImage(UIImage(systemName: "star.fill"), for: .selected)
        button.tintColor = Colors.starUnfilled
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Layout.titleFontSize, weight: .medium)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.textColor = Colors.titleText
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private var onFavoriteTapped: (() -> Void)?

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        countdownLabel.text = nil
        favoriteButton.isSelected = false
        favoriteButton.tintColor = Colors.starUnfilled
        onFavoriteTapped = nil
    }

    // MARK: - Configure

    func configure(title: String, countdown: String,
                   isFavorite: Bool,
                   onFavoriteTapped: @escaping () -> Void) {
        titleLabel.text = title
        countdownLabel.text = countdown.uppercased()
        favoriteButton.isSelected = isFavorite
        favoriteButton.tintColor = isFavorite ? Colors.starFilled : Colors.starUnfilled
        self.onFavoriteTapped = onFavoriteTapped
    }

    func updateCountdown(_ text: String) {
        countdownLabel.text = text.uppercased()
    }

    // MARK: - Private

    private func setupUI() {
        contentView.layer.cornerRadius = Layout.cornerRadius
        contentView.clipsToBounds = true

        contentView.addSubview(countdownLabel)
        contentView.addSubview(favoriteButton)
        contentView.addSubview(titleLabel)

        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            countdownLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Layout.countdownTopPadding),
            countdownLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            countdownLabel.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: Layout.countdownHorizontalPadding),
            countdownLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -Layout.countdownHorizontalPadding),
            countdownLabel.heightAnchor.constraint(equalToConstant: Layout.countdownHeight),

            favoriteButton.topAnchor.constraint(equalTo: countdownLabel.bottomAnchor, constant: Layout.favoriteButtonTopPadding),
            favoriteButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: Layout.favoriteButtonSize),
            favoriteButton.heightAnchor.constraint(equalToConstant: Layout.favoriteButtonSize),

            titleLabel.topAnchor.constraint(equalTo: favoriteButton.bottomAnchor, constant: Layout.titleTopPadding),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.titleHorizontalPadding),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.titleHorizontalPadding),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -Layout.titleBottomPadding)
        ])
    }

    @objc private func favoriteButtonTapped() {
        favoriteButton.isSelected.toggle()
        favoriteButton.tintColor = favoriteButton.isSelected ? Colors.starFilled : Colors.starUnfilled
        onFavoriteTapped?()
    }
}
