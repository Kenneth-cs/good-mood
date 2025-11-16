//
//  HistoryViewModel.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation
import Combine

/// 历史记录视图模型
class HistoryViewModel: ObservableObject {
    @Published var displayedRecords: [MoodRecord] = []
    @Published var searchText: String = ""
    @Published var selectedMoodFilter: Set<MoodLevel> = []
    @Published var selectedTimeRange: TimeRange = .all
    @Published var isLoading: Bool = false
    
    private let dataService: DataService
    private var allRecords: [MoodRecord] = []
    private var cancellables = Set<AnyCancellable>()
    
    enum TimeRange: String, CaseIterable, Identifiable {
        case all = "全部"
        case week = "本周"
        case month = "本月"
        case threeMonths = "近3月"
        
        var id: String { rawValue }
    }
    
    init(dataService: DataService = .shared) {
        self.dataService = dataService
        
        // 监听数据变化
        dataService.$records
            .sink { [weak self] records in
                self?.allRecords = records
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        // 监听搜索文本变化
        $searchText
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        // 监听筛选条件变化
        $selectedMoodFilter
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        $selectedTimeRange
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Filtering
    
    /// 应用筛选条件
    func applyFilters() {
        isLoading = true
        
        var filtered = allRecords
        
        // 时间范围筛选
        filtered = filterByTimeRange(filtered)
        
        // 心情筛选
        if !selectedMoodFilter.isEmpty {
            filtered = filtered.filter { selectedMoodFilter.contains($0.moodLevel) }
        }
        
        // 搜索关键词
        if !searchText.isEmpty {
            filtered = filtered.filter { record in
                record.note.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        displayedRecords = filtered
        isLoading = false
    }
    
    /// 按时间范围筛选
    private func filterByTimeRange(_ records: [MoodRecord]) -> [MoodRecord] {
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedTimeRange {
        case .all:
            return records
            
        case .week:
            guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else {
                return records
            }
            return records.filter { $0.date >= weekAgo }
            
        case .month:
            guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) else {
                return records
            }
            return records.filter { $0.date >= monthAgo }
            
        case .threeMonths:
            guard let threeMonthsAgo = calendar.date(byAdding: .month, value: -3, to: now) else {
                return records
            }
            return records.filter { $0.date >= threeMonthsAgo }
        }
    }
    
    // MARK: - Filter Actions
    
    /// 切换心情筛选
    func toggleMoodFilter(_ mood: MoodLevel) {
        if selectedMoodFilter.contains(mood) {
            selectedMoodFilter.remove(mood)
        } else {
            selectedMoodFilter.insert(mood)
        }
    }
    
    /// 清除所有筛选
    func clearAllFilters() {
        searchText = ""
        selectedMoodFilter.removeAll()
        selectedTimeRange = .all
    }
    
    /// 是否有活动筛选
    var hasActiveFilters: Bool {
        !searchText.isEmpty || !selectedMoodFilter.isEmpty || selectedTimeRange != .all
    }
    
    // MARK: - Delete
    
    /// 删除记录
    func deleteRecord(_ record: MoodRecord) {
        dataService.deleteRecord(record)
    }
}

