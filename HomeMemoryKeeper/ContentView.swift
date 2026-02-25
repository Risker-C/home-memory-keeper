//
//  ContentView.swift
//  家的记忆保存器 - 主界面
//

import SwiftUI

struct ContentView: View {
    @StateObject private var dataManager = ScanDataManager()
    @State private var showScanner = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Logo和标题
                VStack(spacing: 10) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("家的记忆保存器")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("用手机保存家的记忆，随时VR重温")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // 主操作按钮
                Button(action: {
                    showScanner = true
                }) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("开始扫描房间")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(15)
                }
                .padding(.horizontal, 40)
                
                // 我的扫描列表
                if !dataManager.scans.isEmpty {
                    List {
                        ForEach(dataManager.scans) { scan in
                            NavigationLink(destination: ScanDetailView(scan: scan)) {
                                ScanRowView(scan: scan)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 15) {
                        Image(systemName: "square.stack.3d.up.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("还没有扫描记录")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("点击上方按钮开始第一次扫描")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
                
                Spacer()
            }
            .navigationTitle("我的空间")
            .sheet(isPresented: $showScanner) {
                RoomScannerView(dataManager: dataManager)
            }
        }
    }
}

// 扫描记录行视图
struct ScanRowView: View {
    let scan: ScanRecord
    
    var body: some View {
        HStack {
            Image(systemName: "cube.fill")
                .font(.title)
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(scan.name)
                    .font(.headline)
                
                Text(scan.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 5)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
