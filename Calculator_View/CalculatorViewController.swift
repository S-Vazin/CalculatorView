// Main calculator view controller using UIKit and stack views
// Layout and outlets for storyboard setup

import UIKit

class CalculatorViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet weak var displayLabel: UILabel!
    // Consider connecting all buttons as a collection:
    @IBOutlet var calculatorButtons: [UIButton]!
    
    // MARK: - Button Titles (Array for setup/reference)
    let buttonTitles: [[String]] = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "–"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    
    // MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        // Set up UI appearance, button corner radii, font, etc. if needed
        // Example: calculatorButtons.forEach { $0.layer.cornerRadius = 8 }
    }
    
    // MARK: - Actions
    @IBAction func calculatorButtonTapped(_ sender: UIButton) {
        // Placeholder for future logic.
        // Use sender.currentTitle to determine which button was tapped.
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

