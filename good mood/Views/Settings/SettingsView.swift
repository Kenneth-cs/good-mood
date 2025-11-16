//
//  SettingsView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 设置视图
struct SettingsView: View {
    @EnvironmentObject var dataService: DataService
    @AppStorage("notificationEnabled") private var notificationEnabled = false
    @AppStorage("notificationTime") private var notificationTime = "21:00"
    @State private var showExportSheet = false
    @State private var showClearDataAlert = false
    @State private var exportedData: String?
    
    var body: some View {
        NavigationView {
            List {
                // 通知设置
                Section {
                    Toggle("每日提醒", isOn: $notificationEnabled)
                        .onChange(of: notificationEnabled) { oldValue, newValue in
                            handleNotificationToggle(newValue)
                        }
                    
                    if notificationEnabled {
                        HStack {
                            Text("提醒时间")
                            Spacer()
                            Text(notificationTime)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("通知")
                } footer: {
                    Text("每天提醒你记录心情")
                }
                
                // 外观设置
                Section("外观") {
                    HStack {
                        Text("主题")
                        Spacer()
                        Text("跟随系统")
                            .foregroundColor(.secondary)
                    }
                }
                
                // 数据管理
                Section {
                    Button {
                        exportData()
                    } label: {
                        Label("导出数据", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(role: .destructive) {
                        showClearDataAlert = true
                    } label: {
                        Label("清空所有数据", systemImage: "trash")
                    }
                } header: {
                    Text("数据管理")
                } footer: {
                    Text("已记录 \(dataService.records.count) 天数据")
                }
                
                // 关于
                Section {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("0.3.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Text("GitHub")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button {
                        // 打开邮件
                    } label: {
                        HStack {
                            Text("反馈与建议")
                            Spacer()
                            Image(systemName: "envelope")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("关于")
                } footer: {
                    VStack(alignment: .center, spacing: 8) {
                        Text("心情花园")
                            .font(.caption)
                        Text("用心记录每一天 🌸")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("设置")
            .alert("清空所有数据", isPresented: $showClearDataAlert) {
                Button("取消", role: .cancel) { }
                Button("清空", role: .destructive) {
                    dataService.clearAllData()
                    HapticHelper.notification(.success)
                }
            } message: {
                Text("此操作将删除所有心情记录和成就数据，且无法恢复。确定要继续吗？")
            }
            .sheet(isPresented: $showExportSheet) {
                if let data = exportedData {
                    ShareSheet(items: [data])
                }
            }
        }
    }
    
    // MARK: - Methods
    
    private func handleNotificationToggle(_ enabled: Bool) {
        if enabled {
            NotificationService.shared.requestAuthorization { granted in
                if granted {
                    NotificationService.shared.scheduleDailyReminder(at: parseTime(notificationTime))
                    HapticHelper.notification(.success)
                } else {
                    notificationEnabled = false
                }
            }
        } else {
            NotificationService.shared.cancelDailyReminder()
        }
    }
    
    private func parseTime(_ timeString: String) -> Date {
        let components = timeString.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]) else {
            return Date()
        }
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        return Calendar.current.date(from: dateComponents) ?? Date()
    }
    
    private func exportData() {
        if let jsonString = dataService.exportDataAsJSON() {
            exportedData = jsonString
            showExportSheet = true
        }
    }
}

/// 分享Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
        .environmentObject(DataService.shared)
}

