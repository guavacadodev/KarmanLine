//
//  ContentView.swift
//  KarmanLine
//
//  Created by Jake Woodall on 12/16/25.
//

import SwiftUI
import Combine

// MARK: - User Model
struct User: Identifiable {
    let id: UUID
    let firstName: String
    let lastName: String
    let email: String
    let avatar: String
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
}

// MARK: - User Data Manager
class UserDataManager: ObservableObject {
    @Published var currentUser: User
    
    static let shared = UserDataManager()
    
    let dummyUsers: [User] = [
        User(id: UUID(), firstName: "Alex", lastName: "Johnson", email: "alex.johnson@example.com", avatar: "👤"),
        User(id: UUID(), firstName: "Sarah", lastName: "Chen", email: "sarah.chen@example.com", avatar: "👩"),
        User(id: UUID(), firstName: "Michael", lastName: "Rodriguez", email: "michael.r@example.com", avatar: "👨"),
        User(id: UUID(), firstName: "Emma", lastName: "Williams", email: "emma.w@example.com", avatar: "👧"),
        User(id: UUID(), firstName: "David", lastName: "Brown", email: "david.brown@example.com", avatar: "🧑"),
        User(id: UUID(), firstName: "Olivia", lastName: "Davis", email: "olivia.davis@example.com", avatar: "👱‍♀️")
    ]
    
    private init() {
        // Set the first user as the current user by default
        self.currentUser = dummyUsers[0]
    }
    
    func setCurrentUser(_ user: User) {
        currentUser = user
    }
}

struct ContentView: View {
    var body: some View {
        InfiniteCanvasView()
    }
}

struct InfiniteCanvasView: View {
    @StateObject private var userManager = UserDataManager.shared
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var dragAmount: CGSize = .zero
    @State private var isFittedToScreen: Bool = false
    
    // Scale factor: when fitted to screen, grid is 1/3 the size, so content should scale by 1/3
    private var contentScale: CGFloat {
        isFittedToScreen ? 1.0 / 3.0 : 1.0
    }
    
    // Function to animate to the cards position
    private func navigateToCards(geometry: GeometryProxy) {
        // Cards are at offset.width + geometry.size.width * 1.2
        // To center them, we need offset.width = -geometry.size.width * 1.2
        let targetOffset = CGSize(
            width: -geometry.size.width * 1.2,
            height: 0 // Reset vertical offset when navigating
        )
        
        if isFittedToScreen {
            // If zoomed out, first zoom in, then navigate to cards
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isFittedToScreen = false
                offset = .zero
                lastOffset = .zero
            }
            
            // After zoom animation, navigate to cards
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    offset = targetOffset
                    lastOffset = targetOffset
                }
            }
        } else {
            // Already zoomed in, just navigate to cards
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                offset = targetOffset
                lastOffset = targetOffset
            }
        }
    }
    
    // Function to animate to the left side (My AI) position
    private func navigateToBrainstorm(geometry: GeometryProxy) {
        // Left side shapes are at offset.width - geometry.size.width * 1.2
        // To center them, we need offset.width = geometry.size.width * 1.2
        let targetOffset = CGSize(
            width: geometry.size.width * 1.2,
            height: 0 // Reset vertical offset when navigating
        )
        
        if isFittedToScreen {
            // If zoomed out, first zoom in, then navigate to left side
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isFittedToScreen = false
                offset = .zero
                lastOffset = .zero
            }
            
            // After zoom animation, navigate to left side
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    offset = targetOffset
                    lastOffset = targetOffset
                }
            }
        } else {
            // Already zoomed in, just navigate to left side
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                offset = targetOffset
                lastOffset = targetOffset
            }
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background grid pattern to show infinite space
                // Grid is always 3x size, scaled proportionally with content
                GridBackgroundView()
                    .frame(
                        width: geometry.size.width * 3,
                        height: geometry.size.height * 3
                    )
                    .offset(x: offset.width, y: offset.height)
                
                // Content area - various UI elements scattered across the canvas
                
                // Center area
                VStack {
                    Text("Welcome Back, \(userManager.currentUser.firstName)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Drag anywhere to explore")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 20) {
                        Button(action: {
                            navigateToBrainstorm(geometry: geometry)
                        }) {
                            CanvasItem(emoji: "🤖", text: "My AI")
                        }
                        .buttonStyle(.plain)
                        CanvasItem(emoji: "🎯", text: "Goal")
                        Button(action: {
                            navigateToCards(geometry: geometry)
                        }) {
                            CanvasItem(emoji: "👥", text: "Friends")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 40)
                }
                .offset(x: offset.width, y: offset.height)
                
                // Top-left area
                VStack(alignment: .leading, spacing: 12) {
                    Text("Brainstorm")
                        .font(.title2)
                        .fontWeight(.semibold)
                    CanvasItem(emoji: "📝", text: "Note")
                    CanvasItem(emoji: "🔗", text: "Link")
                }
                .offset(x: offset.width - geometry.size.width * 0.8, y: offset.height - geometry.size.height * 0.6)
                
                // Top-right area
                VStack(alignment: .trailing, spacing: 12) {
                    Text("Features")
                        .font(.title2)
                        .fontWeight(.semibold)
                    CanvasItem(emoji: "⭐", text: "Star")
                    CanvasItem(emoji: "🎨", text: "Design")
                }
                .offset(x: offset.width + geometry.size.width * 0.8, y: offset.height - geometry.size.height * 0.6)
                
                // Bottom-left area
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tasks")
                        .font(.title2)
                        .fontWeight(.semibold)
                    CanvasItem(emoji: "✅", text: "Done")
                    CanvasItem(emoji: "⏳", text: "Pending")
                }
                .offset(x: offset.width - geometry.size.width * 0.8, y: offset.height + geometry.size.height * 0.6)
                
                // Bottom-right area
                VStack(alignment: .trailing, spacing: 12) {
                    Text("Ideas")
                        .font(.title2)
                        .fontWeight(.semibold)
                    CanvasItem(emoji: "💭", text: "Thought")
                    CanvasItem(emoji: "🔮", text: "Future")
                }
                .offset(x: offset.width + geometry.size.width * 0.8, y: offset.height + geometry.size.height * 0.6)
                
                // Left side - shapes
                VStack(spacing: 20) {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 80, height: 80)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.purple.opacity(0.3))
                        .frame(width: 100, height: 60)
                    
                    Text("Shapes")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .offset(x: offset.width - geometry.size.width * 1.2, y: offset.height)
                
                // Right side - cards
                VStack(spacing: 16) {
                    CardView(title: "Card 1", color: .orange)
                    CardView(title: "Card 2", color: .green)
                    CardView(title: "Card 3", color: .pink)
                }
                .offset(x: offset.width + geometry.size.width * 1.2, y: offset.height)
                
                // Top center - badges
                HStack(spacing: 12) {
                    BadgeView(text: "New", color: .red)
                    BadgeView(text: "Hot", color: .orange)
                    BadgeView(text: "Trending", color: .blue)
                }
                .offset(x: offset.width, y: offset.height - geometry.size.height * 1.2)
                
                // Bottom center - tags
                HStack(spacing: 10) {
                    TagView(text: "SwiftUI")
                    TagView(text: "iOS")
                    TagView(text: "Design")
                    TagView(text: "App")
                }
                .offset(x: offset.width, y: offset.height + geometry.size.height * 1.2)
            }
            .scaleEffect(contentScale)
            .frame(width: geometry.size.width, height: geometry.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // Only allow dragging when not fitted to screen
                        guard !isFittedToScreen else { return }
                        
                        dragAmount = CGSize(
                            width: value.translation.width,
                            height: value.translation.height
                        )
                        offset = CGSize(
                            width: lastOffset.width + dragAmount.width,
                            height: lastOffset.height + dragAmount.height
                        )
                    }
                    .onEnded { _ in
                        // Only update offset when not fitted to screen
                        guard !isFittedToScreen else { return }
                        
                        lastOffset = offset
                        dragAmount = .zero
                    }
            )
            .overlay(alignment: .topTrailing) {
                // Zoom button
                ZoomButton(isFittedToScreen: $isFittedToScreen, offset: $offset, lastOffset: $lastOffset)
                    .padding()
            }
        }
        .background(Color(.systemBackground))
    }
}

struct GridBackgroundView: View {
    let gridSize: CGFloat = 50
    
    var body: some View {
        Canvas { context, size in
            // Draw grid lines
            context.stroke(
                Path { path in
                    // Vertical lines
                    var x: CGFloat = 0
                    while x <= size.width {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        x += gridSize
                    }
                    
                    // Horizontal lines
                    var y: CGFloat = 0
                    while y <= size.height {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        y += gridSize
                    }
                },
                with: .color(.gray.opacity(0.2)),
                lineWidth: 1
            )
        }
    }
}

struct ZoomButton: View {
    @Binding var isFittedToScreen: Bool
    @Binding var offset: CGSize
    @Binding var lastOffset: CGSize
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                if isFittedToScreen {
                    // Zoom back in to infinite canvas
                    isFittedToScreen = false
                } else {
                    // Zoom out to fit grid on screen
                    isFittedToScreen = true
                    // Center the grid when zooming out
                    offset = .zero
                    lastOffset = .zero
                }
            }
        }) {
            Image(systemName: isFittedToScreen ? "plus.magnifyingglass" : "minus.magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                )
        }
        .buttonStyle(.plain)
    }
}

struct CanvasItem: View {
    let emoji: String
    let text: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 40))
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

struct CardView: View {
    let title: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            Text("Some description text here")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 120)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.5), lineWidth: 2)
                )
        )
    }
}

struct BadgeView: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(color)
            )
    }
}

struct TagView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(Color(.systemGray5))
            )
    }
}

#Preview {
    ContentView()
}
