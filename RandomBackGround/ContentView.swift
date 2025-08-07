import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var backgroundManager = BackgroundManager()
    @State private var showingControls = true
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var seedText = "Beautiful App"
    
    var body: some View {
        ZStack {
            // 배경
            DreamyBackgroundSwiftUIView(config: backgroundManager.currentConfig)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingControls.toggle()
                    }
                }
            
            // 컨트롤 패널
            if showingControls {
                controlPanel
            }
        }
        .alert("알림", isPresented: $showingAlert) {
            Button("확인") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var controlPanel: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 16) {
                // 시드 입력
                seedInputSection
                
                // 색상 스키마 선택
                colorSchemeSection
                
                // 설정 슬라이더들
                settingsSection
                
                // 액션 버튼들
                actionButtonsSection
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .shadow(radius: 10)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
    
    private var seedInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "textformat.abc")
                    .foregroundColor(.white.opacity(0.8))
                Text("시드 텍스트")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            TextField("제목을 입력하세요", text: $seedText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    backgroundManager.updateSeed(seedText)
                }
        }
    }
    
    private var colorSchemeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "paintpalette")
                    .foregroundColor(.white.opacity(0.8))
                Text("색상 테마")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(DreamyBackgroundConfig.ColorScheme.allCases, id: \.self) { scheme in
                        colorSchemeButton(for: scheme)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    private func colorSchemeButton(for scheme: DreamyBackgroundConfig.ColorScheme) -> some View {
        Button {
            backgroundManager.updateColorScheme(scheme)
        } label: {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color(scheme.colors[index]))
                        .frame(width: 12, height: 12)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(backgroundManager.currentConfig.colorScheme == scheme ?
                          Color.white.opacity(0.3) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    private var settingsSection: some View {
        VStack(spacing: 12) {
            particleCountSlider
            curveComplexitySlider
            animationSpeedSlider
            blurRadiusSlider
        }
    }
    
    private var particleCountSlider: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 16)
                Text("파티클 수")
                    .font(.subheadline)
                    .foregroundColor(.white)
                Spacer()
                Text("\(Int(backgroundManager.particleCount))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Slider(value: $backgroundManager.particleCount, in: 10...80, step: 1)
                .accentColor(.white)
        }
    }
    
    private var curveComplexitySlider: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "waveform.path")
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 16)
                Text("곡선 복잡도")
                    .font(.subheadline)
                    .foregroundColor(.white)
                Spacer()
                Text(String(format: "%.1f", backgroundManager.curveComplexity))
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Slider(value: $backgroundManager.curveComplexity, in: 0.5...3.0, step: 0.1)
                .accentColor(.white)
        }
    }
    
    private var animationSpeedSlider: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "speedometer")
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 16)
                Text("애니메이션 속도")
                    .font(.subheadline)
                    .foregroundColor(.white)
                Spacer()
                Text(String(format: "%.1f", backgroundManager.animationSpeed))
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Slider(value: $backgroundManager.animationSpeed, in: 0.1...2.0, step: 0.1)
                .accentColor(.white)
        }
    }
    
    private var blurRadiusSlider: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "drop.fill")
                    .foregroundColor(.white.opacity(0.8))
                    .frame(width: 16)
                Text("블러 강도")
                    .font(.subheadline)
                    .foregroundColor(.white)
                Spacer()
                Text("\(Int(backgroundManager.blurRadius))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Slider(value: $backgroundManager.blurRadius, in: 5...50, step: 1)
                .accentColor(.white)
        }
    }
    
    private var actionButtonsSection: some View {
        HStack(spacing: 12) {
            actionButton(
                title: "랜덤 생성",
                icon: "shuffle",
                action: backgroundManager.generateRandom
            )
            
            actionButton(
                title: backgroundManager.isAnimating ? "정지" : "애니메이션",
                icon: backgroundManager.isAnimating ? "pause.fill" : "play.fill",
                action: backgroundManager.toggleAnimation
            )
            
            actionButton(
                title: "저장",
                icon: "square.and.arrow.down",
                action: saveImage
            )
        }
    }
    
    private func actionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func saveImage() {
        let image = DreamyBackgroundGenerator.generateStaticImage(
            config: backgroundManager.currentConfig,
            size: CGSize(width: 1080, height: 1920)
        )
        
        if let image = image {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            alertMessage = "이미지가 포토 라이브러리에 저장되었습니다."
        } else {
            alertMessage = "이미지 저장에 실패했습니다."
        }
        showingAlert = true
    }
}

// MARK: - SwiftUI 배경 뷰
// MARK: - SwiftUI 배경 뷰
// MARK: - SwiftUI 배경 뷰
struct DreamyBackgroundSwiftUIView: UIViewRepresentable {
    let config: DreamyBackgroundConfig
    @State private var currentView: DreamyBackgroundView?
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        
        // DreamyBackgroundView 생성
        let backgroundView = DreamyBackgroundView(config: config)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(backgroundView)
        
        // 블러 효과 추가
        if config.blurRadius > 0 {
            let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
            let blurView = UIVisualEffectView(effect: blurEffect)
            blurView.alpha = CGFloat(config.blurRadius) / 50.0
            blurView.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview(blurView)
            
            NSLayoutConstraint.activate([
                blurView.topAnchor.constraint(equalTo: containerView.topAnchor),
                blurView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                blurView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
                blurView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
            ])
        }
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: containerView.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        backgroundView.startAnimation()
        
        // Context에 뷰 저장
        context.coordinator.backgroundView = backgroundView
        
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // 배경 뷰 업데이트
        if let backgroundView = context.coordinator.backgroundView {
            backgroundView.updateConfig(config)
        }
        
        // 블러 효과 업데이트
        uiView.subviews.forEach { subview in
            if let blurView = subview as? UIVisualEffectView {
                blurView.removeFromSuperview()
            }
        }
        
        if config.blurRadius > 0 {
            let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
            let blurView = UIVisualEffectView(effect: blurEffect)
            blurView.alpha = CGFloat(config.blurRadius) / 50.0
            blurView.translatesAutoresizingMaskIntoConstraints = false
            uiView.addSubview(blurView)
            
            NSLayoutConstraint.activate([
                blurView.topAnchor.constraint(equalTo: uiView.topAnchor),
                blurView.leadingAnchor.constraint(equalTo: uiView.leadingAnchor),
                blurView.trailingAnchor.constraint(equalTo: uiView.trailingAnchor),
                blurView.bottomAnchor.constraint(equalTo: uiView.bottomAnchor)
            ])
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var backgroundView: DreamyBackgroundView?
    }
}

// MARK: - 배경 관리자
class BackgroundManager: ObservableObject {
    // 개별 설정 프로퍼티들
    @Published var particleCount: Double
    @Published var curveComplexity: Double
    @Published var animationSpeed: Double
    @Published var blurRadius: Double
    
    @Published var currentConfig: DreamyBackgroundConfig
    @Published var isAnimating: Bool = true
    
    private var currentSeed: String
    private var currentColorScheme: DreamyBackgroundConfig.ColorScheme
    
    init() {
        // 먼저 모든 기본값을 설정
        let seed = "Beautiful App"
        let scheme = DreamyBackgroundConfig.ColorScheme.oceanic
        let particles = 30.0
        let complexity = 1.0
        let speed = 1.0
        let blur = 20.0
        
        // 저장 프로퍼티를 초기화하기 전에 config 생성
        let config = DreamyBackgroundConfig(
            seed: seed,
            colorScheme: scheme,
            particleCount: Int(particles),
            curveComplexity: Float(complexity),
            animationSpeed: Float(speed),
            blurRadius: Float(blur)
        )
        
        // 모든 저장 프로퍼티 초기화
        self.currentSeed = seed
        self.currentColorScheme = scheme
        self.particleCount = particles
        self.curveComplexity = complexity
        self.animationSpeed = speed
        self.blurRadius = blur
        self.currentConfig = config
        
        // 모든 프로퍼티가 초기화된 후 observer 추가
        setupObservers()
    }
    
    private func setupObservers() {
        // 프로퍼티 변경을 감시하는 subscriber 설정
        $particleCount.sink { [weak self] _ in
            self?.updateConfig()
        }.store(in: &cancellables)
        
        $curveComplexity.sink { [weak self] _ in
            self?.updateConfig()
        }.store(in: &cancellables)
        
        $animationSpeed.sink { [weak self] _ in
            self?.updateConfig()
        }.store(in: &cancellables)
        
        $blurRadius.sink { [weak self] _ in
            self?.updateConfig()
        }.store(in: &cancellables)
    }
    
    // Combine 구독을 저장할 저장소
    private var cancellables = Set<AnyCancellable>()
    
    func updateSeed(_ seed: String) {
        currentSeed = seed
        updateConfig()
    }
    
    func updateColorScheme(_ scheme: DreamyBackgroundConfig.ColorScheme) {
        currentColorScheme = scheme
        updateConfig()
    }
    
    func generateRandom() {
        currentSeed = UUID().uuidString
        currentColorScheme = DreamyBackgroundConfig.ColorScheme.allCases.randomElement() ?? .oceanic
        particleCount = Double.random(in: 20...60)
        curveComplexity = Double.random(in: 0.5...2.5)
        animationSpeed = Double.random(in: 0.3...1.5)
        blurRadius = Double.random(in: 10...40)
        updateConfig()
    }
    
    func toggleAnimation() {
        isAnimating.toggle()
    }
    
    private func updateConfig() {
        currentConfig = DreamyBackgroundConfig(
            seed: currentSeed,
            colorScheme: currentColorScheme,
            particleCount: Int(particleCount),
            curveComplexity: Float(curveComplexity),
            animationSpeed: Float(animationSpeed),
            blurRadius: Float(blurRadius)
        )
    }
}



// MARK: - ColorScheme extension
extension DreamyBackgroundConfig.ColorScheme {
    // Implementation is already provided in the enum definition
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
