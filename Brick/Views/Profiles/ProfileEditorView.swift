import SwiftUI
import FamilyControls

struct ProfileEditorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    
    let profile: BlockingProfile?
    
    @State private var name: String = ""
    @State private var selectedIcon: String = "app.badge.fill"
    @State private var selectedColor: String = "#FF6B6B"
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showingAppPicker = false
    
    private var isEditing: Bool { profile != nil }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        (!activitySelection.applicationTokens.isEmpty || !activitySelection.categoryTokens.isEmpty)
    }
    
    private var appCount: Int {
        activitySelection.applicationTokens.count + activitySelection.categoryTokens.count
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.1)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Preview
                        profilePreview
                        
                        // Name input
                        nameSection
                        
                        // Icon selection
                        iconSection
                        
                        // Color selection
                        colorSection
                        
                        // App selection
                        appSelectionSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                }
            }
            .navigationTitle(isEditing ? "Edit Profile" : "New Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(isValid ? .blue : .gray)
                    .disabled(!isValid)
                }
            }
            .toolbarBackground(Color(red: 0.05, green: 0.05, blue: 0.1), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showingAppPicker) {
                NavigationStack {
                    FamilyActivityPicker(selection: $activitySelection)
                        .navigationTitle("Select Apps")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") {
                                    showingAppPicker = false
                                }
                                .fontWeight(.semibold)
                            }
                        }
                }
            }
            .onAppear {
                if let profile = profile {
                    name = profile.name
                    selectedIcon = profile.iconName
                    selectedColor = profile.colorHex
                    activitySelection = profile.activitySelection
                }
            }
        }
    }
    
    // MARK: - Profile Preview
    
    private var profilePreview: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(hex: selectedColor).opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: selectedIcon)
                    .font(.system(size: 36))
                    .foregroundStyle(Color(hex: selectedColor))
            }
            
            Text(name.isEmpty ? "Profile Name" : name)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(name.isEmpty ? .white.opacity(0.3) : .white)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Name Section
    
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("NAME")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(1)
            
            TextField("", text: $name, prompt: Text("Enter profile name").foregroundColor(.white.opacity(0.3)))
                .font(.system(size: 17))
                .foregroundStyle(.white)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
    
    // MARK: - Icon Section
    
    private var iconSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ICON")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(1)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
                ForEach(BlockingProfile.availableIcons, id: \.self) { icon in
                    Button {
                        selectedIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 20))
                            .foregroundStyle(selectedIcon == icon ? Color(hex: selectedColor) : .white.opacity(0.5))
                            .frame(width: 40, height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedIcon == icon ? Color(hex: selectedColor).opacity(0.2) : Color.white.opacity(0.05))
                            )
                    }
                }
            }
        }
    }
    
    // MARK: - Color Section
    
    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("COLOR")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(1)
            
            HStack(spacing: 12) {
                ForEach(BlockingProfile.availableColors, id: \.self) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        Circle()
                            .fill(Color(hex: color))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                            )
                    }
                }
            }
        }
    }
    
    // MARK: - App Selection Section
    
    private var appSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("APPS TO BLOCK")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
                    .tracking(1)
                
                Spacer()
                
                if appCount > 0 {
                    Text("\(appCount) selected")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(hex: selectedColor))
                }
            }
            
            Button {
                showingAppPicker = true
            } label: {
                HStack {
                    Image(systemName: "app.badge.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color(hex: selectedColor))
                    
                    Text(appCount > 0 ? "Tap to modify apps" : "Tap to select apps")
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.6))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.3))
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            }
            
            Text("Note: Settings and Brick app cannot be blocked.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.4))
        }
    }
    
    // MARK: - Save
    
    private func saveProfile() {
        var newProfile = profile ?? BlockingProfile(name: name)
        newProfile.name = name.trimmingCharacters(in: .whitespaces)
        newProfile.iconName = selectedIcon
        newProfile.colorHex = selectedColor
        newProfile.activitySelection = activitySelection
        
        if isEditing {
            appState.updateProfile(newProfile)
        } else {
            appState.addProfile(newProfile)
        }
        
        dismiss()
    }
}

#Preview {
    ProfileEditorView(profile: nil)
        .environmentObject(AppState.shared)
}

