//
//  MoodSelectorView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情选择器视图
struct MoodSelectorView: View {
    @Binding var selectedMood: MoodLevel?
    let onSelect: (MoodLevel) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                ForEach(MoodLevel.allCases) { mood in
                    MoodButton(
                        mood: mood,
                        isSelected: selectedMood == mood,
                        action: {
                            HapticHelper.impact(.medium)
                            selectedMood = mood
                            onSelect(mood)
                        }
                    )
                }
            }
        }
        .padding()
    }
}

/// 单个心情按钮
struct MoodButton: View {
    let mood: MoodLevel
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 8) {
            // 表情圆圈
            ZStack {
                Circle()
                    .fill(mood.color.opacity(isSelected ? 0.3 : 0.1))
                    .frame(width: 60, height: 60)
                
                Text(mood.emoji)
                    .font(.system(size: 32))
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
            
            // 文字标签
            Text(mood.title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? mood.color : .secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isPressed = true
            action()
            
            // 动画复位
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }
    }
}

#Preview {
    MoodSelectorView(
        selectedMood: .constant(.good),
        onSelect: { mood in
            print("Selected: \(mood.title)")
        }
    )
}

