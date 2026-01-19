import SwiftUI
import AVFoundation

struct QRScannerView: View {
    let onCodeScanned: (String) -> Void
    let onCancel: () -> Void
    
    @State private var isFlashlightOn = false
    @State private var hasPermission = false
    @State private var showPermissionAlert = false
    @State private var scanningActive = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Camera preview
                CameraPreviewView(
                    onCodeScanned: { code in
                        guard scanningActive else { return }
                        scanningActive = false
                        onCodeScanned(code)
                    }
                )
                .ignoresSafeArea()
                
                // Overlay
                scannerOverlay
                
                // Bottom controls
                VStack {
                    Spacer()
                    bottomControls
                }
            }
            .navigationTitle("Scan QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                    .foregroundStyle(.white)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        toggleFlashlight()
                    } label: {
                        Image(systemName: isFlashlightOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.black.opacity(0.5), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                checkCameraPermission()
            }
            .alert("Camera Access Required", isPresented: $showPermissionAlert) {
                Button("Open Settings") {
                    openSettings()
                }
                Button("Cancel", role: .cancel) {
                    onCancel()
                }
            } message: {
                Text("Please enable camera access in Settings to scan QR codes.")
            }
        }
    }
    
    // MARK: - Scanner Overlay
    
    private var scannerOverlay: some View {
        ZStack {
            // Darkened area around scanner
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .mask(
                    ScannerCutoutShape()
                        .fill(style: FillStyle(eoFill: true))
                )
            
            // Scanner frame
            VStack {
                Spacer()
                    .frame(height: UIScreen.main.bounds.height * 0.25)
                
                ZStack {
                    // Corner brackets
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white, lineWidth: 3)
                        .frame(width: 280, height: 280)
                    
                    // Scanning line animation
                    ScanningLineView()
                        .frame(width: 260, height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                
                Spacer()
            }
            
            // Instructions
            VStack {
                Spacer()
                    .frame(height: UIScreen.main.bounds.height * 0.25 + 300)
                
                Text("Position the QR code within the frame")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 40)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Bottom Controls
    
    private var bottomControls: some View {
        VStack(spacing: 16) {
            // Tip
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.yellow)
                
                Text("Make sure the QR code is well-lit and in focus")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.black.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.bottom, 60)
    }
    
    // MARK: - Helpers
    
    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            hasPermission = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    hasPermission = granted
                    if !granted {
                        showPermissionAlert = true
                    }
                }
            }
        case .denied, .restricted:
            showPermissionAlert = true
        @unknown default:
            showPermissionAlert = true
        }
    }
    
    private func toggleFlashlight() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = isFlashlightOn ? .off : .on
            device.unlockForConfiguration()
            isFlashlightOn.toggle()
        } catch {
            print("Flashlight error: \(error)")
        }
    }
    
    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Scanner Cutout Shape

struct ScannerCutoutShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect)
        
        let cutoutSize: CGFloat = 280
        let cutoutX = (rect.width - cutoutSize) / 2
        let cutoutY = rect.height * 0.25
        
        let cutoutRect = CGRect(x: cutoutX, y: cutoutY, width: cutoutSize, height: cutoutSize)
        path.addRoundedRect(in: cutoutRect, cornerSize: CGSize(width: 24, height: 24))
        
        return path
    }
}

// MARK: - Scanning Line Animation

struct ScanningLineView: View {
    @State private var offset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, .green.opacity(0.8), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 2)
                .offset(y: offset)
                .onAppear {
                    withAnimation(.linear(duration: 2).repeatForever(autoreverses: true)) {
                        offset = geo.size.height
                    }
                }
        }
    }
}

// MARK: - Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let onCodeScanned: (String) -> Void
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.onCodeScanned = onCodeScanned
        return view
    }
    
    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {}
}

class CameraPreviewUIView: UIView {
    var onCodeScanned: ((String) -> Void)?
    
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCamera()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCamera()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
    
    private func setupCamera() {
        let session = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            
            if session.canAddInput(videoInput) {
                session.addInput(videoInput)
            }
            
            let metadataOutput = AVCaptureMetadataOutput()
            
            if session.canAddOutput(metadataOutput) {
                session.addOutput(metadataOutput)
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.qr]
            }
            
            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.frame = bounds
            previewLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(previewLayer)
            
            self.previewLayer = previewLayer
            self.captureSession = session
            
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
            }
        } catch {
            print("Camera setup error: \(error)")
        }
    }
    
    deinit {
        captureSession?.stopRunning()
    }
}

extension CameraPreviewUIView: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              metadataObject.type == .qr,
              let stringValue = metadataObject.stringValue else {
            return
        }
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        captureSession?.stopRunning()
        onCodeScanned?(stringValue)
    }
}

#Preview {
    QRScannerView(
        onCodeScanned: { code in
            print("Scanned: \(code)")
        },
        onCancel: {
            print("Cancelled")
        }
    )
}

