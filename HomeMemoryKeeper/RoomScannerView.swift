//
//  RoomScannerView.swift
//  家的记忆保存器 - RoomPlan扫描界面
//
//  核心：包装Apple RoomPlan API，零自研3D重建
//

import SwiftUI
import RoomPlan

struct RoomScannerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var dataManager: ScanDataManager
    @StateObject private var scanner = RoomScanner()
    
    var body: some View {
        ZStack {
            // RoomPlan扫描视图
            RoomCaptureViewRepresentable(scanner: scanner)
                .edgesIgnoringSafeArea(.all)
            
            // 顶部控制栏
            VStack {
                HStack {
                    Button(action: {
                        scanner.cancelCapture()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    if scanner.isScanning {
                        Text("扫描中...")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.blue.opacity(0.8))
                            .cornerRadius(20)
                    }
                    
                    Spacer()
                }
                .padding()
                
                Spacer()
                
                // 底部操作按钮
                VStack(spacing: 15) {
                    if scanner.isScanning {
                        Text("缓慢移动手机扫描房间")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(15)
                    }
                    
                    HStack(spacing: 20) {
                        if scanner.isScanning {
                            Button(action: {
                                scanner.pauseCapture()
                            }) {
                                VStack {
                                    Image(systemName: "pause.circle.fill")
                                        .font(.system(size: 40))
                                    Text("暂停")
                                        .font(.caption)
                                }
                                .foregroundColor(.white)
                            }
                        }
                        
                        Button(action: {
                            scanner.stopCapture { result in
                                // 保存扫描结果
                                dataManager.saveScan(result: result)
                                dismiss()
                            }
                        }) {
                            VStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 50))
                                Text("完成")
                                    .font(.headline)
                            }
                            .foregroundColor(.green)
                            .padding()
                            .background(Color.white)
                            .clipShape(Circle())
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear {
            scanner.startCapture()
        }
    }
}

// RoomPlan扫描器包装
class RoomScanner: ObservableObject {
    @Published var isScanning = false
    @Published var captureSession: RoomCaptureSession?
    
    private var finalResults: CapturedRoom?
    
    func startCapture() {
        isScanning = true
        captureSession = RoomCaptureSession()
        
        // 配置扫描选项
        var configuration = RoomCaptureSession.Configuration()
        configuration.isCoachingEnabled = true // 启用引导
        
        captureSession?.run(configuration: configuration)
    }
    
    func pauseCapture() {
        captureSession?.pause()
        isScanning = false
    }
    
    func stopCapture(completion: @escaping (CapturedRoom?) -> Void) {
        captureSession?.stop { capturedRoomData in
            do {
                // 获取最终结果
                let finalRoom = try capturedRoomData.get()
                completion(finalRoom)
            } catch {
                print("扫描失败: \(error)")
                completion(nil)
            }
        }
        isScanning = false
    }
    
    func cancelCapture() {
        captureSession?.stop(completionBlock: { _ in })
        isScanning = false
    }
}

// UIViewRepresentable包装RoomPlan视图
struct RoomCaptureViewRepresentable: UIViewRepresentable {
    let scanner: RoomScanner
    
    func makeUIView(context: Context) -> RoomCaptureView {
        let captureView = RoomCaptureView()
        captureView.captureSession = scanner.captureSession
        return captureView
    }
    
    func updateUIView(_ uiView: RoomCaptureView, context: Context) {
        // 更新视图
    }
}
