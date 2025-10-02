import UIKit

class ViewController: UIViewController {
    
    private var isAnalog: Bool = true
    private var timer: Timer?
    
    private let analogClockView: UIView = UIView()
    private let hourHand: UIView = UIView()
    private let minuteHand: UIView = UIView()
    private let secondHand: UIView = UIView()
    private let centreCircleView: UIView = UIView()
    
    private let digitalClockView: UIView = UIView()
    private let timeLabel: UILabel = UILabel()
    private let dateLabel: UILabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        SetupUI()
        SetupGestureRecognizer()
        StartClock()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        UpdateClockFrames()
    }
    
    private func SetupGestureRecognizer() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(HandleTap))
        view.addGestureRecognizer(tapGesture)
    }

    private func SetupUI() {
        view.backgroundColor = .systemBackground
        SetupAnalogClock()
        SetupDigitalClock()
        self.analogClockView.isHidden = false
        self.digitalClockView.isHidden = true
    }
    
    private func SetupAnalogClock() {
        analogClockView.backgroundColor = .systemGray6
        analogClockView.layer.cornerRadius = 150
        analogClockView.layer.borderWidth = 4
        analogClockView.layer.borderColor = UIColor.systemGray3.cgColor
        view.addSubview(analogClockView)
        
        let radius: CGFloat = 140
        let center = CGPoint(x: 150, y: 150)
        
        for i in 0..<12 {
            let angle = CGFloat(i) * .pi / 6
            let markerHeight: CGFloat = (i % 3 == 0) ? 20 : 10
            let markerWidth: CGFloat = (i % 3 == 0) ? 4 : 2
            
            let marker = UIView(frame: CGRect(x: 0, y: 0, width: markerWidth, height: markerHeight))
            marker.backgroundColor = .label
            marker.layer.cornerRadius = markerWidth / 2
            
            let x = center.x + radius * sin(angle)
            let y = center.y - radius * cos(angle)
            marker.center = CGPoint(x: x, y: y)
            
            marker.transform = CGAffineTransform(rotationAngle: angle)
            
            analogClockView.addSubview(marker)
        }
        
        hourHand.backgroundColor = .label
        hourHand.frame = CGRect(x: 0, y: 0, width: 6, height: 60)
        hourHand.layer.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        
        minuteHand.backgroundColor = .label
        minuteHand.frame = CGRect(x: 0, y: 0, width: 4, height: 90)
        minuteHand.layer.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        
        secondHand.backgroundColor = .systemRed
        secondHand.frame = CGRect(x: 0, y: 0, width: 2, height: 100)
        secondHand.layer.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        
        centreCircleView.backgroundColor = .systemRed
        centreCircleView.frame = CGRect(x: 0, y: 0, width: 12, height: 12)
        centreCircleView.layer.cornerRadius = 6
        
        analogClockView.addSubview(hourHand)
        analogClockView.addSubview(minuteHand)
        analogClockView.addSubview(secondHand)
        analogClockView.addSubview(centreCircleView)
    }
    
    private func SetupDigitalClock() {
        digitalClockView.backgroundColor = .systemGray6
        digitalClockView.layer.cornerRadius = 20
        view.addSubview(digitalClockView)
        
        timeLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 48, weight: .bold)
        timeLabel.textColor = .label
        timeLabel.textAlignment = .center
        
        dateLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        dateLabel.textColor = .secondaryLabel
        dateLabel.textAlignment = .center
        
        digitalClockView.addSubview(timeLabel)
        digitalClockView.addSubview(dateLabel)
    }
    
    private func UpdateClockFrames() {
        let centerX = view.bounds.midX
        let centerY = view.bounds.midY
        
        analogClockView.frame = CGRect(x: centerX - 150, y: centerY - 150, width: 300, height: 300)
        hourHand.center = CGPoint(x: 150, y: 150)
        minuteHand.center = CGPoint(x: 150, y: 150)
        secondHand.center = CGPoint(x: 150, y: 150)
        centreCircleView.center = CGPoint(x: 150, y: 150)
        
        digitalClockView.frame = CGRect(x: centerX - 150, y: centerY - 100, width: 300, height: 200)
        timeLabel.frame = CGRect(x: 20, y: 40, width: 260, height: 80)
        dateLabel.frame = CGRect(x: 20, y: 120, width: 260, height: 40)
    }
    
    private func StartClock() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.UpdateTime()
        }
        UpdateTime()
    }
    
    private func UpdateTime() {
        let now = Date()
        let calendar = Calendar.current
        
        if isAnalog {
            UpdateAnalogTime(now, calendar: calendar)
        } else {
            UpdateDigitalTime(now, calendar: calendar)
        }
    }
    
    private func UpdateAnalogTime(_ date: Date, calendar: Calendar) {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        
        guard let hour = components.hour,
              let minute = components.minute,
              let second = components.second else { return }
        
        let hoursAngle = (CGFloat(hour % 12) + CGFloat(minute) / 60.0) * .pi / 6.0
        let minutesAngle = (CGFloat(minute) + CGFloat(second) / 60.0) * .pi / 30.0
        let secondsAngle = CGFloat(second) * .pi / 30.0
        
        UIView.animate(withDuration: 0.5) {
            self.hourHand.transform = CGAffineTransform(rotationAngle: hoursAngle)
            self.minuteHand.transform = CGAffineTransform(rotationAngle: minutesAngle)
            self.secondHand.transform = CGAffineTransform(rotationAngle: secondsAngle)
        }
    }
    
    private func UpdateDigitalTime(_ date: Date, calendar: Calendar) {
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .medium
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .full
        
        timeLabel.text = timeFormatter.string(from: date)
        dateLabel.text = dateFormatter.string(from: date)
    }
    
    private func ToggleClock() {
        let transitionOptions: UIView.AnimationOptions = [ .curveEaseInOut]
        
        UIView.transition(with: view, duration: 0.6, options: transitionOptions, animations: {
            self.isAnalog.toggle()
            self.analogClockView.isHidden = !self.isAnalog
            self.digitalClockView.isHidden = self.isAnalog
        }) { _ in
            self.UpdateTime()
        }
    }
    
    private func ProvideHapticFeedback() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    @objc private func HandleTap() {
        ProvideHapticFeedback()
        ToggleClock()
    }
}

