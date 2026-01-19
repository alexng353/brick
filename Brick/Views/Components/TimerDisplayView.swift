import SwiftUI

struct TimerDisplayView: View {
    let remainingTime: TimeInterval
    let style: TimerStyle
    
    enum TimerStyle {
        case large
        case medium
        case compact
    }
    
    private var hours: Int {
        Int(remainingTime) / 3600
    }
    
    private var minutes: Int {
        (Int(remainingTime) % 3600) / 60
    }
    
    private var seconds: Int {
        Int(remainingTime) % 60
    }
    
    var body: some View {
        switch style {
        case .large:
            largeTimer
        case .medium:
            mediumTimer
        case .compact:
            compactTimer
        }
    }
    
    private var largeTimer: some View {
        HStack(spacing: 8) {
            if hours > 0 {
                timerUnit(value: hours, label: "HR")
                timerSeparator
            }
            timerUnit(value: minutes, label: "MIN")
            timerSeparator
            timerUnit(value: seconds, label: "SEC")
        }
    }
    
    private var mediumTimer: some View {
        Text(formattedTime)
            .font(.system(size: 48, weight: .thin, design: .monospaced))
            .foregroundStyle(.white)
            .monospacedDigit()
    }
    
    private var compactTimer: some View {
        Text(formattedTime)
            .font(.system(size: 16, weight: .medium, design: .monospaced))
            .foregroundStyle(.white.opacity(0.8))
            .monospacedDigit()
    }
    
    private var formattedTime: String {
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func timerUnit(value: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text(String(format: "%02d", value))
                .font(.system(size: 56, weight: .ultraLight, design: .monospaced))
                .foregroundStyle(.white)
                .monospacedDigit()
            
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
                .tracking(2)
        }
    }
    
    private var timerSeparator: some View {
        Text(":")
            .font(.system(size: 40, weight: .ultraLight))
            .foregroundStyle(.white.opacity(0.3))
            .offset(y: -10)
    }
}

#Preview {
    ZStack {
        Color.black
        VStack(spacing: 40) {
            TimerDisplayView(remainingTime: 7265, style: .large)
            TimerDisplayView(remainingTime: 7265, style: .medium)
            TimerDisplayView(remainingTime: 7265, style: .compact)
        }
    }
}

