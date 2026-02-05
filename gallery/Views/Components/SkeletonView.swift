//
//  SkeletonView.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import SwiftUI

/// A view modifier that applies a shimmering skeleton loading effect
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .clear,
                            Color.white.opacity(0.4),
                            .clear
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: -geometry.size.width + (geometry.size.width * 2 * phase))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

/// A single skeleton cell that mimics the photo thumbnail layout
struct SkeletonCell: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray5))
            .aspectRatio(1, contentMode: .fit)
            .shimmer()
    }
}

/// A skeleton grid that mimics the final gallery layout during loading
struct SkeletonGridView: View {
    let columns: GridColumns
    private let skeletonCount = 12

    var body: some View {
        LazyVGrid(columns: columns.gridItems, spacing: 8) {
            ForEach(0..<skeletonCount, id: \.self) { _ in
                SkeletonCell()
            }
        }
        .padding(.horizontal)
    }
}

/// A skeleton view for the detail screen
struct SkeletonDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            // Image placeholder
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray5))
                .aspectRatio(4/3, contentMode: .fit)
                .shimmer()

            // Author name placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray5))
                .frame(height: 24)
                .frame(maxWidth: 200)
                .shimmer()

            // Description placeholder
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.systemGray5))
                    .frame(height: 16)
                    .shimmer()

                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.systemGray5))
                    .frame(height: 16)
                    .frame(maxWidth: .infinity)
                    .padding(.trailing, 60)
                    .shimmer()
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .padding()
    }
}

#Preview("Skeleton Grid - 2 Columns") {
    SkeletonGridView(columns: .two)
}

#Preview("Skeleton Grid - 4 Columns") {
    SkeletonGridView(columns: .four)
}

#Preview("Skeleton Detail") {
    SkeletonDetailView()
}
