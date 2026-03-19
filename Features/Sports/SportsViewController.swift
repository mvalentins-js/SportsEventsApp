//
//  SportsViewController.swift
//
//  Created by Monika Stoyanova on 17.03.26.
//

import UIKit

final class SportsViewController: UIViewController {
    
    private enum Colors {
        static let background = UIColor(hexString: "#151929")
        static let tableBackground = UIColor(hexString: "#151929")
        static let navigationBar = UIColor(hexString: "#00a99d")
    }
    
    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .grouped)
        table.backgroundColor = UIColor(hexString: "#151929")
        table.separatorStyle = .none
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No events available"
        label.textColor = .white
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let viewModel: SportsViewModelProtocol
    private var favouriteTasks: [String: Task<Void, Never>] = [:]
    
    // MARK: - Init
    
    init(viewModel: SportsViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        favouriteTasks.values.forEach { $0.cancel() }
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Colors.background
        navigationItem.title = "Sports"
        setupNavigationBar()
        setupActivityIndicator()
        setupTableView()
        bindViewModel()
    }
    
    // MARK: - Private
    
    private func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Colors.navigationBar
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
    }
    
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(SportCell.self, forCellReuseIdentifier: SportCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        
        view.addSubview(emptyStateLabel)
        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupActivityIndicator() {
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] state in
            guard let self else { return }
            switch state {
            case .loading:
                activityIndicator.startAnimating()
                tableView.isHidden = true
            case .loaded:
                activityIndicator.stopAnimating()
                if viewModel.sections.isEmpty {
                    emptyStateLabel.isHidden = false
                    tableView.isHidden = true
                } else {
                    emptyStateLabel.isHidden = true
                    tableView.isHidden = false
                    tableView.reloadData()
                }
            case .error:
                activityIndicator.stopAnimating()
            }
        }
        viewModel.onSectionUpdated = { [weak self] index in
            guard let self else { return }
            let indexPath = IndexPath(row: index, section: 0)
            tableView.reloadRows(at: [indexPath], with: .none)
        }
        
        viewModel.onFavouritesUpdated = { [weak self] row in
            guard let self else { return }
            let indexPath = IndexPath(row: row, section: 0)
            guard let cell = tableView.cellForRow(at: indexPath) as? SportCell else { return }
            cell.performBatchUpdate(with: viewModel.sections[row].events)
        }
        
        viewModel.onCountdownTick = { [weak self] in
            guard let self else { return }
            for indexPath in tableView.indexPathsForVisibleRows ?? [] {
                guard let cell = tableView.cellForRow(at: indexPath) as? SportCell else { continue }
                cell.refreshCountdowns()
            }
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension SportsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.sections.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: SportCell.reuseIdentifier,
                                                       for: indexPath) as? SportCell else {
            return UITableViewCell()
        }
        let section = viewModel.sections[indexPath.row]
        cell.configure(
            with: section,
            onToggleExpand: { [weak self] in
                self?.viewModel.toggleExpand(index: indexPath.row)
            },
            onFavoriteTapped: { [weak self] eventId in
                self?.favouriteTasks[eventId]?.cancel()
                self?.favouriteTasks[eventId] = Task {
                    await self?.viewModel.toggleFavorite(eventId: eventId, at: indexPath.row)
                }
            }
        )
        return cell
    }
}
