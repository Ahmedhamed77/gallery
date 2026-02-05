//
//  GalleryGridView.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import SwiftUI

/// Main gallery grid view displaying photos in a LazyVGrid
struct GalleryGridView: View {
    @ObservedObject var viewModel: GalleryViewModel

    var body: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 8
            let horizontalPadding: CGFloat = 16
            let availableWidth = geometry.size.width - (horizontalPadding * 2)
            let columnCount = CGFloat(viewModel.gridColumns.rawValue)
            let totalSpacing = spacing * (columnCount - 1)
            let cellSize = (availableWidth - totalSpacing) / columnCount

            ScrollView {
                if viewModel.showSkeleton {
                    SkeletonGridView(columns: viewModel.gridColumns)
                        .padding(.top, 8)
                } else {
                    LazyVGrid(
                        columns: viewModel.gridColumns.gridItems,
                        spacing: spacing
                    ) {
                        ForEach(viewModel.photos) { photo in
                            NavigationLink(value: photo) {
                                PhotoThumbnailView(photo: photo, size: cellSize)
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .task {
                                await viewModel.loadMorePhotosIfNeeded(currentPhoto: photo)
                            }
                        }
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.gridColumns)

                    if viewModel.isLoading && !viewModel.photos.isEmpty {
                        loadingIndicator
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }

    private var loadingIndicator: some View {
        HStack {
            ProgressView()
                .tint(.secondary)
            Text("Loading more...")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

/// Custom button style for scale effect on press
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack {
        GalleryGridView(viewModel: GalleryViewModel())
    }
}
