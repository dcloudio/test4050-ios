import UIKit
import QuartzCore

class Test4050TextViewController: UIViewController {
    
    lazy var addButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "同屏显示4050个元素-UIKit"
        config.baseBackgroundColor = .systemBlue
        config.cornerStyle = .medium
        
        let button = UIButton(configuration: config, primaryAction: UIAction(handler: { [weak self] _ in
            self?.addTapped()
        }))
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.clipsToBounds = true
        return view
    }()

    lazy var resultLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "total: --ms"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .black
        label.textAlignment = .center
        return label
    }()
    
    let cellBackgroundColor = UIColor(red: 133 / 255.0, green: 216 / 255.0, blue: 180 / 255.0, alpha: 1.0)
    let spacing: CGFloat = 1
    let numberOfRows = 50
    let numberOfColumns = 40
    let labelFontSize: CGFloat = 5
    
    private var startTime: CFAbsoluteTime = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
    }
    
    func setupUI() {
        view.addSubview(addButton)
        view.addSubview(resultLabel)
        view.addSubview(containerView)
        
        NSLayoutConstraint.activate([
            addButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addButton.heightAnchor.constraint(equalToConstant: 48),

            resultLabel.topAnchor.constraint(equalTo: addButton.bottomAnchor, constant: 8),
            resultLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            resultLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            resultLabel.heightAnchor.constraint(equalToConstant: 20),
            
            containerView.topAnchor.constraint(equalTo: resultLabel.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    @objc func addTapped() {
        
        startTime = CFAbsoluteTimeGetCurrent()
        
        cleanTapped()
        
        var currentY: CGFloat = 0.0
        
        for _ in 0..<numberOfRows {
            var currentX: CGFloat = 0.0
            var maxHeightInRow: CGFloat = 0.0
            
            let rowView = UIView()
            containerView.addSubview(rowView)
            
            for col in 0..<numberOfColumns {
                let label = UILabel()
                label.text = "\(col)"
                label.font = UIFont.systemFont(ofSize: labelFontSize)
                label.textAlignment = .center
                label.sizeToFit()
                
                let labelWidth = label.frame.width
                let labelHeight = label.frame.height
                
                let cellView = UIView()
                cellView.backgroundColor = cellBackgroundColor
                cellView.frame = CGRect(x: currentX, y: 0, width: labelWidth, height: labelHeight)
                
                label.frame = CGRect(x: 0, y: 0, width: labelWidth, height: labelHeight)
                cellView.addSubview(label)
                
                rowView.addSubview(cellView)
                if col == 0 {
                    rowView.frame = CGRect(x: 0, y: currentY, width: containerView.frame.width, height: labelHeight)
                }
                
                currentX += labelWidth + spacing
                maxHeightInRow = max(maxHeightInRow, labelHeight)
            }
            
            if numberOfColumns > 0 && maxHeightInRow > 0 {
                currentY += maxHeightInRow + spacing
            }
        }
        
        // 使用 CATransaction completion 作为统计结束点更合理：
        // UIKit 的 addSubview/frame 修改只是更新本轮视图状态，不能代表这批 UI 变更已经提交完成；
        // CATransaction completion 会在本轮 Core Animation 事务完成后回调，更接近一次视图更新真正结束的时机。
        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in
            guard let self else { return }

            let end = CFAbsoluteTimeGetCurrent()
            let timeElapsed = (end - self.startTime) * 1000
            self.resultLabel.text = String(format: "total: %.2fms", timeElapsed)
        }
        CATransaction.commit()
    }
    
    @objc func cleanTapped() {
        containerView.subviews.forEach { $0.removeFromSuperview() }
    }
}
