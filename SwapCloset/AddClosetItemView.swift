//
//  AddClosetItemView.swift
//  SwapCloset
//

import SwiftUI

struct AddClosetItemView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    @State private var showingSourceChoice = false
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var title = ""
    @State private var size = ""
    @State private var condition = "Good"
    @State private var category = "Tops"
    @State private var estimatedValue = ""
    @State private var description = ""
    
    private let conditions = ["New with tags", "Like new", "Good", "Fair", "Worn"]
    private let categories = ["Tops", "Bottoms", "Outerwear", "Sneakers", "Accessories", "Denim", "Other"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Photo section
                    Button(action: { showingSourceChoice = true }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Theme.inputBackground)
                                .frame(height: 220)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Theme.border, lineWidth: 1)
                                )
                            
                            if let img = selectedImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 220)
                                    .clipped()
                                    .cornerRadius(16)
                            } else {
                                VStack(spacing: 12) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 44))
                                        .foregroundColor(Theme.accent)
                                    Text("Tap to add photo")
                                        .font(.system(size: 15))
                                        .foregroundColor(Theme.textSecondary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        TextField("e.g. Vintage Graphic Tee", text: $title)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textPrimary)
                            .padding(14)
                            .background(Theme.inputBackground)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Size")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Theme.textSecondary)
                            TextField("M", text: $size)
                                .font(.system(size: 16))
                                .foregroundColor(Theme.textPrimary)
                                .padding(14)
                                .background(Theme.inputBackground)
                                .cornerRadius(12)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Est. value ($)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Theme.textSecondary)
                            TextField("50", text: $estimatedValue)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 16))
                                .foregroundColor(Theme.textPrimary)
                                .padding(14)
                                .background(Theme.inputBackground)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Condition")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        Picker("Condition", selection: $condition) {
                            ForEach(conditions, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.textPrimary)
                    }
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        Picker("Category", selection: $category) {
                            ForEach(categories, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.textPrimary)
                    }
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (optional)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        TextField("Notes about this piece", text: $description)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textPrimary)
                            .padding(14)
                            .background(Theme.inputBackground)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                    Button(action: saveItem) {
                        Text("Add to Closet")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Theme.background)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent)
                            .cornerRadius(14)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .background(Theme.background)
            .navigationTitle("Add Piece")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accent)
                }
            }
            .confirmationDialog("Add photo", isPresented: $showingSourceChoice) {
                Button("Camera") {
                    imagePickerSource = .camera
                    showingImagePicker = true
                }
                Button("Photo Library") {
                    imagePickerSource = .photoLibrary
                    showingImagePicker = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Take a photo or choose from library")
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: imagePickerSource)
            }
        }
    }
    
    private func saveItem() {
        let value = Double(estimatedValue) ?? 0
        let item = ClosetItem(
            title: title.isEmpty ? "New piece" : title,
            brand: nil,
            size: size.isEmpty ? nil : size,
            condition: condition,
            category: category,
            estimatedValue: value,
            images: [],
            description: description.isEmpty ? nil : description,
            isAvailable: true
        )
        let imageData = selectedImage?.jpegData(compressionQuality: 0.8)
        Task {
            await appState.addClosetItemAndSync(item, imageData: imageData)
            await MainActor.run { dismiss() }
        }
    }
}

#Preview {
    AddClosetItemView()
        .environmentObject(AppState())
}
