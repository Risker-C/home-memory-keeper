//
//  ScanDataManager.swift
//  家的记忆保存器 - 数据管理
//
//  管理扫描记录的存储和读取
//

import SwiftUI
import RoomPlan

// 扫描记录模型
struct ScanRecord: Identifiable, Codable {
    let id: UUID
    let name: String
    let date: Date
    let modelURL: URL
    let thumbnailData: Data?
    
    init(id: UUID = UUID(), name: String, date: Date = Date(), modelURL: URL, thumbnailData: Data? = nil) {
        self.id = id
        self.name = name
        self.date = date
        self.modelURL = modelURL
        self.thumbnailData = thumbnailData
    }
}

// 数据管理器
class ScanDataManager: ObservableObject {
    @Published var scans: [ScanRecord] = []
    
    private let scansKey = "savedScans"
    private let documentsDirectory: URL
    
    init() {
        // 获取文档目录
        documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        loadScans()
    }
    
    // 保存扫描结果
    func saveScan(result: CapturedRoom?) {
        guard let result = result else { return }
        
        // 生成文件名
        let timestamp = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let filename = "scan_\(formatter.string(from: timestamp)).usdz"
        
        // 保存USDZ文件
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        
        do {
            // 导出USDZ格式
            try result.export(to: fileURL)
            
            // 创建扫描记录
            let scan = ScanRecord(
                name: "房间扫描 \(scans.count + 1)",
                date: timestamp,
                modelURL: fileURL
            )
            
            // 添加到���表
            scans.append(scan)
            saveScans()
            
        } catch {
            print("保存扫描失败: \(error)")
        }
    }
    
    // 删除扫描
    func deleteScan(_ scan: ScanRecord) {
        // 删除文件
        try? FileManager.default.removeItem(at: scan.modelURL)
        
        // 从列表移除
        scans.removeAll { $0.id == scan.id }
        saveScans()
    }
    
    // 持久化扫描列表
    private func saveScans() {
        if let encoded = try? JSONEncoder().encode(scans) {
            UserDefaults.standard.set(encoded, forKey: scansKey)
        }
    }
    
    // 加载扫描列表
    private func loadScans() {
        if let data = UserDefaults.standard.data(forKey: scansKey),
           let decoded = try? JSONDecoder().decode([ScanRecord].self, from: data) {
            scans = decoded
        }
    }
}
