//
//  ContentView.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import SwiftUI

/// Main content view with NavigationStack and gallery grid
struct ContentView: View {
    @StateObject private var viewModel = GalleryViewModel()

    var body: some View {
        NavigationStack {
            GalleryGridView(viewModel: viewModel)
                .navigationTitle("Gallery")
                .navigationDestination(for: Photo.self) { photo in
                    PhotoDetailView(photo: photo)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        gridToggleButton
                    }
                }
                .overlay {
                    errorOverlay
                }
        }
        .task {
            await viewModel.loadPhotos()
        }
    }

    // MARK: - Grid Toggle Button

    private var gridToggleButton: some View {
        Button {
            viewModel.toggleGridColumns()
        } label: {
            Image(systemName: viewModel.gridColumns.iconName)
                .font(.title3)
                .fontWeight(.medium)
                .symbolRenderingMode(.hierarchical)
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel("Toggle grid columns")
        .accessibilityHint("Currently showing \(viewModel.gridColumns.rawValue) columns")
    }

    // MARK: - Error Overlay

    @ViewBuilder
    private var errorOverlay: some View {
        if let errorMessage = viewModel.errorMessage, viewModel.photos.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)

                Text("Unable to Load Photos")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Button {
                    Task {
                        await viewModel.loadPhotos()
                    }
                } label: {
                    Label("Try Again", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(.tint)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
        }
    }
}

#Preview {
    ContentView()
}
