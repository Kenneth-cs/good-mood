//
//  VisualizationTabView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 可视化图形Tab视图 - 包含4种趣味图形展示
struct VisualizationTabView: View {
    @State private var selectedVisualization = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部标题
                Text("心情图谱")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                    .padding(.bottom, 8)
                
                // 可视化内容区域
                TabView(selection: $selectedVisualization) {
                    // Tab 1: 心情花园
                    MoodGardenView()
                        .tag(0)
                    
                    // Tab 2: 情绪彩虹
                    RainbowView()
                        .tag(1)
                    
                    // Tab 3: 心情星空
                    StarSkyView()
                        .tag(2)
                    
                    // Tab 4: 情绪波浪
                    WaveLineView()
                        .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                
                // 底部切换栏
                HStack(spacing: 32) {
                    VisualizationTabButton(
                        icon: "🌸",
                        title: "花园",
                        isSelected: selectedVisualization == 0,
                        action: { selectedVisualization = 0 }
                    )
                    
                    VisualizationTabButton(
                        icon: "🌈",
                        title: "彩虹",
                        isSelected: selectedVisualization == 1,
                        action: { selectedVisualization = 1 }
                    )
                    
                    VisualizationTabButton(
                        icon: "⭐",
                        title: "星空",
                        isSelected: selectedVisualization == 2,
                        action: { selectedVisualization = 2 }
                    )
                    
                    VisualizationTabButton(
                        icon: "📈",
                        title: "波浪",
                        isSelected: selectedVisualization == 3,
                        action: { selectedVisualization = 3 }
                    )
                }
                .padding(.vertical, 16)
                .background(Color(.systemBackground))
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// 可视化切换按钮
struct VisualizationTabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticHelper.selection()
            action()
        }) {
            VStack(spacing: 4) {
                Text(icon)
                    .font(.title2)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .foregroundColor(isSelected ? .blue : .secondary)
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}

#Preview {
    VisualizationTabView()
        .environmentObject(DataService.shared)
}

