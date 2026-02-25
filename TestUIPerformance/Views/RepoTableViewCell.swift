//
//  RepoTableViewCell.swift
//  TestUIPerformance
//
//  Created by Penny Huang on 2026/1/15.
//

import UIKit
import Combine

final class PathCache {
    static let shared = PathCache()
    let pathCache = NSCache<NSValue, CGPath>()
    func setCache(bounds: CGRect, path: CGPath) {
        let key = NSValue(cgRect: bounds)
        pathCache.setObject(path, forKey: key)
    }
    func getCache(bounds: CGRect) -> CGPath? {
        let key = NSValue(cgRect: bounds)
        return pathCache.object(forKey: key)
    }
}

final class RepoTableViewCell: UITableViewCell {
    // MARK: Static Properties
    static let reuseIdentifier = "RepoTableViewCell"
    
    // MARK: Properties
    private var cancellables = Set<AnyCancellable>()
    private var cachedPaths: [CGRect: CGPath] = [:]
    private let cached = PathCache.shared

    
    // MARK: - UI Components
    private let containerView = UIView()
    private let maskLayer = CAShapeLayer()
    private var lastBounds: CGRect = .zero
    private let shadowView = UIView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.numberOfLines = 1
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let commitsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = false
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.startAnimating()
        return indicator
    }()
    
    private let loadingView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .label
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func layoutSubviews() {
        super.layoutSubviews()

        let bounds = containerView.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }
        guard bounds != lastBounds else { return }
        print("bounds: \(containerView.bounds)")

        lastBounds = bounds
        updateCornerPath(in: bounds)
        updateShadowPath(bounds: bounds)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        cancellables.removeAll()
        
        resetRepoLabels()
        resetCommitLabels()
        loadingView.isHidden = true
    }
    
    // MARK: - Configuration
    func configure(with viewModel: RepoViewModel) {
        titleLabel.text = "Repo: \(viewModel.name)"
        descriptionLabel.text = "Description: \(viewModel.description)"
        subscribe(viewModel: viewModel)
    }
}

// MARK: - UI Setup
private extension RepoTableViewCell {
    func setupUI() {
        setupContainerView()
        setupLabels()
        setupCommitsView()
        setupShadowView()
        selectionStyle = .none
    }
    
    func setupContainerView() {
        contentView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])

        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.mask = maskLayer
    }

    func setupLabels() {
        containerView.addSubview(titleLabel)
        containerView.addSubview(descriptionLabel)
        containerView.addSubview(commitsContainerView)
        
        NSLayoutConstraint.activate([
            // Title label
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // Description label
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            descriptionLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 17),
            
            // Commits container
            commitsContainerView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            commitsContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            commitsContainerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            commitsContainerView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
        ])
    }
    
    func setupCommitsView() {
        commitsContainerView.addSubview(authorLabel)
        commitsContainerView.addSubview(dateLabel)
        commitsContainerView.addSubview(messageLabel)
        commitsContainerView.addSubview(loadingView)
        loadingView.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            // Author label
            authorLabel.topAnchor.constraint(equalTo: commitsContainerView.topAnchor, constant: 8),
            authorLabel.leadingAnchor.constraint(equalTo: commitsContainerView.leadingAnchor, constant: 8),
            authorLabel.widthAnchor.constraint(equalTo: commitsContainerView.widthAnchor, multiplier: 0.5, constant: -14),
            
            // Date label
            dateLabel.topAnchor.constraint(equalTo: commitsContainerView.topAnchor, constant: 8),
            dateLabel.leadingAnchor.constraint(equalTo: authorLabel.trailingAnchor, constant: 12),
            dateLabel.trailingAnchor.constraint(equalTo: commitsContainerView.trailingAnchor, constant: -8),
            
            // Message label
            messageLabel.topAnchor.constraint(equalTo: authorLabel.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: commitsContainerView.leadingAnchor, constant: 8),
            messageLabel.trailingAnchor.constraint(equalTo: commitsContainerView.trailingAnchor, constant: -8),
            messageLabel.bottomAnchor.constraint(equalTo: commitsContainerView.bottomAnchor, constant: -8),
            
            // Loading view
            loadingView.topAnchor.constraint(equalTo: commitsContainerView.topAnchor),
            loadingView.leadingAnchor.constraint(equalTo: commitsContainerView.leadingAnchor),
            loadingView.trailingAnchor.constraint(equalTo: commitsContainerView.trailingAnchor),
            loadingView.bottomAnchor.constraint(equalTo: commitsContainerView.bottomAnchor),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: loadingView.centerYAnchor)
        ])
        resetCommitLabels()
    }

    func setupShadowView() {
        contentView.addSubview(shadowView)
        shadowView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            shadowView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            shadowView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            shadowView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            shadowView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])

        shadowView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: shadowView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: shadowView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: shadowView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: shadowView.bottomAnchor)
        ])

        shadowView.layer.shadowColor = UIColor.black.cgColor
        shadowView.layer.shadowOpacity = 0.2
        shadowView.layer.shadowRadius = 3
        shadowView.layer.shadowOffset = CGSize(width: 2, height: 2)
        shadowView.layer.masksToBounds = false
        shadowView.layer.shouldRasterize = true
        shadowView.layer.rasterizationScale = UIScreen.main.scale
    }
    
    func updateCornerPath(in rect: CGRect) {
        if let cachedPath = cached.getCache(bounds: bounds) {
            maskLayer.frame = bounds
            maskLayer.path = cachedPath
            return
        }
        
        let path = UIBezierPath()

        let tr: CGFloat = 10
        let bl: CGFloat = 10
        let br: CGFloat = 30

        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: 0, y: 0))

        path.addLine(to: CGPoint(x: w - tr, y: 0))
        path.addArc(
            withCenter: CGPoint(x: w - tr, y: tr),
            radius: tr,
            startAngle: -.pi / 2,
            endAngle: 0,
            clockwise: true
        )

        path.addLine(to: CGPoint(x: w, y: h - br))
        path.addArc(
            withCenter: CGPoint(x: w - br, y: h - br),
            radius: br,
            startAngle: 0,
            endAngle: .pi / 2,
            clockwise: true
        )

        path.addLine(to: CGPoint(x: bl, y: h))
        path.addArc(
            withCenter: CGPoint(x: bl, y: h - bl),
            radius: bl,
            startAngle: .pi / 2,
            endAngle: .pi,
            clockwise: true
        )

        path.addLine(to: CGPoint(x: 0, y: 0))

        path.close()
        
        // Cache the path for future use
        cached.setCache(bounds: bounds, path: path.cgPath)
        
        maskLayer.frame = bounds
        maskLayer.path = path.cgPath
    }
    
    func updateShadowPath(bounds: CGRect) {
        if let path = cached.getCache(bounds: bounds) {
            shadowView.layer.shadowPath = path
        } else {
            shadowView.layer.shadowPath = UIBezierPath(
                roundedRect: bounds,
                cornerRadius: 30
            ).cgPath
        }
    }
}

// MARK: - UI State Changes
private extension RepoTableViewCell {
    func render(_ state: DetailState) {
        switch state {
        case .loading:
            showLoadingState()
        case .loaded(let detail):
            showCommitDetails(
                authorName: detail.authorName,
                date: detail.date,
                message: detail.message
            )
            
            loadingView.isHidden = true
        case .error:
            loadingView.isHidden = true
        default:
            break
        }
    }
    
    func showLoadingState() {
        loadingView.isHidden = false
    }
    
    func resetRepoLabels() {
        titleLabel.text = "Repo: N/A"
        descriptionLabel.text = "Description: N/A"
    }
    
    func resetCommitLabels() {
        showCommitDetails(authorName: "N/A", date: "N/A", message: "N/A")
    }
    
    func showCommitDetails(authorName: String, date: String, message: String) {
        dateLabel.text = "📅 \(formatDate(date))"
        authorLabel.text = "👤 \(authorName)"
        messageLabel.text = "Message: \(message)"
    }
    
    func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .short
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        return dateString
    }
}

// MARK: - Subscriptions
private extension RepoTableViewCell {
    func subscribe(viewModel: RepoViewModel) {
        cancellables.removeAll()
        viewModel.$state
            .sink { [weak self] state in
                self?.render(state)
            }
            .store(in: &cancellables)
    }
}
