import SwiftUI

struct EmergencyExitButton: View {
    let remainingExits: Int
    let action: () -> Void
    
    @State private var isPressing = false
    @State private var holdProgress: CGFloat = 0
    @State private var holdTimer: Timer?
    
    private let holdDuration: TimeInterval = 2.0
    
    var hasExitsRemaining: Bool {
        remainingExits > 0
    }
    
    var body: some View {
        Button(action: {}) {
            VStack(spacing: 8) {
                ZStack {
                    // Background circle
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 3)
                        .frame(width: 80, height: 80)
                    
                    // Progress circle
                    Circle()
                        .trim(from: 0, to: holdProgress)
                        .stroke(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                    
                    // Icon
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(hasExitsRemaining ? .orange : .gray)
                }
                
                Text("Emergency")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(hasExitsRemaining ? 0.7 : 0.3))
                
                Text("\(remainingExits) left")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .disabled(!hasExitsRemaining)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressing && hasExitsRemaining {
                        startHold()
                    }
                }
                .onEnded { _ in
                    cancelHold()
                }
        )
    }
    
    private func startHold() {
        isPressing = true
        holdProgress = 0
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // Start progress timer
        let interval: TimeInterval = 0.02
        let increment = CGFloat(interval / holdDuration)
        
        holdTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            withAnimation(.linear(duration: interval)) {
                holdProgress += increment
            }
            
            if holdProgress >= 1.0 {
                timer.invalidate()
                holdTimer = nil
                
                // Success haptic
                let successGenerator = UINotificationFeedbackGenerator()
                successGenerator.notificationOccurred(.success)
                
                // Trigger action
                action()
                
                // Reset
                withAnimation {
                    holdProgress = 0
                    isPressing = false
                }
            }
        }
    }
    
    private func cancelHold() {
        holdTimer?.invalidate()
        holdTimer = nil
        
        withAnimation(.easeOut(duration: 0.2)) {
            holdProgress = 0
            isPressing = false
        }
    }
}

#Preview {
    ZStack {
        Color.black
        VStack(spacing: 40) {
            EmergencyExitButton(remainingExits: 3) {
                print("Emergency exit triggered!")
            }
            
            EmergencyExitButton(remainingExits: 0) {
                print("This won't trigger")
            }
        }
    }
}

