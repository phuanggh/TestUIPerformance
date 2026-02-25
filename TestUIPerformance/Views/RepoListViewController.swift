//
//  RepoViewController.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/15.
//

import UIKit
import Combine

class RepoListViewController: UIViewController {
    // MARK: UI Components
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.prefetchDataSource = self
        table.register(RepoTableViewCell.self, forCellReuseIdentifier: RepoTableViewCell.reuseIdentifier)
        table.register(UINib(nibName: TableViewCell.identifier, bundle: nil), forCellReuseIdentifier: TableViewCell.identifier)
                       
        table.estimatedRowHeight = 100
        table.separatorStyle = .none
        table.backgroundColor = .systemBackground
        return table
    }()
    
    private let loadingView: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16)
        label.isHidden = true
        return label
    }()
    
    // MARK: Properties
    private let viewModel = RepoListViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        subscribe()
        loadData()
    }
    
    override func viewWillTransition(
        to size: CGSize,
        with coordinator: UIViewControllerTransitionCoordinator
    ) {
        super.viewWillTransition(to: size, with: coordinator)

        coordinator.animate(alongsideTransition: { [weak self] _ in
            guard let self else { return }
            self.tableView.beginUpdates()
            self.tableView.endUpdates()
        })
    }
    
    // MARK: Data Loading
    private func loadData() {
        viewModel.loadItems()
    }
}

// MARK: - UI
private extension RepoListViewController {
    func setupUI() {
        title = "GitHub Repos"
        view.backgroundColor = .systemBackground
        
        view.addSubview(tableView)
        view.addSubview(loadingView)
        view.addSubview(errorLabel)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }
    
    func handleStateChange(_ state: ViewState) {
        switch state {
        case .idle:
            loadingView.stopAnimating()
            errorLabel.isHidden = true
            tableView.isHidden = false
        case .loading:
            loadingView.startAnimating()
            errorLabel.isHidden = true
            tableView.isHidden = viewModel.items.isEmpty
        case .loaded:
            loadingView.stopAnimating()
            errorLabel.isHidden = true
            tableView.isHidden = false
        case .error(let error):
            loadingView.stopAnimating()
            errorLabel.text = "Failed to load items\n\(error.localizedDescription)"
            errorLabel.isHidden = false
            tableView.isHidden = true
        }
    }
}

// MARK: - UITableViewDataSource
extension RepoListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfItems
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: RepoTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? RepoTableViewCell else {
            return UITableViewCell()
        }

        if let item = viewModel.item(at: indexPath.row) {
            cell.configure(with: item)
        }

        return cell
    }
    
    func tableView(heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
}

// MARK: - Data Binding
private extension RepoListViewController {
    func subscribe() {
        viewModel.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)

        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.handleStateChange(state)
            }
            .store(in: &cancellables)
        
//        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, previousTraitCollection: UITraitCollection) in
//            self.tableView.visibleCells.forEach {
//                $0.setNeedsLayout()
//                $0.layoutIfNeeded()
//            }
//        }
    }
}

// MARK: - UITableViewDelegate
extension RepoListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView,
                   willDisplay cell: UITableViewCell,
                   forRowAt indexPath: IndexPath) {
        viewModel.item(at: indexPath.row)?.loadDetailIfNeeded()
    }
}

// MARK: - UITableViewDataSourcePrefetching
extension RepoListViewController: UITableViewDataSourcePrefetching {
    func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) {
        for indexPath in indexPaths {
            if let item = viewModel.item(at: indexPath.row) {
                item.loadDetailIfNeeded()
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cancelPrefetchingForRowsAt indexPaths: [IndexPath]) {
        for indexPath in indexPaths {
            if let item = viewModel.item(at: indexPath.row) {
                item.cancelLoading()
            }
        }
    }
}


