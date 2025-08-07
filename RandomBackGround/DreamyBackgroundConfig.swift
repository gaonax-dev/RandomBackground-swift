import UIKit
import CoreGraphics
import QuartzCore

// MARK: - 배경 생성 설정 구조체
struct DreamyBackgroundConfig {
    let seed: String
    let colorScheme: ColorScheme
    let particleCount: Int
    let curveComplexity: Float
    let animationSpeed: Float
    let blurRadius: Float
    
    enum ColorScheme: CaseIterable {
        case oceanic, sunset, cosmic, forest, aurora
        
        var colors: [UIColor] {
            switch self {
            case .oceanic:
                return [UIColor(red: 0.12, green: 0.24, blue: 0.45, alpha: 1.0),
                       UIColor(red: 0.16, green: 0.32, blue: 0.59, alpha: 1.0),
                       UIColor(red: 0.29, green: 0.56, blue: 0.89, alpha: 1.0)]
            case .sunset:
                return [UIColor(red: 0.89, green: 0.35, blue: 0.13, alpha: 1.0),
                       UIColor(red: 0.89, green: 0.71, blue: 0.76, alpha: 1.0),
                       UIColor(red: 1.0, green: 0.84, blue: 0.4, alpha: 1.0)]
            case .cosmic:
                return [UIColor(red: 0.13, green: 0.05, blue: 0.35, alpha: 1.0),
                       UIColor(red: 0.55, green: 0.27, blue: 0.64, alpha: 1.0),
                       UIColor(red: 0.89, green: 0.35, blue: 0.76, alpha: 1.0)]
            case .forest:
                return [UIColor(red: 0.13, green: 0.35, blue: 0.18, alpha: 1.0),
                       UIColor(red: 0.35, green: 0.67, blue: 0.32, alpha: 1.0),
                       UIColor(red: 0.64, green: 0.89, blue: 0.55, alpha: 1.0)]
            case .aurora:
                return [UIColor(red: 0.0, green: 0.2, blue: 0.4, alpha: 1.0),
                       UIColor(red: 0.0, green: 0.8, blue: 0.6, alpha: 1.0),
                       UIColor(red: 0.6, green: 0.9, blue: 0.3, alpha: 1.0)]
            }
        }
    }
}

// MARK: - 실시간 애니메이션 뷰

class DreamyBackgroundView: UIView {
    private var config: DreamyBackgroundConfig
    private var displayLink: CADisplayLink?
    private var startTime: CFTimeInterval = 0
    private var orbLayers: [CAShapeLayer] = []
    private var particleLayers: [CAShapeLayer] = []
    private var waveLayer: CAGradientLayer?
    private var rng: SeededRandom
    
    init(config: DreamyBackgroundConfig) {
        self.config = config
        self.rng = SeededRandom(seed: config.seed)
        super.init(frame: .zero)
        setupBackground()
        setupLayers()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = bounds
        gradientLayer.colors = config.colorScheme.colors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(gradientLayer)
    }
    
    private func setupLayers() {
        createOrbLayers()
        createParticleLayers()
        createWaveLayer()
    }
    
    // DreamyBackgroundView 클래스 내부에 추가
    func updateConfig(_ newConfig: DreamyBackgroundConfig) {
        // 설정이 실제로 변경되었는지 확인
        guard config.seed != newConfig.seed ||
              config.particleCount != newConfig.particleCount ||
              config.curveComplexity != newConfig.curveComplexity ||
              config.animationSpeed != newConfig.animationSpeed ||
              config.blurRadius != newConfig.blurRadius else {
            return
        }
        
        // 설정 업데이트
        self.config = newConfig
        self.rng = SeededRandom(seed: newConfig.seed)
        
        // 기존 레이어들 제거
        orbLayers.forEach { $0.removeFromSuperlayer() }
        particleLayers.forEach { $0.removeFromSuperlayer() }
        waveLayer?.removeFromSuperlayer()
        
        orbLayers.removeAll()
        particleLayers.removeAll()
        waveLayer = nil
        
        // 배경 그라디언트 업데이트
        if let gradientLayer = layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.colors = newConfig.colorScheme.colors.map { $0.cgColor }
        }
        
        // 새로운 레이어들 생성
        setupLayers()
        
        // 애니메이션이 실행 중이었다면 재시작
        if displayLink != nil {
            stopAnimation()
            startAnimation()
        }
    }
    
    private func createOrbLayers() {
        let orbCount = 3 + rng.nextInt(max: 3)
        
        for i in 0..<orbCount {
            let orbLayer = CAShapeLayer()
            let size = CGFloat(200 + rng.nextInt(max: 200))
            let x = CGFloat(rng.nextFloat() * Float(bounds.width))
            let y = CGFloat(rng.nextFloat() * Float(bounds.height))
            
            orbLayer.frame = CGRect(x: x, y: y, width: size, height: size)
            orbLayer.path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: CGSize(width: size, height: size))).cgPath
            
            // 방사형 그라디언트 효과
            let color = config.colorScheme.colors[i % config.colorScheme.colors.count]
            orbLayer.fillColor = color.withAlphaComponent(0.3).cgColor
            orbLayer.filters = [createBlurFilter()]
            
            layer.addSublayer(orbLayer)
            orbLayers.append(orbLayer)
        }
    }
    
    private func createParticleLayers() {
        for _ in 0..<config.particleCount {
            let particleLayer = CAShapeLayer()
            let size = CGFloat(2 + rng.nextFloat() * 4)
            let x = CGFloat(rng.nextFloat() * Float(bounds.width))
            let y = CGFloat(rng.nextFloat() * Float(bounds.height))
            
            particleLayer.frame = CGRect(x: x, y: y, width: size, height: size)
            particleLayer.path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: CGSize(width: size, height: size))).cgPath
            particleLayer.fillColor = UIColor.white.withAlphaComponent(0.6).cgColor
            
            layer.addSublayer(particleLayer)
            particleLayers.append(particleLayer)
        }
    }
    
    private func createWaveLayer() {
        waveLayer = CAGradientLayer()
        waveLayer?.frame = bounds
        waveLayer?.type = .conic
        waveLayer?.colors = [
            UIColor.white.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor,
            UIColor.white.withAlphaComponent(0.05).cgColor,
            UIColor.clear.cgColor
        ]
        waveLayer?.startPoint = CGPoint(x: 0.5, y: 0.5)
        waveLayer?.endPoint = CGPoint(x: 1.0, y: 0.5)
        
        if let waveLayer = waveLayer {
            layer.addSublayer(waveLayer)
        }
    }
    
    private func createBlurFilter() -> CIFilter {
        let filter = CIFilter(name: "CIGaussianBlur")!
        filter.setValue(config.blurRadius, forKey: kCIInputRadiusKey)
        return filter
    }
    
    func startAnimation() {
        startTime = CACurrentMediaTime()
        displayLink = CADisplayLink(target: self, selector: #selector(updateAnimation))
        displayLink?.add(to: .current, forMode: .default)
    }
    
    func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    @objc private func updateAnimation() {
        let elapsed = Float(CACurrentMediaTime() - startTime) * config.animationSpeed
        
        // 오브 애니메이션
        for (index, orbLayer) in orbLayers.enumerated() {
            let phase = Float(index) * 0.5
            let x = cos(elapsed + phase) * 50
            let y = sin(elapsed * 0.7 + phase) * 30
            let scale = 0.9 + sin(elapsed * 0.5 + phase) * 0.2
            
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            orbLayer.transform = CATransform3DMakeTranslation(CGFloat(x), CGFloat(y), 0)
            orbLayer.transform = CATransform3DScale(orbLayer.transform, CGFloat(scale), CGFloat(scale), 1)
            CATransaction.commit()
        }
        
        // 파티클 애니메이션
        for (index, particleLayer) in particleLayers.enumerated() {
            let phase = Float(index) * 0.1
            let x = cos(elapsed * 0.3 + phase) * 20
            let y = sin(elapsed * 0.2 + phase) * 15
            let alpha = 0.3 + sin(elapsed + phase) * 0.3
            
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            particleLayer.transform = CATransform3DMakeTranslation(CGFloat(x), CGFloat(y), 0)
            particleLayer.opacity = Float(max(0, alpha))
            CATransaction.commit()
        }
        
        // 웨이브 회전
        waveLayer?.transform = CATransform3DMakeRotation(CGFloat(elapsed * 0.1), 0, 0, 1)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.sublayers?.first?.frame = bounds
        waveLayer?.frame = bounds
    }
}

// MARK: - 정적 이미지 생성기
class DreamyBackgroundGenerator {
    static func generateStaticImage(config: DreamyBackgroundConfig, size: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: size)
        let rng = SeededRandom(seed: config.seed)
        
        return renderer.image { context in
            let cgContext = context.cgContext
            
            // 배경 그라디언트
            drawBackground(cgContext: cgContext, config: config, size: size)
            
            // 오브들
            drawOrbs(cgContext: cgContext, config: config, size: size, rng: rng)
            
            // 파티클들
            drawParticles(cgContext: cgContext, config: config, size: size, rng: rng)
            
            // 웨이브 효과
            drawWave(cgContext: cgContext, config: config, size: size, rng: rng)
        }
    }
    
    private static func drawBackground(cgContext: CGContext, config: DreamyBackgroundConfig, size: CGSize) {
        let colors = config.colorScheme.colors.map { $0.cgColor }
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                colors: colors as CFArray,
                                locations: nil)!
        
        cgContext.drawLinearGradient(gradient,
                                   start: CGPoint(x: 0, y: 0),
                                   end: CGPoint(x: size.width, y: size.height),
                                   options: [])
    }
    
    private static func drawOrbs(cgContext: CGContext, config: DreamyBackgroundConfig, size: CGSize, rng: SeededRandom) {
        let orbCount = 3 + rng.nextInt(max: 3)
        
        for i in 0..<orbCount {
            let orbSize = CGFloat(100 + rng.nextInt(max: 200))
            let x = CGFloat(rng.nextFloat()) * size.width
            let y = CGFloat(rng.nextFloat()) * size.height
            
            let color = config.colorScheme.colors[i % config.colorScheme.colors.count]
            let center = CGPoint(x: x, y: y)
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                    colors: [color.withAlphaComponent(0.4).cgColor,
                                           UIColor.clear.cgColor] as CFArray,
                                    locations: [0.0, 1.0])!
            
            cgContext.drawRadialGradient(gradient,
                                       startCenter: center,
                                       startRadius: 0,
                                       endCenter: center,
                                       endRadius: orbSize / 2,
                                       options: [])
        }
    }
    
    private static func drawParticles(cgContext: CGContext, config: DreamyBackgroundConfig, size: CGSize, rng: SeededRandom) {
        cgContext.setFillColor(UIColor.white.withAlphaComponent(0.6).cgColor)
        
        for _ in 0..<config.particleCount {
            let particleSize = CGFloat(1 + rng.nextFloat() * 3)
            let x = CGFloat(rng.nextFloat()) * size.width
            let y = CGFloat(rng.nextFloat()) * size.height
            
            let rect = CGRect(x: x, y: y, width: particleSize, height: particleSize)
            cgContext.fillEllipse(in: rect)
        }
    }
    
    private static func drawWave(cgContext: CGContext, config: DreamyBackgroundConfig, size: CGSize, rng: SeededRandom) {
        let path = CGMutablePath()
        let waveHeight = size.height * 0.1
        let frequency = config.curveComplexity
        let centerY = size.height / 2
        
        path.move(to: CGPoint(x: 0, y: centerY))
        
        for x in stride(from: 0, through: size.width, by: 5) {
            // 표현식을 단계별로 분해
            let xFloat = Float(x)
            let angle = xFloat * frequency * 0.01
            let sinValue = sin(angle)
            let waveOffset = sinValue * Float(waveHeight)
            let yFloat = Float(centerY) + waveOffset
            let y = CGFloat(yFloat)
            
            path.addLine(to: CGPoint(x: CGFloat(x), y: y))
        }
        
        cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.2).cgColor)
        cgContext.setLineWidth(2)
        cgContext.addPath(path)
        cgContext.strokePath()
    }
}

// MARK: - 시드 기반 랜덤 생성기
class SeededRandom {
    private var seed: UInt32
    
    init(seed: String) {
        // First apply bitwise AND to ensure positive value, then convert to UInt32
        let positiveHash = seed.hashValue & 0x7FFFFFFF
        self.seed = UInt32(positiveHash)
    }
    
    func nextFloat() -> Float {
        seed = (seed &* 1103515245 &+ 12345) & 0x7FFFFFFF
        return Float(seed) / Float(0x7FFFFFFF)
    }
    
    func nextInt(max: Int) -> Int {
        return Int(nextFloat() * Float(max))
    }
}

// MARK: - 사용 예시
class ViewController: UIViewController {
    private var backgroundView: DreamyBackgroundView?
    private var isAnimating = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        // 제어 버튼들
        let generateButton = UIButton(type: .system)
        generateButton.setTitle("새 배경 생성", for: .normal)
        generateButton.addTarget(self, action: #selector(generateNewBackground), for: .touchUpInside)
        
        let toggleButton = UIButton(type: .system)
        toggleButton.setTitle("애니메이션 토글", for: .normal)
        toggleButton.addTarget(self, action: #selector(toggleAnimation), for: .touchUpInside)
        
        let saveButton = UIButton(type: .system)
        saveButton.setTitle("이미지로 저장", for: .normal)
        saveButton.addTarget(self, action: #selector(saveAsImage), for: .touchUpInside)
        
        // 스택뷰로 버튼들 정리
        let stackView = UIStackView(arrangedSubviews: [generateButton, toggleButton, saveButton])
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 10
        
        view.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stackView.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        // 초기 배경 생성
        generateNewBackground()
    }
    
    @objc private func generateNewBackground() {
        backgroundView?.removeFromSuperview()
        
        let config = DreamyBackgroundConfig(
            seed: UUID().uuidString,
            colorScheme: DreamyBackgroundConfig.ColorScheme.allCases.randomElement()!,
            particleCount: Int.random(in: 20...50),
            curveComplexity: Float.random(in: 0.5...2.0),
            animationSpeed: Float.random(in: 0.3...1.0),
            blurRadius: Float.random(in: 10...30)
        )
        
        backgroundView = DreamyBackgroundView(config: config)
        view.insertSubview(backgroundView!, at: 0)
        
        backgroundView!.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView!.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView!.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView!.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView!.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        if isAnimating {
            backgroundView?.startAnimation()
        }
    }
    
    @objc private func toggleAnimation() {
        if isAnimating {
            backgroundView?.stopAnimation()
        } else {
            backgroundView?.startAnimation()
        }
        isAnimating.toggle()
    }
    
    @objc private func saveAsImage() {
        guard let currentBG = backgroundView else { return }
        
        let config = DreamyBackgroundConfig(
            seed: UUID().uuidString,
            colorScheme: .oceanic,
            particleCount: 30,
            curveComplexity: 1.0,
            animationSpeed: 1.0,
            blurRadius: 20
        )
        
        let image = DreamyBackgroundGenerator.generateStaticImage(
            config: config,
            size: CGSize(width: 1080, height: 1920)
        )
        
        if let image = image {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            
            let alert = UIAlertController(title: "저장 완료", message: "이미지가 포토 라이브러리에 저장되었습니다.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "확인", style: .default))
            present(alert, animated: true)
        }
    }
}
