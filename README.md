# 家的记忆保存器 (Home Memory Keeper)

> 用手机保存家的记忆，随时VR重温

## 项目概述

**核心价值**：5分钟用手机完成室内空间数字化，在VR中重温家的记忆。

**MVP目标**：
- 单房间快速扫描（5分钟内完成）
- 自动生成3D模型和平面图
- 零服务器成本，纯端侧处理
- 支持AR/VR查看

## 技术架构（最小开发量）

### Phase 1: iOS MVP (Week 1-2)

**核心技术栈**（零开发3D重建）：
- **RoomPlan API** (iOS 16+) - Apple官方室内扫描，输出USDZ
- **ARKit** - 空间感知和追踪
- **SwiftUI** - 原生UI
- **Reality Composer** - XR查看器

**开发量评估**：
- 扫描界面：RoomPlan提供，仅需包装 (1天)
- 结果展示：QuickLook预览USDZ，零开发 (0天)
- 数据管理：本地存储，CoreData (1天)
- UI/UX：SwiftUI基础界面 (2天)

**总计：4天纯开发时间**

### Phase 2: 增强功能 (Week 3-4)

**复用现有资源**：
- **Model I/O** - USDZ转GLB/OBJ（Apple原生）
- **AR Quick Look** - 免费AR预览
- **SharePlay** - 多人VR协同（Apple原生）

**开发量评估**：
- 导出格式支持：2天
- 分享功能：1天
- 优化引导流程：2天

**总计：5天**

### Phase 3: 跨平台 (Month 2)

**Android最小方案**：
- **ARCore** + **Sceneform** (Google官方)
- 或直接使用 **Google ARCore Geospatial API**
- React Native包装（复用70%代码）

## 立即可用的开源资源

### 1. Apple生态（零额外开发）

```swift
// RoomPlan API - 完整的室内扫描能力
import RoomPlan

let captureSession = RoomCaptureSession()
captureSession.start()
// 用户扫描...
let result = captureSession.stop() // 自动生成USDZ
```

### 2. 3D查看器（开源）

- **Model Viewer** (Google) - Web端USDZ/GLB查看
- **A-Frame** - WebXR框架，零代码VR场景
- **Three.js** - 成熟的3D库

### 3. 点云处理（开源）

- **Open3D** - 点云处理和可视化
- **CloudCompare** - 点云编辑工具
- **PCL** (Point Cloud Library) - C++点云库

## 最小MVP实现方案

### iOS原生App (最快路径)

```
项目结构：
Home-Memory-Keeper/
├── App/
│   ├── ScanView.swift          # RoomPlan包装
│   ├── ResultView.swift         # QuickLook预览
│   ├── LibraryView.swift        # 本地文件列表
│   └── Models/                  # CoreData模型
├── Resources/
│   └── OnboardingAssets/        # 引导资源
└── Info.plist                   # 权限配置
```

**核心代码**（约200行）：

```swift
// ScanView.swift - 扫描界面
import SwiftUI
import RoomPlan

struct ScanView: View {
    @StateObject var scanner = RoomScanner()
    
    var body: some View {
        ZStack {
            RoomCaptureViewRepresentable(scanner: scanner)
            
            VStack {
                Spacer()
                Button("完成扫描") {
                    scanner.stopCapture()
                }
                .padding()
            }
        }
    }
}

// ResultView.swift - 结果查看
import QuickLook

struct ResultView: View {
    let modelURL: URL
    
    var body: some View {
        QuickLookPreview(url: modelURL) // 零代码AR预览
    }
}
```

**完成时间**：1周（包含测试）

### Web端查看器（跨平台）

```html
<!-- 使用Google Model Viewer，零JS代码 -->
<model-viewer 
  src="room.glb" 
  ar 
  camera-controls
  auto-rotate>
</model-viewer>
```

## 开发计划

### Week 1: 核心功能
- [x] 项目初始化
- [ ] RoomPlan集成（1天）
- [ ] 扫描界面UI（1天）
- [ ] 结果存储和展示（1天）
- [ ] 基础测试（1天）

### Week 2: 用户体验
- [ ] 引导流程（新手教程）
- [ ] 扫描质量检测
- [ ] 错误处理和重试
- [ ] UI/UX打磨

### Week 3: 增强功能
- [ ] 导出多种格式（USDZ/GLB/OBJ）
- [ ] 分享功能（AirDrop/链接）
- [ ] 标注工具（尺寸测量）

### Week 4: 测试和发布
- [ ] 内部测试（10人）
- [ ] TestFlight Beta测试（50人）
- [ ] App Store提交

## 零成本部署方案

**完全不需要服务器**：
- ✅ 所有处理在设备端（RoomPlan）
- ✅ 存储在用户iCloud（Apple原生，零成本）
- ✅ 分享通过AirDrop或iCloud链接
- ✅ Web查看器托管在GitHub Pages（免费）

**可选增值服务**（未来）：
- 云端多设备同步（付费功能）
- 高级编辑工具（付费功能）

## 竞品对比

| 功能 | Matterport | 我们 |
|------|-----------|------|
| 设备需求 | 专业相机($400+) | iPhone 12 Pro+ |
| 扫描时间 | 15-30分钟 | 5分钟 |
| 订阅费用 | $9.99/月 | 免费（MVP） |
| 3D质量 | 专业级 | 消费级（±2cm） |
| 目标用户 | B端/专业 | C端/普通用户 |

## 技术优势

1. **Apple生态深度集成** - RoomPlan是iOS原生能力
2. **零服务器成本** - 完全端侧处理
3. **快速迭代** - MVP仅需200行代码
4. **即时AR预览** - 无需导出，原地查看

## 下一步

**立即开始**：
1. 创建Xcode项目
2. 集成RoomPlan框架
3. 实现核心扫描流程
4. 本周内完成MVP测试

**联系方式**：
- GitHub: (待创建)
- TestFlight: (待发布)

---

*开发开始时间：2026-02-26 07:50*
*预计MVP完成：2026-03-05*
