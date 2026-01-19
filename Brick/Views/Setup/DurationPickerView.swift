import SwiftUI

struct DurationPickerView: View {
    @Binding var selectedPreset: BrickSession.DurationPreset
    @Binding var customDuration: TimeInterval
    
    @State private var showCustomPicker = false
    
    private let presets: [BrickSession.DurationPreset] = [
        .fifteenMinutes,
        .thirtyMinutes,
        .oneHour,
        .twoHours,
        .fourHours,
        .eightHours,
        .twelveHours,
        .twentyFourHours
    ]
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(presets) { preset in
                    presetButton(preset)
                }
            }
            
            // Custom button
            Button {
                showCustomPicker = true
            } label: {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 14))
                    Text("Custom")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(selectedPreset == .custom ? .white : .white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(selectedPreset == .custom 
                              ? Color.blue.opacity(0.6) 
                              : Color.white.opacity(0.08))
                )
            }
        }
        .sheet(isPresented: $showCustomPicker) {
            CustomDurationPicker(
                duration: $customDuration,
                onSave: {
                    selectedPreset = .custom
                    showCustomPicker = false
                }
            )
            .presentationDetents([.height(350)])
        }
    }
    
    private func presetButton(_ preset: BrickSession.DurationPreset) -> some View {
        Button {
            selectedPreset = preset
        } label: {
            Text(preset.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(selectedPreset == preset ? .white : .white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(selectedPreset == preset 
                              ? Color.blue.opacity(0.6) 
                              : Color.white.opacity(0.08))
                )
        }
    }
}

// MARK: - Custom Duration Picker

struct CustomDurationPicker: View {
    @Binding var duration: TimeInterval
    let onSave: () -> Void
    
    @State private var hours: Int = 1
    @State private var minutes: Int = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.08, green: 0.08, blue: 0.12)
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Text("Set Custom Duration")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                    
                    HStack(spacing: 0) {
                        // Hours picker
                        VStack(spacing: 4) {
                            Picker("Hours", selection: $hours) {
                                ForEach(0..<25) { h in
                                    Text("\(h)")
                                        .tag(h)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 80)
                            
                            Text("hours")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        
                        // Minutes picker
                        VStack(spacing: 4) {
                            Picker("Minutes", selection: $minutes) {
                                ForEach(0..<60) { m in
                                    Text("\(m)")
                                        .tag(m)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 80)
                            
                            Text("minutes")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }
                    .frame(height: 150)
                    
                    Text("Maximum: 24 hours")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.4))
                    
                    Button {
                        // Cap at 24 hours
                        let totalSeconds = min(TimeInterval(hours * 3600 + minutes * 60), BrickSession.maxDuration)
                        duration = max(totalSeconds, 60) // Minimum 1 minute
                        onSave()
                    } label: {
                        Text("Set Duration")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 24)
                }
                .padding()
            }
        }
        .onAppear {
            hours = Int(duration) / 3600
            minutes = (Int(duration) % 3600) / 60
        }
    }
}

#Preview {
    DurationPickerView(
        selectedPreset: .constant(.oneHour),
        customDuration: .constant(3600)
    )
    .padding()
    .background(Color.black)
}

