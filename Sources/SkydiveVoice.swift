// Run on demand from macOS Shortcuts. No background listener.
// 只读取已验证的 Skydive 菜单。不读会话、不采集音频、不联网、不发送按键。
import AppKit
import ApplicationServices
import Security

let boot = ProcessInfo.processInfo.systemUptime
let skyID = "com.openai.sky.dive"
let hostID = "com.openai.codex"
let skyPath = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".codex/skydive/Skydive.app", isDirectory: true)
func elapsed() -> Double { ProcessInfo.processInfo.systemUptime - boot }
func pause(_ seconds: Double) {
    RunLoop.current.run(until: Date(timeIntervalSinceNow: seconds))
}

func finish(_ result: String, failure: Bool = false) -> Never {
    // 仅保留最近一次调用的时间、状态以及调用本身用时。它不等于语音服务连接时间。
    let ms = Int((elapsed() * 1000).rounded())
    let prefs = UserDefaults.standard
    prefs.set(result, forKey: "lastResult")
    prefs.set(Date(), forKey: "lastRun")
    prefs.set(ms, forKey: "lastDispatchMs")
    prefs.synchronize()
    if failure { NSSound.beep() }
    exit(failure ? 1 : 0)
}

func requirement(_ id: String) -> SecRequirement? {
    let rule = "anchor apple generic and identifier \"\(id)\" and certificate leaf[subject.OU] = \"2DC432GLL2\""
    var req: SecRequirement?
    guard SecRequirementCreateWithString(rule as CFString, [], &req) == errSecSuccess else { return nil }
    return req
}
func genuineProcess(_ app: NSRunningApplication) -> Bool {
    guard app.bundleIdentifier == skyID, !app.isTerminated, app.processIdentifier > 0,
          let req = requirement(skyID) else { return false }
    var live: SecCode?
    let attrs = [kSecGuestAttributePid as String: NSNumber(value: app.processIdentifier)] as CFDictionary
    guard SecCodeCopyGuestWithAttributes(nil, attrs, [], &live) == errSecSuccess, let live else { return false }
    return SecCodeCheckValidity(live, [], req) == errSecSuccess
}
func running(_ id: String) -> NSRunningApplication? {
    NSRunningApplication.runningApplications(withBundleIdentifier: id).first { !$0.isTerminated }
}
func startApplication(_ url: URL, _ id: String) {
    var file: SecStaticCode?
    guard SecStaticCodeCreateWithPath(url as CFURL, [], &file) == errSecSuccess,
          let file, let req = requirement(id), SecStaticCodeCheckValidity(file, [], req) == errSecSuccess
    else { finish("app-signature-or-path-error", failure:true) }
    let config = NSWorkspace.OpenConfiguration()
    config.activates = false
    config.addsToRecentItems = false
    NSWorkspace.shared.openApplication(at: url, configuration: config) { _, _ in }
}
func waitForApp(_ id: String, timeout: Double) -> NSRunningApplication? {
    let end = elapsed() + timeout
    repeat {
        if let found = running(id), found.isFinishedLaunching { return found }
        pause(0.05)
    } while elapsed() < end
    return nil
}
func targetApplication() -> NSRunningApplication {
    if let active = running(skyID), active.isFinishedLaunching { return active }
    if running(skyID) == nil && running(hostID) == nil {
        guard let hostURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: hostID) else {
            finish("chatgpt-missing", failure:true)
        }
        startApplication(hostURL, hostID)
        _ = waitForApp(hostID, timeout: 6)
        if let launched = waitForApp(skyID, timeout: 1) { return launched }
    }
    if running(skyID) == nil { startApplication(skyPath, skyID) }
    if let launched = waitForApp(skyID, timeout: 12) { return launched }
    finish("skydive-not-running", failure:true)
}

func value(_ node: AXUIElement, _ attribute: String) -> CFTypeRef? {
    var data: CFTypeRef?
    guard AXUIElementCopyAttributeValue(node, attribute as CFString, &data) == .success else { return nil }
    return data
}
func children(_ element: AXUIElement) -> [AXUIElement] {
    value(element, kAXChildrenAttribute) as? [AXUIElement] ?? []
}
func title(_ element: AXUIElement) -> String {
    value(element, kAXTitleAttribute) as? String ?? ""
}
let startNames = ["Start Voice", "开始语音", "开启语音", "启动语音"]
let stopNames = ["Stop Voice", "停止语音", "结束语音", "关闭语音"]
func findSession(_ process: AXUIElement) -> AXUIElement? {
    guard let raw = value(process, kAXMenuBarAttribute), CFGetTypeID(raw) == AXUIElementGetTypeID()
    else { return nil }
    let bar = raw as! AXUIElement
    return children(bar).first { ["Session", "会话", "对话"].contains(title($0)) }
}
enum VoiceState { case active, start(AXUIElement), pending }
func voiceState(_ menu: AXUIElement) -> VoiceState {
    for submenu in children(menu) {
        for item in children(submenu) {
            let label = title(item)
            if stopNames.contains(label) { return .active }
            if startNames.contains(label), value(item,kAXEnabledAttribute) as? Bool == true {
                return .start(item)
            }
        }
    }
    return .pending
}

if !AXIsProcessTrusted() {
    let ask = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
    _ = AXIsProcessTrustedWithOptions(ask)
    finish("accessibility-required")
}
let target = targetApplication()
guard genuineProcess(target) else { finish("unverified-skydive", failure:true) }
let process = AXUIElementCreateApplication(target.processIdentifier)
AXUIElementSetMessagingTimeout(process, 0.7)
let beginMenu = elapsed()
var opened: AXUIElement?
var refreshed = false
func closeMenu() {
    if let node = opened { _ = AXUIElementPerformAction(node, kAXCancelAction as CFString) }
}
// 已启动时立即读取会话状态。仅在应用尚未准备好时短暂重试。
// 开启语音最多发出一次，避免重复调用反而把刚刚打开的麦克风关掉。
while elapsed() - beginMenu < 7 {
    if target.isTerminated { closeMenu(); finish("target-closed", failure:true) }
    if let menu = findSession(process) {
        switch voiceState(menu) {
        case .active:
            closeMenu()
            finish("already-in-voice-mode")
        case .start(let item):
            guard !target.isTerminated, startNames.contains(title(item)) else { pause(0.04); continue }
            guard genuineProcess(target) else { closeMenu(); finish("unverified-skydive", failure:true) }
            let outcome = AXUIElementPerformAction(item, kAXPressAction as CFString)
            closeMenu()
            if outcome == .success { finish("voice-mode-requested") }
            if case .active = voiceState(menu) { finish("already-in-voice-mode") }
            finish("voice-request-error-\(outcome.rawValue)", failure:true)
        case .pending:
            if elapsed() - beginMenu > 0.35 && !refreshed {
                refreshed = true
                _ = target.activate(options: [])
                if AXUIElementPerformAction(menu, kAXPressAction as CFString) == .success { opened = menu }
            }
        }
    } else if !refreshed && elapsed() - beginMenu > 0.7 {
        refreshed = true
        _ = target.activate(options: [])
    }
    pause(elapsed() - beginMenu < 0.4 ? 0.04 : 0.12)
}
closeMenu()
finish("start-voice-unavailable", failure:true)
