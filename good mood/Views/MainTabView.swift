//
//  MainTabView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 主Tab导航视图
struct MainTabView: View {
    @StateObject private var dataService = DataService.shared
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: 今日记录
            TodayView()
                .tabItem {
                    Label("今日", systemImage: "house.fill")
                }
                .tag(0)
            
            // Tab 2: 心情图谱
            VisualizationTabView()
                .tabItem {
                    Label("图谱", systemImage: "chart.bar.fill")
                }
                .tag(1)
            
            // Tab 3: 统计分析
            StatisticsView()
                .tabItem {
                    Label("统计", systemImage: "chart.pie.fill")
                }
                .tag(2)
            
            // Tab 4: 历史记录
            HistoryListView()
                .tabItem {
                    Label("历史", systemImage: "clock.fill")
                }
                .tag(3)
            
            // Tab 5: 设置
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .environmentObject(dataService)
    }
}

#Preview {
    MainTabView()
}

