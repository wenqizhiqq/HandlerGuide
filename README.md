# HandlerGuide · 芯片平移式测试分选机上位机（WPF / .NET 8）

一套用 **WPF + .NET 8** 编写的半导体三温标准机（Handler）上位机控制软件，界面按 EXCEED9000 复刻，包含完整的料流仿真、运动控制、Lua 流程脚本与整机 3D 图纸浏览。

![截图](https://github.com/user-attachments/assets/dbebf935-fef1-4322-b9b2-79312db7ba14)

## 功能概览

- **料流全链路**：进料盘取料 → 加热盘加温/压测 → 按 Bin 分选 → 满盘回仓换盘，料盘搬运臂补空盘，涉及 14 个料盘、2 个加热盘、3 根手臂与 2 台小车。
- **运动层**：`MotionManager` 管理轴 / IO，通过 P/Invoke 调用雷赛 `LTDMC.dll`；未插卡时自动降级为逻辑一致的内置仿真卡，办公室与现场同一套代码。11 条安全规则覆盖急停、安全门、气压、伺服报警、软限位、Z 轴未抬起、共享导轨间距与三臂互斥，被拒绝的指令及原因写入日志。
- **运动仿真页**：整机俯视图以真机照片为底图（手臂、横梁已擦除）。料盘按逐像素量测坐标定位，上料吸嘴 2×4 吸料 → 加热盘 → 小车 → 缓存盘 → 下料按 Bin 落盘。页面打开时分阶段加载（带进度条），并按 3D 图纸把画面划成 5 个机构分区：`g00 梭车 / 测试位`、`g01 料盘塔 / 搬运`、`g02 对接板 / 皮带线`、`g03 上料机器人`、`g04 下料机器人`。
- **3D 整机图纸页**：STEP 装配体转 glTF（1697 个零件，隐藏外壳与上部结构后显示 1544 个），WebView2 + three.js 渲染。中键平移、右键旋转、滚轮按鼠标位置缩放、视角自动记忆，默认隐藏外壳，内置 22 步仿真节拍驱动机构动作。
- **Lua 流程引擎**：`Scripts/*.lua` 共 36 条常驻流程，一条流程一个线程，只暴露 `moveabs / writeout / readin / take / give` 等原子动作；软限位、互斥等安全判断全在 C# 侧，脚本只能被拒绝、不能绕过。中文字符串跨 NLua 边界会退化为 `?`，因此所有名字先转十六进制再传给宿主。
- **自检回归**：`HG_SELFTEST` 覆盖界面与绑定、轴运动与操作校验，并逐帧比对确认动画在动；离线另有 Python 镜像回归，检查料流守恒、容量上限与死锁。

## 架构要点

不使用常规 MVVM 框架，而是自研声明式元素树（`E.T / E.V / E.Grid`）+ 画布图元（`RectItem / TextItem / PolyItem`）。页面由 XAML 声明、运行时 `PageLoader + XamlReader` 解析，改界面不必重编译。`LiveRegistry` 分两条通道：500ms 普通读数与 50ms 动画刷新，互不拖累。全局状态集中在 `MachineModel` 与 `MotionManager` 两个单例。

```
Views/          窗口与 WebView2 3D 承载
ViewModels/     页面目录、声明式元素工厂、各页面构建
Motion/         运动控制、轴/IO、安全层、仿真卡
Flow/           Lua 宿主与脚本调度
Scripts/        36 条流程脚本
Assets/three/   three.js 查看器（viewer.html）与 GLB
image/          俯视图底图、手臂抠图、料盘素材
docs/           技术资料与手册（仅学习交流）
```

## 构建与运行

```bash
# 需要 .NET 8 SDK（无 8 运行时也可，RollForward=Major）
dotnet build HandlerGuide.csproj -c Debug
dotnet run --project HandlerGuide.csproj
```

未连接雷赛控制卡时自动使用仿真卡；3D 图纸页首次打开会从 `Assets/mp808.glb`（约 55MB）加载，请耐心等待进度条。

## 开源协议

- 本项目代码以 **MIT** 发布，见 [LICENSE](LICENSE)。
- 第三方组件：NLua / KeraLua（MIT）、three.js / GLTFLoader / OrbitControls（MIT）、WebView2 Runtime（微软免费组件，非开源）。
- **不在开源范围**：雷赛 LTDMC 驱动（厂商 SDK）、`docs/` 下的技术资料、`Assets/mp808.glb` 与 STEP 图纸、机器手册。上述资料的版权归原权利人所有，仅用于学习交流，请勿用于商业用途或再分发。

## 截图

![俯视图仿真](https://github.com/user-attachments/assets/1ecc461f-e725-46cc-a662-7ed0ba0c3707)
![3D 图纸](https://github.com/user-attachments/assets/27f8ca26-dfc1-4050-a6f7-831bf8b308bd)
![流程脚本](https://github.com/user-attachments/assets/32bb1107-095e-4c24-821e-9a8cb0744bc8)
![诊断页面](https://github.com/user-attachments/assets/63798490-6518-4545-8906-e7a182cbedd8)
