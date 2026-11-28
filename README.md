# 战绩（Zhanji）

一个简洁的 SwiftUI 记账 App，支持：

- 记录“水上”（收入）与“水下”（支出）
- 按日期保存交易
- 首页默认显示本月水上、水下及水上减水下的结果
- 支持一周、一个月、半年、一年及自定义日期范围汇总
- 类型直接选择“水上/水下”，不需要再选分类
- 自动记录当时日期和时间，列表以中文格式显示完整日期与时间
- 首页单独显示今日记录，点击记录可显示修改和删除按钮
- 新增记录无需填写描述或选择分类
- 使用 `UserDefaults` 本地持久化，无需网络或账号

## 运行方式

1. 在 Xcode 15 或更高版本中新建 **iOS App** 项目。
2. Product Name 填写 `战绩`，Interface 选择 **SwiftUI**，Language 选择 **Swift**。
3. 删除新项目中自动生成的 Swift 文件，把本目录中的 `ZhanjiApp.swift`、`Models`、`Store`、`Views` 文件夹拖入项目。
4. 把 `Assets.xcassets/AppIcon.appiconset` 拖入项目的 `Assets.xcassets`，或直接替换同名 AppIcon 集合。
5. 选择 iOS 17 模拟器运行。

源码使用系统框架，不需要第三方依赖。要导出 IPA，在 Xcode 中选择真机或 Archive 后按常规签名流程导出即可。

