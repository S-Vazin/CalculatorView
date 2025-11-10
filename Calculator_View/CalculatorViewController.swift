// Main calculator view controller using UIKit and stack views
// Layout and outlets for storyboard setup

import UIKit

class CalculatorViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet weak var displayLabel: UILabel!
    // Consider connecting all buttons as a collection:
    @IBOutlet var calculatorButtons: [UIButton]!
    
    // Additional display labels for history and current value when building UI programmatically
    private var historyLabel: UILabel?
    private var currentValueLabel: UILabel?
    
    // MARK: - Calculator State
    private var currentInput: String = "0" { didSet { updateDisplay() } }
    private var previousValue: Double?
    private var pendingOperator: String?
    private var isEnteringNumber: Bool = false
    private var historyText: String = "" { didSet { updateDisplay() } }
    
    // MARK: - Button Titles (Array for setup/reference)
    let buttonTitles: [[String]] = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "–"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    
    // MARK: - Programmatic UI Metrics
    private struct CalcMetrics {
        var currentFont: UIFont
        var historyFont: UIFont
        var buttonFont: UIFont
        var buttonDiameter: CGFloat
        var horizontalPadding: CGFloat
        var verticalPadding: CGFloat
        var gridSpacing: CGFloat
        var rowSpacing: CGFloat
        
        static func portrait() -> CalcMetrics {
            CalcMetrics(
                currentFont: UIFont.systemFont(ofSize: 64, weight: .thin),
                historyFont: UIFont.systemFont(ofSize: 22, weight: .regular),
                buttonFont: UIFont.systemFont(ofSize: 28, weight: .regular),
                buttonDiameter: 70,
                horizontalPadding: 16,
                verticalPadding: 16,
                gridSpacing: 8,
                rowSpacing: 8
            )
        }
        
        static func landscape() -> CalcMetrics {
            CalcMetrics(
                currentFont: UIFont.systemFont(ofSize: 48, weight: .thin),
                historyFont: UIFont.systemFont(ofSize: 18, weight: .regular),
                buttonFont: UIFont.systemFont(ofSize: 24, weight: .regular),
                buttonDiameter: 60,
                horizontalPadding: 16,
                verticalPadding: 16,
                gridSpacing: 8,
                rowSpacing: 8
            )
        }
    }
    
    private var metrics = CalcMetrics.portrait()
    
    // MARK: - Programmatic UI Storage
    
    private var programmaticDisplayLabel: UILabel?
    private var gridStackRef: UIStackView?
    
    private var buttonRefs: [UIButton] = []
    private var gridTopConstraint: NSLayoutConstraint?
    private var gridBottomConstraint: NSLayoutConstraint?
    private var gridLeadingConstraint: NSLayoutConstraint?
    private var gridTrailingConstraint: NSLayoutConstraint?
    
    // MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        // Set up UI appearance, button corner radii, font, etc. if needed
        // Example: calculatorButtons.forEach { $0.layer.cornerRadius = 8 }
        updateDisplay()
        
        // If UI isn't built from storyboard, set it up programmatically
        if gridStackRef == nil {
            setupUI()
        }
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        applyMetrics(for: view.bounds.size)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyMetrics(for: view.bounds.size)
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            self.applyMetrics(for: size)
            self.view.layoutIfNeeded()
        }) { _ in
            // Ensure final layout after rotation
            self.applyMetrics(for: self.view.bounds.size)
        }
    }
    
    // MARK: - Helpers
    private func updateDisplay() {
        displayLabel?.text = currentInput
        programmaticDisplayLabel?.text = currentInput
        historyLabel?.text = historyText
        currentValueLabel?.text = currentInput
    }

    private func appendDigit(_ digit: String) {
        if isEnteringNumber {
            if currentInput == "0" {
                currentInput = digit
            } else {
                currentInput += digit
            }
        } else {
            currentInput = digit
            isEnteringNumber = true
        }
    }

    private func appendDecimalPoint() {
        if !currentInput.contains(".") {
            currentInput += isEnteringNumber ? "." : "0."
            isEnteringNumber = true
        }
    }

    private func applyOperator(_ op: String) {
        let currentValue = Double(currentInput) ?? 0
        if let prev = previousValue, let pending = pendingOperator, isEnteringNumber {
            let result = performOperation(pending, lhs: prev, rhs: currentValue)
            previousValue = result
            currentInput = normalize(result)
        } else {
            previousValue = currentValue
        }
        // Update history to show previous value and operator
        if let prev = previousValue {
            historyText = "\(normalize(prev)) \(op)"
        } else {
            historyText = "\(normalize(currentValue)) \(op)"
        }
        pendingOperator = op
        isEnteringNumber = false
    }

    private func performEquals() {
        let currentValue = Double(currentInput) ?? 0
        if let prev = previousValue, let pending = pendingOperator {
            historyText = "\(normalize(prev)) \(pending) \(normalize(currentValue)) ="
            let result = performOperation(pending, lhs: prev, rhs: currentValue)
            currentInput = normalize(result)
            previousValue = nil
            pendingOperator = nil
            isEnteringNumber = false
        }
    }

    private func performOperation(_ op: String, lhs: Double, rhs: Double) -> Double {
        switch op {
        case "+": return lhs + rhs
        case "–", "-": return lhs - rhs
        case "×", "x", "*": return lhs * rhs
        case "÷", "/": return rhs == 0 ? lhs : lhs / rhs
        default: return rhs
        }
    }

    private func clearAll() {
        currentInput = "0"
        previousValue = nil
        pendingOperator = nil
        isEnteringNumber = false
        historyText = ""
    }

    private func toggleSign() {
        if let val = Double(currentInput) {
            currentInput = normalize(-val)
        }
    }

    private func percent() {
        if let val = Double(currentInput) {
            currentInput = normalize(val / 100.0)
        }
    }

    private func normalize(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "Error" }
        let intVal = Int(value)
        if Double(intVal) == value {
            return String(intVal)
        } else {
            // Limit to a reasonable number of fraction digits
            let formatter = NumberFormatter()
            formatter.maximumFractionDigits = 8
            formatter.minimumFractionDigits = 0
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = false
            return formatter.string(from: NSNumber(value: value)) ?? String(value)
        }
    }
    
    // MARK: - Actions
    @IBAction func calculatorButtonTapped(_ sender: UIButton) {
        guard let title = sender.currentTitle else { return }
        switch title {
        case "0","1","2","3","4","5","6","7","8","9":
            appendDigit(title)
        case ".":
            appendDecimalPoint()
        case "+","–","-","×","x","*","÷","/":
            applyOperator(title)
        case "=":
            performEquals()
        case "C", "AC":
            clearAll()
        case "±":
            toggleSign()
        case "%":
            percent()
        default:
            break
        }
    }
    
    // MARK: - Programmatic UI Setup (if used)
    
    private func makeButton(title: String, rowIndex: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .darkGray
        button.titleLabel?.font = metrics.buttonFont
        button.layer.cornerRadius = metrics.buttonDiameter / 2
        button.clipsToBounds = true
        
        // Remove fixed height constraint to allow dynamic sizing
        // button.heightAnchor.constraint(equalToConstant: metrics.buttonDiameter).isActive = true
        
        if title == "0" {
            button.contentHorizontalAlignment = .left
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 0)
        } else {
            button.contentHorizontalAlignment = .center
        }
        
        button.addTarget(self, action: #selector(calculatorButtonTapped(_:)), for: .touchUpInside)
        return button
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        let safe = view.safeAreaLayoutGuide
        
        // Display container
        let displayContainer = UIView()
        displayContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(displayContainer)

        NSLayoutConstraint.activate([
            displayContainer.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            displayContainer.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            displayContainer.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16)
        ])

        // History (small) label
        let history = UILabel()
        history.translatesAutoresizingMaskIntoConstraints = false
        history.textAlignment = .right
        history.textColor = UIColor(white: 0.8, alpha: 1)
        history.font = UIFont.systemFont(ofSize: 22, weight: .regular)
        history.numberOfLines = 1
        history.text = ""

        // Current value (large) label
        let current = UILabel()
        current.translatesAutoresizingMaskIntoConstraints = false
        current.textAlignment = .right
        current.textColor = .white
        current.font = UIFont.systemFont(ofSize: 64, weight: .thin)
        current.adjustsFontSizeToFitWidth = true
        current.minimumScaleFactor = 0.3
        current.numberOfLines = 1
        current.text = currentInput

        displayContainer.addSubview(history)
        displayContainer.addSubview(current)

        NSLayoutConstraint.activate([
            history.leadingAnchor.constraint(equalTo: displayContainer.leadingAnchor),
            history.trailingAnchor.constraint(equalTo: displayContainer.trailingAnchor),
            history.topAnchor.constraint(equalTo: displayContainer.topAnchor),

            current.leadingAnchor.constraint(equalTo: displayContainer.leadingAnchor),
            current.trailingAnchor.constraint(equalTo: displayContainer.trailingAnchor),
            current.topAnchor.constraint(equalTo: history.bottomAnchor, constant: 8),
            current.bottomAnchor.constraint(equalTo: displayContainer.bottomAnchor),
            current.heightAnchor.constraint(equalToConstant: 88)
        ])

        // Store references and backfill displayLabel for existing code paths
        self.historyLabel = history
        self.currentValueLabel = current
        programmaticDisplayLabel = current
        if displayLabel == nil { displayLabel = current }
        
        // Setup button grid container:
        let gridStack = UIStackView()
        gridStack.axis = .vertical
        gridStack.spacing = metrics.gridSpacing
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridStack)
        gridStackRef = gridStack
        
        // Create rows and buttons
        for (rowIndex, rowTitles) in buttonTitles.enumerated() {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = metrics.rowSpacing
            rowStack.distribution = .fillEqually
            rowStack.translatesAutoresizingMaskIntoConstraints = false
            
            for title in rowTitles {
                let button = makeButton(title: title, rowIndex: rowIndex)
                rowStack.addArrangedSubview(button)
                buttonRefs.append(button)
            }
            
            // For last row, zero button should be double width
            if rowIndex == buttonTitles.count - 1 {
                if let zeroButton = rowStack.arrangedSubviews.first {
                    zeroButton.widthAnchor.constraint(equalTo: rowStack.widthAnchor, multiplier: 0.5, constant: -metrics.rowSpacing / 2).isActive = true
                }
            }
            
            gridStack.addArrangedSubview(rowStack)
        }
        
        gridLeadingConstraint = gridStack.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: metrics.horizontalPadding)
        gridTrailingConstraint = gridStack.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -metrics.horizontalPadding)
        gridTopConstraint = gridStack.topAnchor.constraint(equalTo: displayContainer.bottomAnchor, constant: metrics.verticalPadding)
        gridBottomConstraint = gridStack.bottomAnchor.constraint(lessThanOrEqualTo: safe.bottomAnchor, constant: -metrics.verticalPadding)
        NSLayoutConstraint.activate([
            gridLeadingConstraint!, gridTrailingConstraint!, gridTopConstraint!, gridBottomConstraint!
        ])
        
        view.layoutIfNeeded()
    }
    
    private func applyMetrics(for size: CGSize) {
        let isLandscape = size.width > size.height
        metrics = isLandscape ? CalcMetrics.landscape() : CalcMetrics.portrait()

        // Ensure UI exists if using programmatic layout
        if gridStackRef == nil {
            setupUI()
        }

        // Update display fonts
        currentValueLabel?.font = metrics.currentFont
        historyLabel?.font = metrics.historyFont

        // Update paddings on grid constraints
        gridLeadingConstraint?.constant = metrics.horizontalPadding
        gridTrailingConstraint?.constant = -metrics.horizontalPadding
        gridTopConstraint?.constant = metrics.verticalPadding
        gridBottomConstraint?.constant = -metrics.verticalPadding

        // Update spacings
        gridStackRef?.spacing = metrics.gridSpacing
        gridStackRef?.arrangedSubviews.forEach { row in
            if let rowStack = row as? UIStackView { rowStack.spacing = metrics.rowSpacing }
        }

        // Compute dynamic button diameter to fit width and height
        guard let grid = gridStackRef else { view.layoutIfNeeded(); return }
        view.layoutIfNeeded()
        let columns: CGFloat = 4
        let rows: CGFloat = 5
        
        // Determine total horizontal spacing between buttons in a row
        let firstRowSpacing: CGFloat = (grid.arrangedSubviews.first as? UIStackView)?.spacing ?? metrics.rowSpacing
        let totalHorizontalSpacing = (columns - 1) * firstRowSpacing

        let gridWidth = view.bounds.width - (metrics.horizontalPadding * 2)
        let maxDiameterByWidth = (gridWidth - totalHorizontalSpacing) / columns

        let totalVerticalSpacing: CGFloat = (rows - 1) * grid.spacing
        // Estimate available height below the display container
        let topY = (historyLabel?.superview?.frame.maxY ?? 0) + metrics.verticalPadding
        let availableHeight = view.bounds.height - topY - metrics.verticalPadding
        let maxDiameterByHeight = (availableHeight - totalVerticalSpacing) / rows

        let diameter = floor(min(maxDiameterByWidth, maxDiameterByHeight))

        // Apply sizes and fonts
        buttonRefs.forEach { button in
            // Remove existing explicit height constraints on button
            let heightConstraints = button.constraints.filter { $0.firstAttribute == .height }
            NSLayoutConstraint.deactivate(heightConstraints)
            button.heightAnchor.constraint(equalToConstant: diameter).isActive = true
            button.layer.cornerRadius = diameter / 2
            button.titleLabel?.font = metrics.buttonFont
        }

        // Keep zero button left-aligned
        if let lastRow = grid.arrangedSubviews.last as? UIStackView,
           let zeroButton = lastRow.arrangedSubviews.first as? UIButton {
            zeroButton.layer.cornerRadius = diameter / 2
        }

        view.layoutIfNeeded()
    }
}

// MARK: - Storyboard/AutoLayout Setup Notes
//
// 1. Add UILabel at top for display, connect to displayLabel outlet.
// 2. Use nested UIStackViews to lay out rows and columns of buttons as per buttonTitles.
// 3. Assign button tags or use accessibilityIdentifier for identification if needed.
// 4. Connect all calculator buttons to calculatorButtonTapped IBAction.
// 5. Use AutoLayout constraints for full device and orientation support.
// 6. Make the '0' button double width by adjusting constraints or content hugging.

