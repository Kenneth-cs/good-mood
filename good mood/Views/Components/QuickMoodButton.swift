//
//  QuickMoodButton.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 快速心情按钮 - 大号表情按钮
struct QuickMoodButton: View {
    let mood: MoodLevel
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            HapticHelper.impact(.medium)
            action()
        }) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.system(size: 50))
                    .scaleEffect(isPressed ? 0.9 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                
                Text(mood.title)
                    .font(.caption)
                    .fontWeight(isSelected ? .bold : .regular)
                    .foregroundColor(isSelected ? mood.color : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? mood.color.opacity(0.15) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? mood.color : Color.clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .shadow(
                color: isSelected ? mood.color.opacity(0.3) : Color.clear,
                radius: isSelected ? 8 : 0
            )
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
    }
}

/// 浮动快速操作按钮
struct FloatingActionButton: View {
    let action: () -> Void
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack {
                Spacer()
                
                Button(action: {
                    HapticHelper.impact(.medium)
                    action()
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: Color.blue.opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .padding()
            }
        }
    }
}

/// 心情快速选择器（底部弹出）
struct QuickMoodPicker: View {
    @Binding var isPresented: Bool
    let onSelect: (MoodLevel) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // 拖动指示器
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 6)
                .padding(.top, 12)
                .padding(.bottom, 20)
            
            Text("你现在的心情如何？")
                .font(.headline)
                .padding(.bottom, 24)
            
            // 心情选择
            HStack(spacing: 12) {
                ForEach(MoodLevel.allCases) { mood in
                    Button {
                        HapticHelper.impact(.medium)
                        onSelect(mood)
                        withAnimation {
                            isPresented = false
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(mood.emoji)
                                .font(.system(size: 40))
                            
                            Text(mood.title)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: -5)
    }
}

#Preview("快速按钮") {
    QuickMoodButton(mood: .excellent, isSelected: true) {
        print("Selected")
    }
    .padding()
}

#Preview("浮动按钮") {
    ZStack {
        Color.gray.opacity(0.1).ignoresSafeArea()
        FloatingActionButton {
            print("Add")
        }
    }
}

#Preview("快速选择器") {
    QuickMoodPicker(isPresented: .constant(true)) { mood in
        print("Selected: \(mood.title)")
    }
}

