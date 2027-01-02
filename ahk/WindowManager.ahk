#Requires AutoHotkey v2.0
#SingleInstance Force
; 热键触发频率上限。默认 70 次 / 2000ms，实测太紧：滚轮类热键（gg/G 滚动、鼠标滚轮连发）
; 快速滚一下就弹「71 hotkeys have been received in the last 1750ms」确认框，直接打断操作。
; ★ AHK v2 里这两个是「可写内置变量」，不是 # 指令（#MaxHotkeysPerInterval 是 v1 写法，
;   在 v2 会报 This line does not contain a recognized action）。默认值：70 / 2000ms。
; 放到 1000 次 / 1000ms：正常使用（含高速滚轮）碰不到，但真出现 Send 自触发的死循环仍能拦住。
A_HotkeyInterval := 1000
A_MaxHotkeysPerInterval := 1000
DllCall("SetProcessDPIAware")
; BT guard globals - defined at top so functions can read them
BT_WM_WTSSESSION_CHANGE := 0x02B1
BT_WTS_SESSION_LOCK := 0x07
BT_WTS_SESSION_UNLOCK := 0x08
BT_WTS_WND := 0
BT_REG_PATH := "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\RadioManagement\SystemRadioState"
BT_FIX_PS_B64 := "QQBkAGQALQBUAHkAcABlACAALQBBAHMAcwBlAG0AYgBsAHkATgBhAG0AZQAgAFMAeQBzAHQAZQBtAC4AUgB1AG4AdABpAG0AZQAuAFcAaQBuAGQAbwB3AHMAUgB1AG4AdABpAG0AZQAKAFsAVwBpAG4AZABvAHcAcwAuAEQAZQB2AGkAYwBlAHMALgBSAGEAZABpAG8AcwAuAFIAYQBkAGkAbwAsAFcAaQBuAGQAbwB3AHMALgBEAGUAdgBpAGMAZQBzAC4AUgBhAGQAaQBvAHMALABDAG8AbgB0AGUAbgB0AFQAeQBwAGUAPQBXAGkAbgBkAG8AdwBzAFIAdQBuAHQAaQBtAGUAXQAgAHwAIABPAHUAdAAtAE4AdQBsAGwACgBbAFcAaQBuAGQAbwB3AHMALgBEAGUAdgBpAGMAZQBzAC4AUgBhAGQAaQBvAHMALgBSAGEAZABpAG8AUwB0AGEAdABlACwAVwBpAG4AZABvAHcAcwAuAEQAZQB2AGkAYwBlAHMALgBSAGEAZABpAG8AcwAsAEMAbwBuAHQAZQBuAHQAVAB5AHAAZQA9AFcAaQBuAGQAbwB3AHMAUgB1AG4AdABpAG0AZQBdACAAfAAgAE8AdQB0AC0ATgB1AGwAbAAKAGYAdQBuAGMAdABpAG8AbgAgAEkAbgB2AG8AawBlAC0AQQBzAFQAYQBzAGsAKAAkAG8AcAAsAFsAdAB5AHAAZQBdACQAcgB0ACkAewAgACQAbQA9AFsAUwB5AHMAdABlAG0ALgBXAGkAbgBkAG8AdwBzAFIAdQBuAHQAaQBtAGUAUwB5AHMAdABlAG0ARQB4AHQAZQBuAHMAaQBvAG4AcwBdAC4ARwBlAHQATQBlAHQAaABvAGQAcwAoACkAIAB8ACAAPwB7ACAAJABfAC4ATgBhAG0AZQAgAC0AZQBxACAAJwBBAHMAVABhAHMAawAnACAALQBhAG4AZAAgACQAXwAuAEkAcwBHAGUAbgBlAHIAaQBjAE0AZQB0AGgAbwBkAEQAZQBmAGkAbgBpAHQAaQBvAG4AIAAtAGEAbgBkACAAJABfAC4ARwBlAHQAUABhAHIAYQBtAGUAdABlAHIAcwAoACkALgBDAG8AdQBuAHQAIAAtAGUAcQAgADEAIAB9ACAAfAAgAHMAZQBsAGUAYwB0ACAALQBmACAAMQA7ACAAJABnAD0AJABtAC4ATQBhAGsAZQBHAGUAbgBlAHIAaQBjAE0AZQB0AGgAbwBkACgAJAByAHQAKQA7ACAAcgBlAHQAdQByAG4AIAAkAGcALgBJAG4AdgBvAGsAZQAoACQAbgB1AGwAbAAsAEAAKAAkAG8AcAApACkALgBHAGUAdABBAHcAYQBpAHQAZQByACgAKQAuAEcAZQB0AFIAZQBzAHUAbAB0ACgAKQAgAH0ACgAkAGwAdAA9AFsAUwB5AHMAdABlAG0ALgBDAG8AbABsAGUAYwB0AGkAbwBuAHMALgBHAGUAbgBlAHIAaQBjAC4ASQBSAGUAYQBkAE8AbgBsAHkATABpAHMAdABgADEAXQAuAE0AYQBrAGUARwBlAG4AZQByAGkAYwBUAHkAcABlACgAWwBXAGkAbgBkAG8AdwBzAC4ARABlAHYAaQBjAGUAcwAuAFIAYQBkAGkAbwBzAC4AUgBhAGQAaQBvAF0AKQAKACQAcgBzAD0ASQBuAHYAbwBrAGUALQBBAHMAVABhAHMAawAgACgAWwBXAGkAbgBkAG8AdwBzAC4ARABlAHYAaQBjAGUAcwAuAFIAYQBkAGkAbwBzAC4AUgBhAGQAaQBvAF0AOgA6AEcAZQB0AFIAYQBkAGkAbwBzAEEAcwB5AG4AYwAoACkAKQAgACQAbAB0AAoAZgBvAHIAZQBhAGMAaAAoACQAcgAgAGkAbgAgACQAcgBzACkAewAgAGkAZgAoACQAcgAuAEsAaQBuAGQALgBUAG8AUwB0AHIAaQBuAGcAKAApACAALQBlAHEAIAAnAEIAbAB1AGUAdABvAG8AdABoACcAIAAtAGEAbgBkACAAJAByAC4AUwB0AGEAdABlAC4AVABvAFMAdAByAGkAbgBnACgAKQAgAC0AbgBlACAAJwBPAG4AJwApAHsAIAAkAG8AcAA9ACQAcgAuAFMAZQB0AFMAdABhAHQAZQBBAHMAeQBuAGMAKABbAFcAaQBuAGQAbwB3AHMALgBEAGUAdgBpAGMAZQBzAC4AUgBhAGQAaQBvAHMALgBSAGEAZABpAG8AUwB0AGEAdABlAF0AOgA6AE8AbgApADsAIAB0AHIAeQB7ACAASQBuAHYAbwBrAGUALQBBAHMAVABhAHMAawAgACQAbwBwACAAKABbAFcAaQBuAGQAbwB3AHMALgBEAGUAdgBpAGMAZQBzAC4AUgBhAGQAaQBvAHMALgBSAGEAZABpAG8AUwB0AGEAdABlAF0AKQAgAHwAIABPAHUAdAAtAE4AdQBsAGwAIAB9AGMAYQB0AGMAaAB7AH0AIAB9ACAAfQAKAA=="

; ============================================================
; 全局变量声明（函数外部无需加 global）
; ============================================================

; 调试开关：是否显示监视器窗口（ListView）
showMonitorGui := false   ; 设为 false 时完全不创建 GUI，使用脚本主窗口；true为创建；
msgWindow := 0            ; 消息接收窗口句柄，将在脚本启动时赋值

; ---------- 修饰键双角色相关全局变量 ----------
; 必须在最外层初始化，否则 #HotIf 条件里读到未赋值变量会直接报错
g_capsHeld  := false      ; CapsLock 是否按住
g_capsRepeated := false   ; 本次按住 CapsLock 期间是否「用过」（自动重复 / Ctrl+J/K 重写）
g_ctrlHeld  := false      ; 左 Ctrl 是否处于按住状态（区分首次按下与自动重复）
g_ctrlRepeated := false   ; 本次按住左 Ctrl 期间是否「用过」（自动重复 / Ctrl+J/K 重写）
g_mouseUsed := false      ; 按住期间是否点过鼠标（CapsLock / 左 Ctrl 共用）
; ★ A_PriorKey 在「修饰键按下」时不会被更新，只有松开之后才变成 "LControl"。
;   所以不能直接判断 A_PriorKey = "LControl"（那样只有「连续按两次 Ctrl」才生效，
;   上一次按的是普通键时就不会补发 Esc）。改成：按下 Ctrl 的瞬间把 A_PriorKey
;   存成基线，松开时只要它没变过，就说明这期间没按别的键 = 纯轻敲。
g_ctrlPriorKey := ""      ; 按下左 Ctrl 那一刻的 A_PriorKey（基线）
g_ctrlDownTick := 0       ; 按下左 Ctrl 的时刻（用于限制「轻敲」的时长）
g_injCtrlUpTick := 0      ; 最近一次 CapsLock 注入 Ctrl up 的时刻（用于忽略对应的 LCtrl Up）
; SendArrowKey 注入的 Ctrl up/down 也会触发脚本自己的 $~*LCtrl 热键（SendLevel 1 实测挡不住），
; 用计数器精确抵消：发送前 +1，处理器里遇到就 -1 并原样返回，绝不动任何状态。
g_injCtrlUpN := 0
g_injCtrlDownN := 0

; ---------- 自绘托盘图标 / 右键菜单（单脚本方案，详见文件末尾 WmTrayInit 段） ----------
g_wmTrayMsg := 0          ; Shell_NotifyIconW 回调消息（RegisterWindowMessage 得到）
g_wmTrayAdded := 0        ; 自己的托盘图标是否已注册
g_wmTrayIcon := 0         ; 托盘图标 HICON
g_wmMenuGui := ""         ; 自绘托盘菜单 Gui 对象（空 = 未打开）
g_wmMenuHwnd := 0         ; 自绘托盘菜单窗口句柄（0 = 未打开）
g_wmMenuRows := []        ; 菜单行几何：{cmd, ctrl, sx, sy, sw, sh}
g_wmMenuOpenAt := 0       ; 最近一次弹出/防抖时刻

; ---------- 同花顺相关全局变量 ----------
cmds_should_show_realnews := "0"
win_ctrl_w_should_close_ths_fenxi_window := "0"
; 「添加预警」：上一次按 Win+Ctrl+S 已经帮用户勾过的行号（1-8，0=没有）。
; 对话框里的勾选框是自绘的，读状态要逐像素取色，而 PixelGetColor 在 3440 宽的屏上
; 单次就要 38ms（80 个点 = 3 秒），所以不读像素，改记内存状态：
; 只有"确定没把窗口关掉、紧接着又按了一次同一行"这种情况才跳过勾选，避免把勾取消掉。
g_alertRowDone := 0
g_alertRowTick := 0

; ---------- 同花顺主窗口置顶溯源（TopWatch）----------
; 目的：查清是谁把 hexin.exe 主窗口（标题以「同花顺(」开头、可见的 Afx 窗口）设成置顶的。
; 做法：① 每 TM_WATCH_MS 轮询一次主窗口的 WS_EX_TOPMOST，发生 0→1 / 1→0 变化就把
;          「当时前台窗口 + 鼠标下窗口 + 最近窗口事件 + 脚本自己最近的置顶调用」写进日志；
;       ② 脚本自己的两个通用置顶入口（CarefullySetTopMost / #q set_current_window_to_top）
;          都会先调 TM_MarkSelf，归因时能直接区分「脚本自己」还是「外部」；
;       ③ EventMessageHandler 收到的 ACTIVATED / SHOW 事件进环形缓冲 TM_EVENTS，
;          状态一变就能看到它前一刻是哪个窗口被激活/显示（同花顺自己的弹窗、菜单等）。
TM_WATCH_MS := 100            ; 轮询间隔(ms)
TM_HWND := 0                  ; 正在盯的同花顺主窗口句柄
TM_LAST_TOP := ""             ; 上次采样到的 WS_EX_TOPMOST："1"/"0"/""(还没采过)
TM_SELF_TICK := 0             ; 脚本自己最近一次调 WinSetAlwaysOnTop 的时刻
TM_SELF_HWND := 0             ; 那次调用实际置顶的窗口句柄
TM_SELF_SRC := ""             ; 那次调用的来源(函数名)
TM_EVENTS := []               ; 最近窗口事件环形缓冲：{t, ts, ev}
TM_EVENTS_MAX := 80

; ---------- 微信相关全局变量 ----------
WeChatExePath := "C:\Program Files\Tencent\Weixin\Weixin.exe"
WeChatMainClass := "Qt51514QWindowIcon"          ; 微信4.x 主窗口类名，版本升级后可能变化（下面有兜底逻辑）
WeChatTitles := ["微信", "Weixin", "WeChat"]     ; 主窗口标题兜底匹配
WeChatRelaunchToRestore := true                  ; 主窗口被彻底销毁时，是否再执行一次 Weixin.exe 让已有实例把窗口弹出来

; 遮罩窗口对象（将由数组管理）
overlays := []

; ---------- 异步派发相关 ----------
g_asyncBusy := Map()      ; 任务名 → 启动时刻(A_TickCount)，用于同一任务不重入

; ---------- f 键补救（f 先到、Win 后到）----------
; 一个裸 f 按下后，多少毫秒内 Win 跟着按下，就当成一次 #f（默认 60ms）。
; 设 0 关闭补救。窗口越大越容易误判（打完字随手按 Win 也会触发），
; 越小越可能漏掉。这个补救不拦键、不补发，输入法完全无感。
g_winFWindowMs := 60
g_winFPending := false    ; 「裸 f 刚按下、正等 Win」的待命状态（#HotIf 用它决定要不要吞 Win）
g_bareFTick := 0          ; 那个裸 f 的按下时刻，用来量 f→Win 间隔并写日志

WindowPositionDict := Map()
ok_x := 776
ok_y := 7
ok_w := 1883
ok_h := 1440
right_ok_x := 2653

log_Enabled := true
log_FilePath := "d:\WinHistory.log"

; ★ 2026-12-22：启动/重载（含开机自启）时不再整个删日志，只保留「今天」的行，
;   丢弃以前日期的记录（按行首 "[yyyy-MM-dd" 判断，格式由 write() 统一生成）。
;   这样同一天内重载（改脚本/调试）不会冲掉当天已经抓到的现场，跨天自动清理。
;   日志文件都在这里统一处理，改路径只改上面的变量，不要在别处硬编码。
try {
    if FileExist(log_FilePath) {
        todayTag := "[" FormatTime(, "yyyy-MM-dd")
        raw := FileRead(log_FilePath, "UTF-8")
        if (SubStr(raw, 1, 1) = Chr(0xFEFF))
            raw := SubStr(raw, 2)
        kept := ""
        for line in StrSplit(raw, "`n", "`r") {
            if (line != "" && SubStr(line, 1, StrLen(todayTag)) = todayTag)
                kept .= line "`n"
        }
        f := FileOpen(log_FilePath, "w", "UTF-8-RAW")
        f.Write(kept)
        f.Close()
    }
}


; ---------- 同花顺置顶白名单 ----------
; 规则：hexin.exe 的窗口一律不置顶（按进程名一刀切，不看标题 —— 标题在窗口刚 SHOW
; 时可能还是空串，靠标题排除必然漏），只有这里列出的类名才照常置顶。
; 以后发现还有该置顶的同花顺窗口，把它的类名加进来就行，不用改判断逻辑。
HexinTopAllowed := Map(
    "#32770", 1,                  ; 所属板块 / 添加预警 / 大单棱镜 / 预警结果 / 弹出菜单 等对话框
    "system_setting_dlg", 1,      ; 系统设置
    "add_alert_dlg", 1,           ; 添加预警
    "alert_result_list_dlg" ,1    ; 预警结果
)



; ---------- 窗口事件监视器相关全局变量 ----------
listview := 0
hookShow := 0                      ;  SHOW 钩子
WinEventProcCallback := 0
history := []                       ; 最近使用窗口历史（包含所有激活，允许重复）
lastBPressTime := 0                  ; 上次按 #b 的时间戳
lastBWindow := 0                     ; 上次 #b 激活的窗口句柄
baseHistory := []                    ; 用于连续 #b 切换的基准历史（副本）



; ---------- 窗口事件监视器常量 ----------
EVENT_OBJECT_SHOW       := 0x8002   ; 窗口显示
WM_APP                  := 0x8000
WM_USER_EVENT           := WM_APP + 1
WS_VISIBLE    := 0x10000000
WS_CHILD      := 0x40000000
TargetProcessId := 0
MinWidth  := 150
;Listary.exe的搜索框是612*100
MinHeight := 100


; Shell 钩子常量
HSHELL_RUDEAPPACTIVATED := 0x8004   ; 窗口激活事件

; 定义在置顶时需要激活的进程名列表（可以根据实际需要扩展）
ActivateProcesses := Map(
    "Thunder.exe", 1,      ; 迅雷
    ; 添加其他需要激活的进程...
)

ignoreShowTitles := Map("EAGrid", 1, "MuMu模拟器", 1)
ignoreActivateTitles := Map("Program Manager", 1, "MuMu模拟器", 1)

PorcessIMEDICT := Map(
    "hexin.exe","英文",
    "tl50v2.exe","英文",
    "WavMain.exe","英文",
    "Listary.exe","英文",
    "explorer.exe","英文",
    "cmd.exe","英文",
    "powershell.exe","英文",
    "xiadan.exe","英文",
    ;注意，Code.exe在初始打开的时候有点慢，要求操作系统设置的默认输入法是"英文".否则如果操作系统设置的默认输入法是"中文"则要求对于Code.exe要加个延时切换，如果操作系统设置的默认输入法是"中文"且对于Code.exe的自动设置输入法的操作不加延时再设置的话，那么初次打开Code.exe时会是"中文"输入法.因此最小动作是设置操作系统的默认输入法是"英文"，这样对于Code.exe就不用延时再自动设置输入法了.
    "Code.exe","英文",
    "Weixin.exe","中文",
    "notepad.exe","中文",
    "chrome.exe","中文",
    "WorkBuddyAI-app.exe","中文",
)


GetImeModeEx(hwnd) {
    ;获取目标窗口当前的输入法
    static WM_IME_CONTROL := 0x283
    static IMC_GETOPENSTATUS := 0x005
    static IMC_GETCONVERSIONMODE := 0x001
    static SMTO_ABORTIFHUNG := 0x0002
    static timeout := 200

    imeWnd := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", hwnd, "Ptr")
    if !imeWnd
        return { mode: "英文", openStatus: 0, convMode: 0 }

    openStatus := 0
    DllCall("SendMessageTimeoutW", "Ptr", imeWnd, "UInt", WM_IME_CONTROL, "Ptr", IMC_GETOPENSTATUS, "Ptr", 0, "UInt", SMTO_ABORTIFHUNG, "UInt", timeout, "UInt*", &openStatus)

    convMode := 0
    DllCall("SendMessageTimeoutW", "Ptr", imeWnd, "UInt", WM_IME_CONTROL, "Ptr", IMC_GETCONVERSIONMODE, "Ptr", 0, "UInt", SMTO_ABORTIFHUNG, "UInt", timeout, "UInt*", &convMode)

    if (openStatus && (convMode & 1))
        mode := "中文"
    else
        mode := "英文"

    return { mode: mode, openStatus: openStatus, convMode: convMode }
}

switchState() {
    ;通过模拟左Shift键来切换输入法
    SendInput("{LShift}")
}

; ============================================================
; 脚本启动时自动执行
; ============================================================

if (showMonitorGui) {
    ; 创建可见的监视器窗口
    MyGui := Gui()
    MyGui.Title := "窗口事件监视器 (激活+显示)"
    MyGui.OnEvent("Close", GuiClose)
    MyGui.OnEvent("Escape", GuiClose)
    listview := MyGui.AddListView("w800 h400", ["事件", "窗口句柄", "类名", "标题"])
    listview.ModifyCol(1, 80)
    listview.ModifyCol(2, 100)
    listview.ModifyCol(3, 150)
    listview.ModifyCol(4, 450)
    MyGui.Show()
    msgWindow := MyGui.Hwnd
} else {
    ; 不创建 GUI，直接使用脚本主窗口
    msgWindow := A_ScriptHwnd
}




; 安装窗口事件钩子（SHOW）
OnMessage(WM_USER_EVENT, EventMessageHandler)
WinEventProcCallback := CallbackCreate(WinEventProc)
hookShow := SetWinEventHook(EVENT_OBJECT_SHOW, EVENT_OBJECT_SHOW, 0, WinEventProcCallback, TargetProcessId, 0, 0)
if !hookShow {
    MsgBox("SHOW 钩子安装失败，请以管理员身份运行。")
    ExitApp
}

; 注册 ShellHook 以接收窗口激活事件
DllCall("RegisterShellHookWindow", "ptr", msgWindow)
WM_SHELLHOOK := DllCall("RegisterWindowMessage", "str", "SHELLHOOK")
OnMessage(WM_SHELLHOOK, ShellMessageHandler)








; 初始化同花顺遮罩
CreateOverlays()

; explorer.exe 新窗口自动字母高亮（见 ScExplorerAutoHlInit）
ScExplorerAutoHlInit()

; 自绘托盘图标 + 右键菜单（隐藏 AHK 默认托盘图标，改由脚本自己弹非模态菜单，见 WmTrayInit）
WmTrayInit()

; 预热 UIA COM + Shell UIA provider（重载后 200ms 异步跑一次）：
; 否则重载后第一次长按左Win / #d 要等 CoCreateInstance(CLSID_CUIAutomation) 和
; StartMenuExperienceHost 的 UIA 树冷启动，比后续慢 ~0.9s（实测首轮 1.77s vs 后续 0.90s）
SetTimer(ScUiaWarmup, -200)

ScUiaWarmup() {
    h := DllCall("FindWindowW", "wstr", "Shell_TrayWnd", "ptr", 0, "ptr")
    if (!h)
        return
    items := ScCollect(h)
    ScReleaseItems(items)
}

; 启动/重载标记，便于确认当前运行的是哪一版代码
write("=== WindowManager 启动/重载 ===")

; 同花顺主窗口置顶溯源：先采一次基线，然后每 TM_WATCH_MS 轮询
TM_Start()

; ---------- 蓝牙守护：锁屏防误触飞行模式（WTS 事件驱动）----------
; 锁屏时检测到飞行模式被打开，自动把蓝牙开回来；解锁即停，零开销
BTSessionInit()

; 退出处理
OnExit(ExitFunc)
Persistent()

; ============================================================
; 异步派发 + 本机 HTTP（为什么需要这两个）
;
; 问题：AHK 的底层键盘钩子回调是派发到 AHK 主线程的。热键线程里只要有一句
;       「不泵消息的阻塞调用」（最典型是 COM 的 WaitForResponse，等待期间
;       完全不处理消息），主线程就整段没法服务钩子。钩子超时后系统会绕过
;       钩子直接放行按键 → 其它钩子热键（~g / *CapsLock / $~*LCtrl）排队、
;       漏键、丢字符。原来 #1/#2 里那句 WaitForResponse 最长要等 30 秒。
;
; 1) HttpGetPump：用 Sleep 轮询代替 WaitForResponse。Sleep 会泵消息，钩子
;    照常服务；本地服务 3 秒足够，超时就放弃（30 秒对 127.0.0.1 毫无意义）。
; 2) RunAsync：热键只把函数丢进一个 -1 的一次性定时器线程就立刻返回。同一个
;    key 上一次没跑完就直接忽略 —— 等价于原来的 #MaxThreadsPerHotkey 1，
;    防止连按导致两个切换流程互相打架；加 10 秒兜底，卡死也不会永久锁死。
; ============================================================
HttpGetPump(url, timeoutMs := 3000) {
    try {
        whr := ComObject("WinHttp.WinHttpRequest.5.1")
        whr.SetTimeouts(timeoutMs, timeoutMs, timeoutMs, timeoutMs)
        whr.Open("GET", url, true)
        whr.Send()

        ; ★ 必须真的等到响应回来才能返回。
        ;   服务端 set_stock_code_to_ths 是先把 .10/.11 敲进同花顺键盘精灵、
        ;   敲完才回响应。这里一旦提前返回，后面的 CreateOverlays() 会立刻
        ;   建窗口抢焦点，服务端正在敲的代码就打不进去了 —— 表现就是
        ;   #1/#2 不跳页面（2026-12-09 实测踩过）。
        ;
        ; ★ 就绪状态只能读 .ReadyState（0=未初始化 1=Loading 2=Loaded
        ;   3=Interactive 4=Complete）。不要用 .Status：.Status 是 HTTP
        ;   状态码(200)，响应没到时读它会抛异常，异常一抛就等于没等。
        deadline := A_TickCount + timeoutMs
        while (A_TickCount < deadline) {
            try {
                if (whr.ReadyState >= 2)
                    return true
            } catch {
                break
            }
            Sleep(20)
        }
        ; 兜底：读不到 ReadyState 或轮询超时，退回带超时的同步等待（最多 3 秒），
        ; 行为跟原来的 WaitForResponse() 一致，只是把 30 秒封顶成 3 秒。
        try {
            whr.WaitForResponse(3)
        } catch Error as e {
        }
        return true
    } catch Error as e {
        return false
    }
}

RunAsync(fn, key := "") {
    global g_asyncBusy
    if (key != "") {
        if g_asyncBusy.Has(key) && (A_TickCount - g_asyncBusy[key] < 10000)
            return
        g_asyncBusy[key] := A_TickCount
    }
    SetTimer(() => RunAsyncWorker(fn, key), -1)
}

RunAsyncWorker(fn, key) {
    global g_asyncBusy
    try {
        fn.Call()
    } finally {
        if (key != "")
            g_asyncBusy.Delete(key)
    }
}

MarkWinCombo(fn, keepStart := false) {
    global g_lwinCombo, g_lwinLongOpened, g_scAutoHlActive, g_scStartMenu, g_scLongAutoHlSeq, g_scActive, g_lwinScClosed
    ; 长按左Win 自动高亮了开始菜单/任务栏后又慢按 Win+组合键（如 #e/#w）：
    ; 先把快照覆盖层收起并还原被藏起来的菜单/任务栏，再走正常关菜单+执行动作
    if (!keepStart) {
        g_scLongAutoHlSeq += 1
        ; 不要求 g_scStartMenu 已置位：ScStart 可能还在异步收集元素，
        ; 但 g_scAutoHlActive 已在调度时同步置 true，必须立刻收掉自动高亮并还原被藏的菜单/任务栏
        if (g_scAutoHlActive)
            ScClose(true)
        ; 字母提示层（#d）显示中按其它 Win 组合键（#e/#f/#c…）：先收起提示层再执行动作
        ; （之前只收自动高亮，普通 #d 提示层会留在屏幕上、InputHook 也还在收字母）
        if (g_scActive)
            ScClose(true)
    }
    g_lwinCombo := true
    ; 左Win 按住超过 130ms 时定时器已经（或正在，由工作线程异步）弹出开始菜单/搜索面板；
    ; 若用户其实是慢按组合键（如按住 Win 稍久再按 C/X），立刻把面板关掉并执行动作。
    ; ★ 不能像以前那样 Sleep 等菜单关闭/等前台切换（最长 600ms+，就是「组合键要缓一会」的根源）：
    ;   只发一次 Esc（仅当前台就是菜单时，别误发给目标窗口），然后马上执行 fn；
    ;   菜单若晚到抢了前台，由 ScWinComboMenuGuard 定时器（180/420/600/900/1300ms 后各查一次）补 Esc。
    ; keepStart=true（#d 专用）：开始菜单开着时故意不关，要的就是在菜单上标字母点菜单项。
    if (keepStart) {
        ; 提示层(#d)显示中按左Win：按下时已收起提示层 → 再按 d 只算收起（不再重开），保持 #d 再按一次取消
        if (g_lwinScClosed) {
            g_lwinScClosed := false
            return
        }
        if (g_lwinLongOpened) {
            ; #d 且菜单是长按刚弹出的（工作线程异步打开）：等菜单真正到前台再标字母（最多 450ms），
            ; 否则 ScStart 会按普通窗口模式出层，随后菜单到前台又被 ScWatch 关掉
            t0 := A_TickCount
            while (A_TickCount - t0 < 450 && !IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr")))
                Sleep 10
        }
        fn.Call()
        return
    }
    ; 其它 Win 组合键：慢按时菜单可能已经/正在弹出 → 先关菜单；
    ; 若菜单此刻正占着前台（Esc 关掉要 ~100ms 动画），fn 交给定时器等菜单真正离开前台再跑
    ; （否则 WinActivate 会被正在关闭的菜单吃掉：目标窗口切不过去，前台掉回原窗口）。
    if ScCloseStartIfCombo(fn)
        return
    fn.Call()
}

; 发 Esc 关开始菜单/搜索面板。
; ★ 必须临时挂起热键：慢按组合键时左Win 逻辑上还按着（*LWin 补发过 LWin down），我们 SendInput 的 Esc
;   会被 AHK 当成 Win+Esc 命中 #Esc（运行 tide.py）→ 它的 MarkWinCombo 又发 Esc → 递归到
;   1001 次弹「1001 hotkeys have been received」错误框、主线程卡死，Esc 也根本到不了开始菜单。
;   挂起期间（SendInput 的 ~1ms）热键不触发，Esc 原样送给系统把菜单关掉。
SendMenuEsc() {
    ; ★ 安全红线（2027-01-01 第三次误取消 WorkBuddy 对话）：
    ;   这个 Esc 只许发给系统开始菜单/搜索窗口，绝不盲发给任意前台程序。
    ;   开始菜单/托盘溢出浮窗的快照模式把真菜单 SW_HIDE 后，前台可能短暂掉到
    ;   WorkBuddy AI 等应用窗口，此时轻点左Win 补发的 Esc 会直接取消用户正在进行的对话。
    ;   若菜单刚被 ShowWindow(SW_SHOW) 还原、前台还没切过去，最多等 120ms；
    ;   始终不是菜单窗口就一声不响地放弃，绝不让 Esc 落到别的应用上。
    fg := DllCall("GetForegroundWindow", "ptr")
    if (!IsStartLikeWindow(fg)) {
        t0 := A_TickCount
        while (A_TickCount - t0 < 120) {
            Sleep 10
            fg := DllCall("GetForegroundWindow", "ptr")
            if IsStartLikeWindow(fg)
                break
        }
        if (!IsStartLikeWindow(fg))
            return
    }
    wasSusp := A_IsSuspended
    if !wasSusp
        Suspend(true)
    SendInput "{Esc}"
    if !wasSusp
        Suspend(false)
}

; 慢按 Win 组合键时把「长按左Win 自动弹出的开始菜单/搜索面板」关掉（不阻塞，不等待动画）。
; 触发条件：长按定时器已弹过菜单（g_lwinLongOpened）、按下时菜单已开着（g_lwinStartOpen）、
; 或此刻前台就是菜单。只在前台确实是菜单类窗口时才发 Esc（别把 Esc 误发给目标程序）。
ScCloseStartIfCombo(fn := 0) {
    global g_lwinLongOpened, g_lwinStartOpen, g_lwinSeq
    longOpened := g_lwinLongOpened
    startOpen := g_lwinStartOpen
    g_lwinLongOpened := false
    g_lwinStartOpen := false
    fgStart := IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
    if (!(longOpened || startOpen || fgStart))
        return false
    if (fgStart)
        SendMenuEsc()
    seq := g_lwinSeq
    if (fn) {
        if (fgStart) {
            ; 菜单正在前台：等它真正关掉再执行组合键动作（非阻塞轮询，最多 700ms）
            t0 := A_TickCount
            SetTimer(() => ScComboWaitMenuThenRun(seq, fn, t0), -40)
            return true
        }
        ; 菜单还没到前台（工作线程的 Invoke 还在路上）：立刻执行动作，晚到的菜单由下面的 Guard 关掉
    }
    SetTimer(() => ScWinComboMenuGuard(seq), -180)
    SetTimer(() => ScWinComboMenuGuard(seq), -420)
    SetTimer(() => ScWinComboMenuGuard(seq), -600)
    SetTimer(() => ScWinComboMenuGuard(seq), -900)
    SetTimer(() => ScWinComboMenuGuard(seq), -1300)
    return true
}

; 慢按组合键时菜单正占着前台：等它真正关掉（前台不再是开始菜单/搜索面板）再执行组合键动作。
; 搜索面板 → 整屏菜单 有时要两次 Esc：每次轮询若前台还是菜单就再补一个 Esc。
ScComboWaitMenuThenRun(seq, fn, t0) {
    global g_lwinSeq
    if (seq != g_lwinSeq)
        return
    if IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr")) {
        if (A_TickCount - t0 < 700) {
            SendMenuEsc()
            SetTimer(() => ScComboWaitMenuThenRun(seq, fn, t0), -35)
            return
        }
    }
    fn.Call()
}

; 慢按组合键后，工作线程异步弹出的开始菜单/搜索面板可能晚一步才到前台：
; 每次只查「前台是不是开始菜单类窗口」，是就补一个 Esc 关掉；不重跑组合键动作
; （switchToXIADAN 等 toggle 类热键重跑会把刚切出来的窗口又最小化回去）。
; seq 与 g_lwinSeq 不同 = 期间用户又按过一次左Win（比如自己开菜单），直接作废。
ScWinComboMenuGuard(seq) {
    global g_lwinSeq
    if (seq != g_lwinSeq)
        return
    if IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
        SendMenuEsc()
}

; ============================================================
; 窗口管理热键定义
; ============================================================

; ----- 拦截 Shift+空格，防止误触全角/半角切换 -----
+Space::Return

; ----- Magic Keyboard 没有独立的 forward delete 键 -----
; Magic Keyboard 上标着 "delete" 的键在 Windows 就是 Backspace（向左删）。
; Shift + 该键 → 拦掉原始组合键，改发 Delete（向右删 / forward delete），
; 由 Deskflow 转发到 Mac。不带 ~ 前缀：必须消费掉 Shift+Backspace，
; 否则 Mac 上会既向左删又向右删，且会重新触发 auto-pairs 的输入法问题。
+Backspace::SendInput("{Delete}")

; ----- 应用程序快速切换热键 -----
; 统一走 WinCombo(key)：开始菜单/搜索面板占着前台时（左Win 被吞掉，见 *LWin 的 startOpen 分支），
; 由临时裸键热键（ScLwinTempDispatch）用同一个 key 调进来，两处逻辑只此一份。
#g::WinCombo("g")
#^g::WinCombo("^g")
#^e::WinCombo("^e")
#^d::WinCombo("^d") ; Win+Ctrl+D = 切到/打开 短剧播放器
#^x::WinCombo("^x") ; Win+Ctrl+X = 切到/打开 迅雷
#w::WinCombo("w")
#^b::WinCombo("^b")
#f::WinCombo("f") ; 异步派发：热键线程立刻返回，不长时间占住钩子
#^r::WinCombo("^r")
#Esc::WinCombo("Esc") ; Win+Esc = 运行 tide.py（原 #^f，2026-12-30 改）
#^f::WinCombo("^f") ; Win+Ctrl+F = 切换实时新闻（原左Win+D，2026-12-30 改）
#a::WinCombo("a") ; Win+A = 切回 WorkBuddy（原 Win+Esc，2026-12-29 改）
#c::WinCombo("c")
; （2026-12-30 热键重排：#d=字母提示点击 Shortcat（原 #+h）；#^f=切换实时新闻 switchTorealnews（原左Win+D）；#Esc=运行 tide.py（原 #^f）；#s=弹 Listary 不变）
#^t::WinCombo("^t")
#t::WinCombo("t")
#x::WinCombo("x")
#z::WinCombo("z")
#q::WinCombo("q")
#^w::WinCombo("^w")
#Space::WinCombo("Space") ; Win+空格 = 切到指南针（原 Win+A，2026-12-29 改）
#3::WinCombo("3")
#1::WinCombo("1")
#2::WinCombo("2")
#^s::WinCombo("^s")
#d::WinCombo("d") ; Win+D = 字母提示点击（Shortcat 式，见 ScStart 注释；原 #+h，2026-12-30 改）；keepStart=true：开始菜单开着时不关它，直接标菜单里的可点项（2026-12-31）

WinCombo(key) {
    switch key {
        case "g": MarkWinCombo(() => switchToChrome())
        case "^g": MarkWinCombo(() => switchToUseChrome())
        case "^e": MarkWinCombo(() => open_tbjl_bat())
        case "^d": MarkWinCombo(() => switchToShortDrama())
        case "^x": MarkWinCombo(() => switchToThunder())
        case "w": MarkWinCombo(() => switchToWechat())
        case "^b": MarkWinCombo(() => switchToryij())
        case "f": MarkWinCombo(() => RunAsync(switchToTHS, "ths"))
        case "^r": MarkWinCombo(() => openRiLi())
        case "Esc": MarkWinCombo(() => tide())
        case "^f": MarkWinCombo(() => switchTorealnews())
        case "a": MarkWinCombo(() => RunAsync(ActivateWorkBuddy))
        case "c": MarkWinCombo(() => switchToTL50())
        case "e": MarkWinCombo(() => openExplorer())
        case "^t": MarkWinCombo(() => moveRealnews())
        case "t": MarkWinCombo(() => switchToGBJC())
        case "x": MarkWinCombo(() => switchToXIADAN())
        case "z": MarkWinCombo(() => minimize_current_window())
        case "q": MarkWinCombo(() => set_current_window_to_top())
        case "^w": MarkWinCombo(() => ths_fenxi())
        case "Space": MarkWinCombo(() => switchToZNZ())
        case "3": MarkWinCombo(() => open_moniqi())
        case "1": MarkWinCombo(() => RunAsync(switch_ths_to_paiban, "paiban"))
        case "2": MarkWinCombo(() => RunAsync(switch_ths_to_fupan, "fupan"))
        case "^s": MarkWinCombo(() => ths_xiadie_yujin_confirm())
        case "s": LWinListary()
        case "d": MarkWinCombo(() => RunAsync(ScStart, "sc"), true)
    }
}

; 左Win 被吞掉（开始菜单/搜索/缩略图浮窗在前台，见 *LWin 的 startOpen 分支）期间，
; 物理 Win 没发给系统，AHK 逻辑上也不知道 Win 按着 → #w/#c/#x 等热键全都不触发，
; 字母只会打进搜索框（用户反馈：长按左Win 弹出系统菜单后 #w/#c/#x 全失效）。
; 解决：这段期间临时挂一批裸键（和 ^键）热键顶替对应的 # / #^ 热键，松手时全部卸掉。
;   · 裸 g / 裸 f 已被 ~g / ~*f 占用、^w 已被 SmartClose 占用，不在这里挂，
;     改在它们各自的处理器开头判断 g_lwinStartOpen && g_lwinHeld 转给 WinCombo（不破坏原热键）。
;   · 只操作本表里这些键（都是脚本里原本没有裸键/^键热键的），不会误关别的热键。
g_lwinTempKeysOn := false
ScLwinTempKeysOn() {
    global g_lwinTempKeysOn
    if (g_lwinTempKeysOn)
        return
    g_lwinTempKeysOn := true
    for k in ["w", "c", "e", "x", "a", "t", "z", "q", "1", "2", "3", "Space", "Esc", "s", "d"]
        try Hotkey(k, ScLwinTempDispatch.Bind(k), "On")
    for k in ["g", "e", "d", "x", "b", "r", "f", "t", "s"]
        try Hotkey("^" k, ScLwinTempDispatch.Bind("^" k), "On")
}
ScLwinTempKeysOff() {
    global g_lwinTempKeysOn
    if (!g_lwinTempKeysOn)
        return
    g_lwinTempKeysOn := false
    for k in ["w", "c", "e", "x", "a", "t", "z", "q", "1", "2", "3", "Space", "Esc", "s", "d"]
        try Hotkey(k, "Off")
    for k in ["g", "e", "d", "x", "b", "r", "f", "t", "s"]
        try Hotkey("^" k, "Off")
}
ScLwinTempDispatch(key, *) {
    WinCombo(key)
}

; ============================================================
; ★ f 键补救：手快时「f 先到、Win 后到」也要触发 #f
;
; 不碰 f，也不抢时序，直接用 #HotIf 把 Win 的按下事件吞掉。
;   · ~*f     裸 f 按下 → 置 g_winFPending := true，g_winFWindowMs 后自动失效。
;             ~ 前缀原样放行：零延迟、不拦键、输入法无感。
;   · $*LWin  只在 g_winFPending 为真时生效（#HotIf 条件为假时这个热键根本
;             不参与，Win 键原样走系统，Win+E / Win+L / Win+Tab 全不受影响）。
;             生效时把 Win 的按下整个吞掉、什么都不发 → 系统压根不知道 Win 按过，
;             自然没有开始菜单、没有灰屏；同时补一次 switchToTHS。
;
; 那个漏出去的 f（可能连按出好几个）：先用 UIA 确认焦点在输入框（SkUIAIsEdit），
;   是才发 Esc 把输入框清空（Backspace 只删一个字符，累积多个 f 删不干净；
;   Esc 在 WorkBuddy/多数输入框里等于清空/取消输入）；判不出来就不发
;   （Esc 在非输入框可能关弹窗/退全屏，宁可留个 f 也别乱发）。
;   每次补救都会往 d:\WinHistory.log 写一行「f→Win 间隔 xx ms」，方便调窗口。
; 误判窗口：g_winFWindowMs（默认 60ms）。打完字 60ms 内又按 Win 会被吞掉，
;           嫌窗口太大就调小，设 0 关闭整个补救。
; ============================================================
~*f:: {
    global g_winFPending, g_winFWindowMs, g_bareFTick, g_lwinStartOpen, g_lwinHeld, g_scActive
    ; 开始菜单开着、左Win 被吞掉期间：裸 f 顶替 #f（见 ScLwinTempKeysOn 说明；~*f 已占用不能另挂裸 f）
    if (g_lwinStartOpen && g_lwinHeld) {
        WinCombo("f")
        return
    }
    ; 字母提示层（#d）显示中：f 是标签字母，不触发 f→Win 补救
    if (g_scActive)
        return
    if (g_winFWindowMs <= 0)
        return
    if GetKeyState("LWin", "P") || GetKeyState("RWin", "P")   ; Win 已经按着 = 正常顺序，不用补救
        return
    if GetKeyState("Shift", "P") || GetKeyState("Ctrl", "P") || GetKeyState("Alt", "P")
        return
    g_bareFTick := A_TickCount
    g_winFPending := true
    SetTimer(DisarmWinF, -g_winFWindowMs)
}

DisarmWinF() {
    global g_winFPending
    g_winFPending := false
}

; ★ 2026-12-29：原来的「Win 按住期间 *f 兜底」已删除。
;   那个兜底是给旧写法（$*LWin 吞掉物理 Win down + 注入）打的补丁，经复现验证挡不住
;   主线程卡顿时的竞态；现在 ~*LWin 直接放行物理 Win down，AHK 钩子在 f 到达前就已知
;   Win 按下，#f 正常匹配，不再需要兜底（带周期卡顿复测 0/48 弹反馈中心）。

; 只有「裸 f 刚按下」这一小段窗口里，LWin 才被这个热键接管（吞掉）
#HotIf g_winFPending
$*LWin:: {
    global g_winFPending, g_bareFTick, g_winFWindowMs, g_lwinSwallowed
    g_winFPending := false
    g_lwinSwallowed := true      ; 按下被吞了：松开时 $*LWin Up 看到它直接放空，不补发任何键
    ; 故意不对 Win 发任何东西：系统看不到 Win 按下 → 不弹开始菜单、不灰屏

    ; 量一下 f→Win 的间隔，方便回头调 g_winFWindowMs（日志会被每次重载清空）
    interval := A_TickCount - g_bareFTick
    write("WinF补救: f→Win 间隔 " . interval . "ms（窗口 " . g_winFWindowMs . "ms）")

    ; 那一下（或几下）f 已经落进前台窗口了，能确认焦点在输入框里就清掉。
    ; ★ 必须先用 UIA 确认是编辑态：不是输入框的时候 Esc 可能关弹窗/退全屏，
    ;   乱发会误操作。判不了就不发（宁可留个 f，也别乱发）。
    ; ★ 用 Esc 而不是 Backspace：Backspace 只删最后一个字符，手快连按出多个 f
    ;   时删不干净；Esc 直接把输入框清空/取消输入。
    ; ★ Send 必须带 {Blind}：此刻 Win 物理上按着（只是被我们吞了，系统不知道），
    ;   非 blind 的 Send 会先补一个 LWin up、发完再补 LWin down，
    ;   那个 LWin down 会让系统认为 Win 被按过 → 松手就弹开始菜单。
    if SkUIAIsEdit() {
        KeyWait("f", "U T0.2")        ; 等物理 f 松开，避免 f-up 落在 Esc 之后
        Send("{Blind}{Escape}")
    }

    RunAsync(switchToTHS, "ths")
}
#HotIf


; ============================================================
; Win 键分工总览（2026-12-29 简化版，改 Win 相关热键前先看这里）
;   左Win（物理 LWin）：按下/松开都放行给系统，按下时补 F13 抑制松手弹开始菜单
;     · 轻点（不搭配其他键，按住 ≤ LWIN_TAP_MAX_MS=130ms） = 切换中英文输入法（松开时补发 LShift 轻敲）
;       ★ 例外：字母提示层（#d）开着时，轻点左Win = 关闭提示层，不切输入法（2026-12-31 用户要求）
;     · 长按（按住到 130ms，期间没按别的键） = 自动弹出系统开始菜单（不切输入法）
;     · 开始菜单开着时单按       = 原生关闭开始菜单（不切输入法）
;     · 左Win + 其他键           = 普通 Win 组合键照常
;     · 左Win + S                = 弹 Listary 搜索框（吞掉 S，发 ^!j；原左Win+D，2026-12-30 对调）
;     · 左Win/右Win + D          = 字母提示点击 Shortcat（原 #+h，2026-12-30 改；原生显示桌面被覆盖）
;     · 左Win/右Win + Ctrl + F   = 切换实时新闻 switchTorealnews（原左Win+D，2026-12-30 改）
;     · 左Win + F                = 切回同花顺 switchToTHS
;                                  （裸 f 后 60ms 内再按左 Win 也补救触发，仅左 Win）
;   右Win（物理 RWin）：
;     · 单按                     = 发 Esc（F13 抑制菜单 → RWin up → Esc）；长按无功能
;     · 右Win + 其他键           = 原生 Win 组合键照常
;     · 右Win + D                = 也触发 #d（Shortcat 字母提示点击；AHK 的 # 不分左右，原生显示桌面被覆盖）
;   其他 #X 热键左右 Win 通用（AHK 的 # 不分左右）。
;   ★ 开始菜单用系统原生 Ctrl+Esc（不再用双击左 Win；原「单按左 Alt」也已删除）。
; ============================================================


; ============================================================
; 左Win 设计（2026-12-29 简化版：删掉自装键盘钩子）
;   物理左 Win 的按下/松开都原样放行给系统（~*LWin 放行按下，不拦松开），
;   只在按下时补一次 F13 轻敲：系统认为按住 Win 期间按过别的键，松手就不会弹开始菜单。
;     · 轻点（≤130ms，期间没按别的键） = 松开时补发 LShift 轻敲，切换中英文输入法
;     · 长按（按住到 130ms，期间没按别的键）= 不用等松开，立刻自动弹出系统开始菜单
;     · 左Win + 其他键                  = 普通 Win 组合键照常（F13 已抑制松手弹菜单）
;     · 左Win + S                       = 弹 Listary（#s 里注入 LWin up 后发 ^!j）
;     · 左Win + D                       = 字母提示点击 Shortcat（2026-12-30 从 #+h 改来）
;     · 左Win + Ctrl + F                = 切换实时新闻 switchTorealnews（2026-12-30 从左Win+D 改来）
;     · 左Win + F                       = 切回同花顺 switchToTHS
;     · 开始菜单开着时按左 Win          = 原生关闭开始菜单，不切输入法
;   另：Ctrl+Esc 原生也能打开开始菜单（不再用双击左 Win）。
;   ★ 注意：f→Win 补救的 $*LWin（#HotIf g_winFPending）吞掉按下时置 g_lwinSwallowed，
;     松开时直接放空。
; ============================================================

LWIN_TAP_MAX_MS := 130     ; 左Win 轻点（切输入法）最长按住时长；超过按「长按」处理：打开开始菜单
g_lwinDownTick := 0
g_lwinHeld := false        ; 物理左Win是否正按着（Win+S 热键条件用）
g_lwinListaryFired := false ; 本次左 Win 按住是否已通过 Win+S 弹出 Listary
g_lwinSwallowed := false   ; 本次左 Win 按下被 #HotIf g_winFPending 的 $*LWin 吞掉，松开放空
g_lwinStartOpen := false   ; 按下左Win时开始菜单是否已经开着
g_lwinLongOpened := false  ; 本次长按是否已经由 130ms 定时器自动弹出了开始菜单
g_lwinInjecting := false   ; 正在补发 LWin up 等按键：忽略自己注入触发的 $*LWin Up
g_lwinPriorAtDown := ""    ; 按下左Win前的 A_PriorKey（用于判断按住期间是否又按过别的键）
g_lwinCombo := false       ; 本次左Win按住期间触发过 Win 组合热键（长按定时器不弹菜单）
g_lwinScTap := false       ; 提示层(#d)显示中按下左Win 收起了提示层：轻点松开只算关提示层，不补 LShift 切输入法
g_lwinScClosed := false    ; 本次左Win 按下时收起了提示层：随后按 d（#d）只算收起提示层，不再重开
g_lwinSeq := 0             ; 左Win 按下序号（每次 *LWin 按下 +1）：作废上一次组合键留下的「菜单晚到」兜底定时器

IsStartLikeWindow(h) {
    buf := Buffer(512, 0)
    DllCall("GetClassNameW", "Ptr", h, "Ptr", buf, "Int", 256)
    if (StrGet(buf, "UTF-16") != "Windows.UI.Core.CoreWindow")
        return false
    buf2 := Buffer(1024, 0)
    DllCall("GetWindowTextW", "Ptr", h, "Ptr", buf2, "Int", 512)
    ttl := StrGet(buf2, "UTF-16")
    return (ttl = "开始" || ttl = "启动" || ttl = "搜索" || ttl = "Start" || ttl = "Search")
}

; 开始菜单整屏窗口（StartMenuExperienceHost 的 CoreWindow，标题「启动」/「开始」/「Start」）。
; 长按左Win 弹出菜单时，前台往往是 SearchApp.exe 的「搜索」小窗（只有搜索框 + 2 个按钮），
; 固定磁贴、所有应用、最近添加等可点项都在这个整屏窗口的 UIA 树里。
; ★ Win11 的这个窗口 EnumWindows 枚举不到（不在普通顶层窗口层级里），只能从 UIA 桌面根元素的
;   子元素里找（IUIAutomation::GetRootElement vtable 5 → FindAll(TreeScope_Children=2)）。
; 没开着返回 0。
; 任务栏窗口句柄：主任务栏 Shell_TrayWnd + 副屏 Shell_SecondaryTrayWnd
ScTaskbarHwnds() {
    out := []
    for cn in ["Shell_TrayWnd", "Shell_SecondaryTrayWnd"] {
        h := DllCall("FindWindowW", "wstr", cn, "ptr", 0, "ptr")
        if (h)
            out.Push(h)
    }
    return out
}

ScFindStartMenuWindow() {
    ; ★ 不用 UIA 枚举桌面根元素的所有子窗口（IUIAutomation::FindAll(TreeScope_Children)）：
    ;   那会逐个跨进程询问所有顶层窗口的 UIA 提供者，实测 0.5~60 秒不等（某窗口的提供者不应答时会卡几十秒）；
    ;   期间主线程被卡死：热键全哑、LWin up 处理不了 → 左Win 卡在按下状态、#d 迟迟不出层。
    ;   Win11 的开始菜单整屏窗口是 StartMenuExperienceHost 的 CoreWindow（标题「启动」/「开始」/「Start」），
    ;   窗口对象常驻，只是关着时被 DWM cloak（DWMWA_CLOAKED=2）、开着时 =0 → FindWindow + cloak 判断，0ms。
    best := 0, bestA := 0
    for ttl in ["启动", "开始", "Start"] {
        h := DllCall("FindWindowW", "wstr", "Windows.UI.Core.CoreWindow", "wstr", ttl, "ptr")
        ; ★ 已 SW_HIDE 的菜单窗口 cloak=0 但 IsWindowVisible=0（点任务栏/托盘箭头后可能残留），
        ;   只判 cloak 会误把它当开着的开始菜单，抢走托盘溢出浮窗的自动高亮
        if (!h || ScWinCloaked(h) || !DllCall("IsWindowVisible", "ptr", h, "int"))
            continue
        rc := Buffer(16, 0)
        a := 0
        if DllCall("GetWindowRect", "ptr", h, "ptr", rc, "int")
            a := (NumGet(rc, 8, "int") - NumGet(rc, 0, "int")) * (NumGet(rc, 12, "int") - NumGet(rc, 4, "int"))
        if (a > bestA)
            best := h, bestA := a
    }
    if (best)
        return best
    ; 兜底：前台本身就是开始菜单类窗口（如只开了搜索面板）→ 用前台
    fg := DllCall("GetForegroundWindow", "ptr")
    if (fg && IsStartLikeWindow(fg) && !ScWinCloaked(fg))
        return fg
    return 0
}

; 窗口是否被 DWM cloak（UWP/CoreWindow 关着时 IsWindowVisible 仍为 true，只能用 cloak 判断实际可见性）
ScWinCloaked(h) {
    c := 0
    if (DllCall("dwmapi\DwmGetWindowAttribute", "ptr", h, "uint", 14, "int*", &c, "uint", 4) = 0)
        return c != 0
    return false
}

; ★ LWin 按下统一走 *LWin（吞掉，不直接放行）：
;   1) 任务栏缩略图浮窗开着 / 开始菜单开着：吞掉、什么都不补发 ——
;      · 补发 LWin down 会让系统把缩略图浮窗/开始菜单关掉，随后 #d 根本没东西可标；
;      · 但吞掉后系统不知道 Win 按着，#d 热键不触发（D 还会漏成文字打进搜索框），
;        所以这里临时挂裸键热键顶替 # / #^ 组合键（含 d 标菜单项，见 ScLwinTempKeysOn），松手时卸掉；
;      置 g_lwinStartOpen=true，松手走 $*LWin Up 的 startOpen 分支（配了组合键不关提示层）。
;   2) 其它：补发 LWin down 放行给系统（原生 Win 组合键照常），再发 F13 防松手弹开始菜单。
;   （曾用 #HotIf 变体区分，实测会让 AHK 钩子把后续按键卡住：Esc 关不掉菜单、#d 不触发 —— 别再用。）
*LWin:: {
    global g_lwinHeld, g_lwinDownTick, g_lwinSwallowed, g_lwinStartOpen, g_lwinLongOpened, g_lwinInjecting, g_lwinPriorAtDown, g_lwinCombo, LWIN_TAP_MAX_MS, g_lwinSeq, g_lwinScTap, g_lwinScClosed
    global g_scActive
    if (g_lwinSwallowed || g_lwinHeld || g_lwinInjecting) {   ; 长按自动重复/自己注入：忽略
        return
    }
    g_lwinHeld := true
    g_lwinSeq += 1
    g_lwinDownTick := A_TickCount
    g_lwinPriorAtDown := A_PriorKey
    g_lwinLongOpened := false
    g_lwinCombo := false
    g_lwinScTap := false
    g_lwinScClosed := false
    if (g_scActive) {
        ; 字母提示层（#d）显示中按左Win：左Win 就是 Win 组合键修饰键（用户要求：按住左Win 再按任何键都算 Win 组合键，
        ; 不能只认目前用到的 # 组合键）。直接收起提示层（ScClose 会停掉 InputHook，否则它优先于热键吃键），
        ; 然后照常把左Win 放行给系统 → 后续 Win+任意键 走脚本 # 热键 / 系统原生 Win 组合键，与平时完全一致，
        ; 以后新增 Win 组合键也不用改这里。左Win 不再用于左键点击标签（右键仍是 Ctrl+字母）。
        ScClose(true)
        g_lwinScTap := true
        g_lwinScClosed := true
    }
    if (ScThumbFlyoutVisible() || IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))) {
        g_lwinStartOpen := true
        ; 吞掉左Win 期间挂临时裸键热键顶替 # / #^ 组合键（含 d = 标菜单项，见 ScLwinTempKeysOn）
        ScLwinTempKeysOn()
        return
    }
    SendInput "{Blind}{LWin down}"
    g_lwinStartOpen := false
    ; F13 是无绑定功能键：让系统认为按住 Win 期间按过别的键，松手不弹开始菜单
    SendInput "{Blind}{F13}"
    ; 按住到 130ms 还没松开（且期间没按别的键）就自动弹开始菜单，不用等松开
    SetTimer(OnLWinLongHold, -LWIN_TAP_MAX_MS)
}

; （原 ScOnSwallowedD 已被通用临时热键 ScLwinTempKeysOn 取代：裸 d 经 ScLwinTempDispatch → WinCombo("d")）

; 任务栏缩略图浮窗是否正显示
ScThumbFlyoutVisible() {
    th := DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr")
    return th && DllCall("IsWindowVisible", "ptr", th, "int")
}

AnyOtherKeyDown() {
    ; 按住左Win期间是否还有别的键按着（组合键判定；排除左Win 0x5B 和注入的 F13 0x7C）
    Loop 254 {
        vk := A_Index
        if (vk = 0x5B || vk = 0x7C)
            continue
        if ((DllCall("GetAsyncKeyState", "Int", vk, "Short") >> 15) & 1)
            return true
    }
    return false
}

OnLWinLongHold() {
    global g_lwinHeld, g_lwinLongOpened, g_lwinStartOpen, g_lwinListaryFired, g_lwinSwallowed, g_lwinPriorAtDown, g_lwinCombo, g_scActive, g_lwinInjecting, g_lwinRestoreT0, g_lwinRestoreTries
    if (!g_lwinHeld || g_lwinLongOpened || g_lwinStartOpen || g_lwinListaryFired || g_lwinSwallowed || g_lwinCombo) {
        return
    }
    ; 字母提示层（#d）开着/正在打开：长按左Win 只关闭提示层，不弹开始菜单、不切输入法
    ; （提示层显示中按住左Win+字母是右键点击，这条路径不挂长按定时器；万一撞上也不关）
    if (g_scActive) {
        if (!g_scWinDown)
            ScClose(true)
        return
    }
    ; 期间按过别的键 = 组合键，不弹开始菜单（按住中看 AsyncKeyState；已松开的看 A_PriorKey 是否变化）
    pk := A_PriorKey
    if (pk != "" && pk != "LWin" && pk != g_lwinPriorAtDown) {
        return
    }
    if AnyOtherKeyDown() {
        return
    }
    ; 上次点任务栏项把开始菜单 CoreWindow 留在 SW_HIDE：先还原它，此时菜单已经打开，别再发 Ctrl+Esc 把它切关
    if (ScUnhidePendingStart()) {
        g_lwinLongOpened := true
        return
    }
    g_lwinLongOpened := true
    ; ★ 打开开始菜单必须零阻塞：纯按键注入，主线程立刻返回（不阻塞热键/钩子）。
    ;   1) 先补 LWin up 释放系统 Win 状态（否则 Ctrl+Esc 会变成 Win+Ctrl+Esc，无效），再 Ctrl+Esc 打开开始菜单；
    ;   2) 30ms 后由 OnLWinLongHoldRestore 补 LWin down + F13 恢复 Win 按下状态（否则慢按 Win+空格 等热键不触发）。
    ;      注意不能和 Ctrl+Esc 塞进同一条 SendInput：LWin down 太早生效会让系统把 Ctrl+Esc 当成
    ;      Win+Ctrl+Esc 丢掉 → 菜单时开时不开（实测竞态）。
    ; ★ 踩过的坑（别再走）：
    ;   · 主线程同步 UIA Invoke 点任务栏「开始」按钮：跨进程阻塞 0.03~2s → 热键排队 = 慢按组合键延迟；
    ;   · CreateThread + CallbackCreate "F" 开工作线程跑 UIA：在非 AHK 线程执行脚本代码破坏 AHK 堆 →
    ;     0xc0000374 堆损坏崩溃（实测崩过一次）；
    ;   · 另起 AHK 子进程当助手：偶发秒退、退出码 5，脚本一行不跑。
    ; ★ 两条 SendInput 之间不 Sleep：Sleep 会泵消息让 $*LWin Up 线程插进来，
    ;   两次 Ctrl+Esc 互相抵消（菜单最终不开）。输入队列本身按序处理 LWin up → Ctrl+Esc。
    g_lwinInjecting := true
    SendInput "{Blind}{LWin up}"
    SendInput "{Ctrl down}{Esc down}{Esc up}{Ctrl up}"
    g_lwinInjecting := false
    g_lwinRestoreT0 := A_TickCount
    g_lwinRestoreTries := 0
    ; ★ 不能固定 5ms 后就补 LWin down：Ctrl+Esc 打开菜单是异步的，补太早会把还没生效的
    ;   Ctrl+Esc 冲掉（表现就是「按住 1.5s 都不弹、松手才弹」）。轮询等菜单真出现再补。
    SetTimer(OnLWinLongHoldRestore, 15)
}

g_lwinRestoreT0 := 0
g_lwinRestoreTries := 0

OnLWinLongHoldRestore() {
    global g_lwinHeld, g_lwinLongOpened, g_lwinInjecting, g_lwinRestoreT0, g_lwinRestoreTries, g_scUnhideRetry
    if (!g_lwinHeld || !g_lwinLongOpened) {
        SetTimer(OnLWinLongHoldRestore, 0)
        return          ; 期间已经松手或触发了组合键
    }
    ; 一开始就排自动高亮等待（内部自己等菜单到前台，最多 900ms），
    ; 不等本函数 400ms 兜底结束，缩短「长按 → 出字母」的延迟
    ScLongHoldAutoHlSchedule()
    menu := IsStartLikeWindow(DllCall("GetForegroundWindow", "ptr"))
    ; 菜单没出来且已过 180ms：补发一次 Ctrl+Esc（只重试一次）
    if (!menu && A_TickCount - g_lwinRestoreT0 >= 180 && g_lwinRestoreTries < 1) {
        g_lwinRestoreTries += 1
        g_lwinInjecting := true
        SendInput "{Ctrl down}{Esc down}{Esc up}{Ctrl up}"
        g_lwinInjecting := false
    }
    ; 菜单出现了，或 400ms 兜底超时：补 LWin down + F13 恢复 Win 按下状态
    if (!menu && A_TickCount - g_lwinRestoreT0 < 400)
        return
    SetTimer(OnLWinLongHoldRestore, 0)
    g_lwinInjecting := true
    SendInput "{Blind}{LWin down}{F13}"
    g_lwinInjecting := false
    ; Ctrl+Esc 已解开 DWM cloak 后，清掉上次点任务栏项留下的 SW_HIDE（否则菜单不画出来）
    g_scUnhideRetry := 0
    ScUnhideStartAfterCtrlEsc()
}


$*LWin Up:: {
    global g_lwinDownTick, g_lwinHeld, g_lwinListaryFired, g_lwinSwallowed, g_lwinStartOpen, g_lwinLongOpened, g_lwinInjecting, LWIN_TAP_MAX_MS, g_scActive, g_lwinCombo
    global g_lwinScTap
    SetTimer(OnLWinLongHoldRestore, 0)   ; 已松手：不再补注入 LWin down / 重试 Ctrl+Esc
    if (g_lwinInjecting) {
        return
    }
    ; 卸掉「吞掉 LWin 时顶替 # / #^ 组合键」的临时热键（没挂也无妨）
    ScLwinTempKeysOff()
    ; ★ 补住 130ms 定时器与 LWin Up 的竞态：按住刚过 130ms 时 AHK 定时器可能被
    ;   其它定时器/UIA 调用拖慢几毫秒，LWin Up 先到 → OnLWinLongHold 看到 held=0 直接放弃，
    ;   只能靠系统原生 Win 松开弹菜单（用户看到「按着不弹、放开才弹」）。
    ;   补发 LWin up 之前先补判一次：纯长按且已超过 130ms 就直接走长按弹菜单。
    if (!g_lwinLongOpened && !g_lwinCombo && !g_lwinStartOpen && !g_lwinSwallowed
        && !g_lwinListaryFired && g_lwinHeld && (A_TickCount - g_lwinDownTick >= LWIN_TAP_MAX_MS)) {
        upk := A_PriorKey
        if ((upk = "" || upk = "LWin" || upk = "LWin Up" || upk = "F13") && !AnyOtherKeyDown()) {
            OnLWinLongHold()
            g_lwinHeld := false   ; 让 -5ms 的 OnLWinLongHoldRestore 直接返回，不再注入 LWin down
        } else {
        }
    }
    ; 显式补发 LWin up：长按自动重复后物理松开时，系统可能仍认为 Win 按着，
    ; 之后再按 H 会变成 Win+H 打开听写。无条件补一次，确保系统/AHK 都清掉 Win 按下状态。
    SendInput "{Blind}{LWin up}"
    if (g_lwinSwallowed) {
        g_lwinSwallowed := false
        g_lwinHeld := false
        return
    }
    if (g_lwinListaryFired) {
        g_lwinListaryFired := false
        g_lwinHeld := false
        return
    }
    if (g_lwinLongOpened) {          ; 长按定时器已经弹出了开始菜单：松手不做任何补发
        g_lwinLongOpened := false
        g_lwinHeld := false
        ; ★ 只有「纯长按」（按住期间没按别的键）且菜单没在前台时才补 Ctrl+Esc 兜底（Ctrl+Esc 注入失败时）。
        ;   长按期间按了组合键（如 Win+E）：菜单是 130ms 长按弹的，Explorer 是组合键打开的并已接管前台，
        ;   松手时前台不是菜单 → 以前会误判「菜单没开出来」再补一个 Ctrl+Esc，把刚关掉的菜单又打开
        ;   = 用户看到的「Win+E 后松手系统菜单没收回」（偶发：只在按住超过 130ms 时）。
        pk := A_PriorKey
        pure := (pk = "" || pk = "LWin" || pk = "LWin Up" || pk = "F13")
        ; 长按期间按了别的键、且不是本脚本的热键（如 Win+E 开资源管理器、Win+R）：
        ; 菜单是长按弹出来的并一直占着前台，Explorer 开在菜单后面，系统不会自己收菜单 →
        ; 松手时补一个 Esc 把菜单收掉（用户看到的就是「Win+E 后松手菜单没收回」）。
        ; 本脚本的热键（#c/#x…）走 MarkWinCombo，早已关掉菜单并切好窗口，这里 fg 不是菜单就不会发。
        if (!pure) {
            if (!g_scActive && IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr")))
                SendMenuEsc()
            return
        }
        ; 提示层正开在开始菜单上（#d 标菜单项，真菜单被藏起来换成快照）：别动
        if (g_scActive)
            return
        ; ★ 纯长按：菜单要保持打开。但松手时补发的 LWin up 会被 shell 当成「又按了一下 Win」，
        ;   把刚弹出的菜单关掉（多数时候如此；旧代码是等 50ms 再看一眼、不在就补 Ctrl+Esc，
        ;   撞上「菜单还没被关掉」的瞬间就漏补 → 用户看到的就是「长按左Win 菜单不弹/闪一下就没了」）。
        ;   → 松手后每 6ms 盯 60ms：菜单一掉立刻 Ctrl+Esc 重开（最多 3 次），菜单稳住 60ms 才算成功。
        Loop 3 {
            t0 := A_TickCount
            closed := false
            while (A_TickCount - t0 < 60) {
                ; 自动高亮（快照模式）已经或正在把真菜单 SW_HIDE 起来画图 —— 这不是菜单掉了，
                ; 绝不能补 Ctrl+Esc（会把菜单切关 = 用户看到的「闪一下」）
                if (g_scActive && g_scStartMenu) {
                    ScRehideStartMenu()
                    ScLongHoldAutoHlSchedule()
                    return
                }
                if !IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr")) {
                    closed := true
                    break
                }
                Sleep 6
            }
            if (!closed) {
                ScLongHoldAutoHlSchedule()
                return
            }
            SendInput "{Ctrl down}{Esc down}{Esc up}{Ctrl up}"
            ; 等菜单重新到前台（最多 250ms）再进入下一轮稳定性检查
            t1 := A_TickCount
            while (A_TickCount - t1 < 250 && !IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr")))
                Sleep 6
        }
        ScLongHoldAutoHlSchedule()
        return
    }
    g_lwinHeld := false
    startOpen := g_lwinStartOpen
    g_lwinStartOpen := false
    if (startOpen) {
        ; 提示层开在开始菜单上时：只有「纯轻点左Win」（没配组合键，如 Win+D）才收起提示层；
        ; Win+D 的 Win 松开不能关（那一下刚把提示层打开）
        if (g_scActive && !g_lwinCombo) {
            ScClose(true)
            return
        }
        ; 没开提示层的纯轻点：开始菜单/缩略图浮窗的 LWin 按下被我们吞掉了（系统没收到），
        ; 这里补一个 Esc 把菜单/浮窗关掉，跟原生「点一下 Win 关菜单」一致
        if (!g_scActive && !g_lwinCombo && (A_PriorKey = "LWin" || A_PriorKey = "LWin Up"))
            SendMenuEsc()
        return
    }
    dur := A_TickCount - g_lwinDownTick
    if (dur < 0 || dur > 3000)
        dur := 0
    ; 期间没按过别的键且是轻点：补发 LShift 轻敲切换中英文输入法
    if (A_PriorKey = "LWin" && dur <= LWIN_TAP_MAX_MS) {
        ; 字母提示层（#d）开着/正在打开：左Win 轻点 = 关闭提示层，不切输入法（2026-12-31 用户要求）
        if (g_scActive) {
            ScClose(true)
            return
        }
        ; 提示层显示中按下左Win：按下时已 ScClose 收起提示层 → 轻点松开只算关提示层，不补 LShift 切输入法
        if (g_lwinScTap) {
            g_lwinScTap := false
            return
        }
        SendInput "{Blind}{LShift down}"
        Sleep 40
        SendInput "{Blind}{LShift up}"
    }
}

; ============================================================
; 右Win 单按 = 发 Esc（2026-12-21 改）
;   · 物理 RWin 按下/松开都拦下来，自己补发 RWin down/up
;   · 纯单按（没按别的键，不看时长）：
;       先补一次 F13 轻敲（让系统认为按过别的键 -> 松手不弹开始菜单），
;       再补 RWin 松开，然后发 Esc
;       ★ 抑制开始菜单绝不能用修饰键：
;         · Shift 轻敲 = 本机微软拼音/五笔的「中英文切换」，用了每按右 Win 就切输入法。
;         · Ctrl 轻敲 = 本机「单按 Ctrl→Esc」，经 Deskflow 到 Mac 还会双重 Esc。
;         F13 是无绑定功能键，只用来打断开始菜单，不切输入法、不触发 Esc。
;   · 2026-12-22：删掉「长按 >150ms 弹 Listary」——Listary 改由「左 Win+S」呼出（2026-12-30 与 D 对调，见下方）。
;     2026-12-30 起 #d 全局改为 Shortcat 字母提示点击，右 Win+D 也走该热键（原生显示桌面被覆盖）。
;   · 组合键（RWin+E 等）/ 开始菜单开着：只补发 RWin 松开，照普通 Win 键
; ============================================================

LISTARY_HOTKEY := "^!j"    ; 发给 Listary 的热键：^=Ctrl !=Alt j=J（Listary 里「显示 Listary」设成 Ctrl+Alt+J）
                           ; ★ 不带 {Blind}：物理 Win 按着时 Blind 会保留 Win 状态，发 l 会变成 Win+L 锁屏（踩过）。
                           ; ★ 用 J 不用 L：万一 Win 状态残留，Win+J 无系统绑定，不会锁屏；Win+L 是锁屏。

g_rwinDownTick := 0
g_rwinStartOpenAtDown := false
g_rwinHeld := false
g_rwinInjecting := false
g_rwinPriorKey := ""              ; 按下 RWin 那一刻的 A_PriorKey（基线，判断期间有没有按别的键）

$*RWin::{
    global g_rwinStartOpenAtDown, g_rwinHeld, g_rwinInjecting, g_rwinPriorKey
    if (g_rwinInjecting || g_rwinHeld)
        return
    g_rwinHeld := true
    g_rwinPriorKey := A_PriorKey
    g_rwinStartOpenAtDown := IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
    g_rwinInjecting := true
    SendInput "{Blind}{RWin down}"
    g_rwinInjecting := false
}

$*RWin Up::{
    global g_rwinStartOpenAtDown, g_rwinHeld, g_rwinInjecting, g_rwinPriorKey, g_scActive
    if (g_rwinInjecting)
        return
    if (!g_rwinHeld)
        return
    g_rwinHeld := false
    g_rwinInjecting := true
    ; 组合键 / 开始菜单本来开着 -> 当普通 Win 键，只补发松开
    if (g_rwinStartOpenAtDown || (A_PriorKey != g_rwinPriorKey && A_PriorKey != "RWin")) {
        SendInput "{Blind}{RWin up}"
            g_rwinInjecting := false
        return
    }
    ; 纯单按：F13 轻敲（抑制开始菜单）-> RWin 松开 -> Esc
    SendInput "{Blind}{F13 down}"
    Sleep 40
    SendInput "{Blind}{F13 up}"
    Sleep 40
    SendInput "{Blind}{RWin up}"
    Sleep 40
    if (g_scActive) {
        ; 字母提示层（Shortcat）显示中：右Win 单按 = Esc，直接收起（连高亮中的右键菜单一起关掉）。
        ; 注入的 Esc 在 $*RWin Up 热键线程里收不到自己的 InputHook（同 Ctrl 轻敲，2026-12-30）。
        ScClose(true)
    } else {
        SendInput "{Esc}"
    }
    g_rwinInjecting := false
}


; ============================================================
; 左Alt：2026-12-23 起本脚本不再拦截，恢复系统原生行为（Alt+Tab / Alt+F4 / Alt+1/2/3 等组合键照常）。
;   · 原「单按左 Alt 弹开始菜单」已删除（含 tl50 系统菜单模式取消 LAltCancelTl50Menu 和兜底重试 LAltRetryStartMenu）：
;     无菜单栏窗口(tl50 / xiadan 等)按 Alt 会进入系统菜单模式吃掉注入的 Win 点击，要逐个程序特殊处理太麻烦。
;   · 开始菜单用系统原生 Ctrl+Esc。
; ============================================================


; ============================================================
; 左Win+S = 弹 Listary 搜索框（2026-12-22 原为左Win+D；2026-12-30 与 左Win+D 对调）
;   · 用 #HotIf g_lwinHeld 限定：只有【左 Win 物理按着】时 #s 热键才生效。
;     ★ 必须用 #s（Win+S 组合热键），不能用裸 s：脚本注入了 {Blind}{LWin down}，
;       AHK 逻辑上 Win 是按着的，裸 s 要求无修饰键、根本不触发（2026-12-22 踩过）。
;     #s 触发时吞掉 S（不传给系统），原生 Win+S「系统搜索」在左 Win 期间不会触发。
;   · 右 Win 按着时 #HotIf 条件为假 -> #s 不生效，S 正常传给系统 -> 右 Win+S 保持原生「系统搜索」。
;   · 流程：注入 LWin up（松开 Win，让 Listary 能收到 ^!j）-> 发 ^!j 弹出
;     -> 置 g_lwinListaryFired，$*LWin Up 里直接返回不补发 LShift。
;   · ★ 不要加「前台是 Listary 就先 Esc」的预处理：实测手动 Ctrl+Alt+J 每次都能弹，
;     那段多余 Esc 反而导致「按 Esc 关掉后 Win+S 不弹」（关掉后 Listary 隐藏窗口仍在前台，
;     多余 Esc 破坏状态，紧跟的 ^!j 失效）。2026-12-22 踩过。
;   · ★ 为什么先松开 Win：历史实测 Win 按着时发 ^!j，系统当成 Win+Ctrl+Alt+J，
;     Listary 的 RegisterHotKey 匹配不上（收不到 WM_HOTKEY）。
;   · ★ 不用 WinExist("ahk_exe Listary.exe") 判断搜索框：Listary 常驻有隐藏窗口，
;     前台没搜索框时也返回句柄；要用前台进程名 WinGetProcessName("A")。
; ============================================================
; ★ 2026-12-29：条件用 g_lwinHeld（~*LWin / $*LWin Up 维护；按下时已补 F13，松手不弹菜单）。
#HotIf g_lwinHeld
; 左Win 按住期间系统自动重复发送的 Win 按下事件：吞掉不传给系统，
; 否则长按自动弹出开始菜单后，松手那一下会被系统当成 Win 点击把菜单关掉（再被补开，多弹一次）。
$*LWin:: return
; 2026-12-30：左Win+D 已取消（改为全局 #d = Shortcat 字母提示点击）；切换实时新闻移到全局 #^f
#s::LWinListary()
#HotIf

; 左Win+S 的实际动作（#s 和开始菜单开着时被吞掉左Win后的临时裸 s 共用）
LWinListary() {
    global g_lwinHeld, g_lwinListaryFired, g_lwinCombo, g_scActive
    ; 必须是左 Win 按住（右 Win+S 不拦截，交给系统原生搜索）
    if (!g_lwinHeld)
        return
    g_lwinCombo := true
    g_lwinListaryFired := true
    ; 字母提示层（#d）显示中按 Win+S：先收起提示层再弹 Listary
    if (g_scActive)
        ScClose(true)
    ; 慢按 Win+S（左Win 按久了才按 S）：长按定时器已经/正在弹出开始菜单，先把它关掉，
    ; 否则 Listary 弹出来后开始菜单还留在后面（不阻塞，晚到的菜单由 ScWinComboMenuGuard 兜底）
    ScCloseStartIfCombo()
    ; 松开 Win（让 Listary 收到 ^!j）；按下时已补过 F13，松手不会弹开始菜单
    SendInput "{Blind}{LWin up}"
    Sleep 50
    SendInput LISTARY_HOTKEY
    Sleep 200
    ; 主动复位，避免依赖物理松手事件（物理松手时 $*LWin Up 会因 g_lwinListaryFired 直接返回）
    g_lwinHeld := false
}


; Win+A 切回 WorkBuddy（2026-12-29 从 Win+Esc 改过来；2026-12-24 加固 v3：SetWindowPos 强制提到 TOPMOST 最顶）
; 现场日志(15:46:14)证实热键触发且 WinActivate 报成功、前台已是 WorkBuddy，
; 但屏幕上 tl50 仍盖着它 —— WorkBuddy/tl50/TLBrowser 都是 TOPMOST，WinActivate 只设前台
; 活动窗口，不保证把它提到置顶带最上层。故先用 SetWindowPos(HWND_TOPMOST) 强制提到最顶。
; 2026-12-24 19:20：原来同步执行 + Sleep 350，会占住热键线程 → 改 RunAsync。
; 2026-12-24 19:30：延迟复采里的「强切回」整个去掉 —— 100ms 版本实测再没触发过抢回，
;   之前 350ms 版本里那些「被抢回」其实大多是用户自己快速按 Win+F 切到同花顺被误判。
;   WinActivate + WinSetAlwaysOnTop 是同步完成的，正常路径不需要延迟补刀；
;   现在延迟复采和观察定时器都删了，激活完即结束。
ActivateWorkBuddy() {
    hwnd := WinExist("WorkBuddy AI")
    if !hwnd {
        Run("D:/Program Files/WorkBuddyAI/WorkBuddyAI.exe")
        return
    }
    if (WinGetMinMax("ahk_id " hwnd) == -1)
        WinRestore("ahk_id " hwnd)
    ; 强制把 WorkBuddy 提到 TOPMOST 带最上层，压过 tl50/TLBrowser
    ; 用内置 WinSetAlwaysOnTop（等价 SetWindowPos HWND_TOPMOST），避免 DllCall 传 -1 报 Invalid arg type
    WinSetAlwaysOnTop(true, "ahk_id " hwnd)
    try WinActivate("ahk_id " hwnd)
    WinWaitActive("ahk_id " hwnd,, 0.2)
}

; ----- 同花顺遮罩控制热键 -----
^1::CreateOverlays
^2::DestroyOverlays
^3::minimize_some_windows

; ----- 窗口位置控制热键 -----
^+h::move_current_window_to_left
^+l::move_current_window_to_right
#+f::MarkWinCombo(() => fullscreen_current_window())

; ============================================================
; Ctrl+J / Ctrl+K → 下 / 上 方向键；Ctrl+H / Ctrl+L → 左 / 右 方向键
;
; 为什么要「抬 Ctrl → 发键 → 还原」：
;   热键触发时 Ctrl 逻辑上按着，直接发 Down 应用会收到 Ctrl+↓
;   （编辑器里是「跳到下一段」），所以必须抬起来再还原。
;
; 【重要】GetKeyState(..., "P") 会被本脚本自己注入的按键改变（实测：
;   Send "{LCtrl down}" 后 P=1，Send "{LCtrl up}" 后 P=0）。所以物理状态
;   必须在注入任何 up/down 之前一次性读出来，注入之后再读就不准了。
;
; 为什么要把 Ctrl+J/K 计入「用过」：
;   还原时注入的 LCtrl down 会把 A_PriorKey 改写成 LControl（本脚本靠
;   A_PriorKey 判断「修饰键轻敲 = Esc」）。这跟按住期间按了别的键是同一类
;   「不是轻敲」的情况，统一并入 repeated 标记。
;
; 抬/按 Ctrl 全部用 SendLevel 1 注入，不会回头触发本脚本的 Ctrl 热键，
; 也就不会打乱 g_mouseUsed / repeated 之类的状态。
; ============================================================

^j::SendArrowKey("Down")
^k::SendArrowKey("Up")
^h::SendArrowKey("Left")
^l::SendArrowKey("Right")

SendArrowKey(key) {
    global g_capsHeld, g_capsRepeated, g_ctrlRepeated, g_injCtrlUpN, g_injCtrlDownN

    ; ★ 注入前先把计数器清零。
    ; 原因：注入的 LCtrl up/down 本来会被脚本自己的 $~*LCtrl 热键收到并 -1 抵消，
    ; 但如果那一次注入根本没产生事件（典型：前台是管理员权限窗口，普通权限的
    ; SendInput 会被 UIPI 挡掉），计数器就会永久 +1 残留，之后每次按 Ctrl 都被
    ; 当成「注入事件」吃掉 —— 表现就是「按 Ctrl 不发 Esc，过一会儿又好了」。
    ; 清零保证最多只残留一次，不会越攒越多（日志里曾连吃 5 次、卡了 3 分钟）。
    g_injCtrlUpN := 0
    g_injCtrlDownN := 0

    ; 注入之前读物理状态（CapsLock 注入的那个 LCtrl 用 g_capsHeld 兜住）。
    ; 只有会重新按下 LCtrl 时才需要标记：纯右 Ctrl 不涉及「轻敲 = Esc」。
    restoreL := (g_capsHeld || GetKeyState("LCtrl", "P"))
    restoreR := GetKeyState("RCtrl", "P")
    if restoreL {
        ; 置位到当前按住的那个修饰键的「用过」标记，等价于「按了其他键」。
        ; g_capsHeld 为真说明是 CapsLock 注入的 Ctrl；否则是物理左 Ctrl。
        if g_capsHeld
            g_capsRepeated := true
        else
            g_ctrlRepeated := true
    }

    SendLevel 1
    ; 1) 抬起逻辑上的 Ctrl（先登记，让 $~*LCtrl Up 把自己注入的这一次吃掉）
    if restoreL {
        g_injCtrlUpN += 1
        Send "{Blind}{LCtrl up}"
    }
    if restoreR
        Send "{Blind}{RCtrl up}"
    ; 2) 发方向键：此刻 Ctrl 是抬起的，应用收到的是纯 ↓ / ↑
    Send "{Blind}{" key "}"
    ; 3) 按回去，同样先登记，让 $~*LCtrl 别把它当成新的按下
    if restoreL {
        g_injCtrlDownN += 1
        Send "{Blind}{LCtrl down}"
    }
    if restoreR
        Send "{Blind}{RCtrl down}"
}

; ============================================================
; 页面滚动键：gg → 滚到最上，G → 滚到最下
;
; 只在「非编辑态」生效：焦点在输入框/文本框里时完全不动作，
; 所以正常打字（包括打出 gg / G / 拼音 gg）不受任何影响。
;
; 实现要点：
;  1) 用 ~ 前缀，物理按键原样放行 —— 不拦键、不加延迟、不丢字符。
;  2) gg 靠两次 g 的时间差判断（默认 400ms 内算一次连击）。
;  3) 编辑态判断分两条路：
;       - 原生控件看 ClassNN（Edit / RichEdit / Scintilla …）
;       - Chromium / Electron（WorkBuddy、Chrome、VS Code…）整块页面只有一个
;         Chrome_RenderWidgetHostHWND，内部是 HTML，ClassNN 永远是空，
;         只能问 UIA：焦点元素 ControlType 是 Edit(50004) / ComboBox(50003)
;         就算编辑态。（实测 WorkBuddy：输入框=50004，页面正文=50030）
;  4) 滚动发的是鼠标滚轮，不是 Ctrl+Home/Ctrl+End：
;     滚轮只滚动、没有副作用（Ctrl+End 在 Excel 里会跳到最后一个单元格），
;     而且滚轮滚的是「鼠标底下那块可滚动区域」，不依赖焦点落在哪个滚动容器上。
;
;  ★ 绝对不要为了消掉 G 的 Shift 去注入 {LShift up}/{LShift down}。
;    实测踩过坑：用户松手比注入 down 快，Shift 就永久卡在按下状态，
;    之后点击会选中文字、打字变大写，整个编辑功能废掉。
;    正确做法是 KeyWait 等物理 Shift 自己松开，全程不碰键盘状态。
;
; ------------------------------------------------------------
; 【已知现象】资源管理器里"第一次按字母会叮一声" —— 与脚本无关，不用再查脚本
;
; 现象：
;   Win+E 新开一个资源管理器窗口 → 点中某个文件/文件夹 → 第一次按 gg 或 G
;   （按 r、x 等任何字母也一样）会"叮"响一声；响过之后接着按就不响了。
;   如果先点一下文件列表的**空白处**再按字母，则完全不响。
;   gg / G 的滚动功能本身是正常生效的。
;
; 原因（实测确认，不是 Listary、也不是本脚本）：
;   这是 Explorer 自己的「快速定位」(type-ahead)。文件列表里存在"当前项"时
;   按字母，Explorer 会从当前项往后找首字母匹配的文件；**找不到匹配项就播放
;   系统的"默认提示音"(Default Beep)**。
;   - 点空白处 → 没有"当前项" → 快速定位不启动 → 不响。
;   - 只响第一次 → type-ahead 缓冲区约保留 1 秒，后续按键只是往缓冲区追加
;     字符（gg、rrr…），不会重新发起一次搜索，所以不再响。
;
; 解决办法：把系统声音事件「默认提示音」设为"无"（本机已采用，已生效）：
;      注册表 HKCU\AppEvents\Schemes\Apps\.Default\.Default 下
;      .Current 和 .Default 两个项的 (default) 值清空即可（原值
;      C:\Windows\media\Windows Background.wav，备份在
;      %USERPROFILE%\.workbuddy-ai\default-beep-backup.txt）。
;      等价的手工路径：控制面板 → 声音 → "声音"选项卡 → 程序事件里选
;      「默认提示音」→ 声音选「(无)」→ 应用。
;      副作用：所有调用 MessageBeep 的程序都会一起静音。若交易软件/监控
;      工具依赖这个提示音报警，把 wav 路径写回去即可还原。
;
; ★ 注意：这一声不是"脚本发滚轮导致的系统报警音"。那个坑是另一回事（一次
;   灌几百个滚轮事件会连续"嘟嘟嘟"），已经用 SkBatches 分批解决了。
; ------------------------------------------------------------
; ============================================================

SkEnabled  := true     ; 总开关
SkTimeoutMs := 400     ; gg 两次按键的最大间隔（毫秒）
SkNotches  := 200      ; 滚到顶/底发多少个滚轮刻度（Chromium 1 刻度≈100px）
SkBatches  := 10       ; 分几次发。1 = 一口气发完（快但会被系统"嘟嘟嘟"），
                       ; 10 = 每次 20 刻度、间隔 12ms，接近人手速度，不响
SkTip      := false    ; 调试用：触发时左下角弹提示
; 是否去收 Listary 这类"输入即搜索"的弹窗。改 false 就完全不碰它
; （代价：按 g/G 后它的搜索框会留在屏幕上，得自己按 Esc）。
SkTouchListary := true

SkDesc(hwnd) {
    if !hwnd
        return "0"
    p := ""
    c := ""
    try p := WinGetProcessName("ahk_id " hwnd)
    try c := WinGetClass("ahk_id " hwnd)
    return p . "/" . c . "(" . hwnd . ")"
}

SkFocusCls(hwnd) {
    cls := ""
    if hwnd
        try cls := ControlGetFocus("ahk_id " hwnd)
    return cls
}

; 这些进程里完全不启用（交易软件 / 模拟器 / 远程桌面：误触代价太大）
SkBlacklist := Map(
    "hexin.exe", 1,        ; 同花顺
    "tl50v2.exe", 1,       ; 天狼50
    "xiadan.exe", 1,       ; 下单
    "WavMain.exe", 1,      ; 指南针
    "mstsc.exe", 1,        ; 远程桌面
    "Weixin.exe", 1,       ; 微信 4.x（实测进程名是 Weixin.exe，不是 WeChat.exe）
    "WeChat.exe", 1        ; 微信 3.x
)

SkLastG := 0
SkGWin  := 0           ; 按下第一个 g 时的前台窗口（防"输入即搜索"类工具抢焦点）
SkLastGoodWin := 0     ; 上一次真正滚动成功的窗口（G 的最终兜底）

; 这些工具会在第一个 g 之后弹窗并抢走焦点（俗称"输入即搜索"），
; 第二个 g 就落进它们的搜索框里，gg 因此失效。
; ★ 处理方式只能是「给它发 Esc 让它自己收起」——绝不能用 WinActivate 抢焦点，
;   实测会让 Listary 的 WPF 弹窗抛 ObjectDisposedException 崩溃。
;   也别用 PostMessage 直接投 WM_KEYDOWN：会绕过 WPF 输入队列、在建窗途中触发
;   同一个崩溃（详见下面 SkDismissThief 的注释）。
SkFocusThiefs := Map(
    "Listary.exe", 1
)

; gg → 顶部
~g:: {
    global SkEnabled, SkLastG, SkTimeoutMs, SkGWin, SkLastGoodWin, g_lwinStartOpen, g_lwinHeld, g_scActive
    ; 开始菜单开着、左Win 被吞掉期间：裸 g 顶替 #g（~g 已占用不能另挂裸 g）
    if (g_lwinStartOpen && g_lwinHeld) {
        WinCombo("g")
        return
    }
    ; 字母提示层（#d）显示中：g 是标签字母，不触发 gg 滚动
    if (g_scActive)
        return
    if !SkEnabled
        return
    ; ★ Chrome 里不接管 gg：交给 Vimium 自己处理，AHK 只放行、不介入。
    ; 两套逻辑同时响应同一个键没有意义，而且 AHK 的钩子会改变按键投递时序。
    if WinActive("ahk_exe chrome.exe")
        return
    now := A_TickCount
    if (SkLastG && (now - SkLastG) <= SkTimeoutMs) {
        SkLastG := 0
        prev := SkGWin
        SkGWin := 0
        target := SkForegroundStable()
        if (SkIsThief(target) || SkIsDesktop(target))
            target := SkRootAtCursor()
        ok := SkEligibleFor(target)
        if (!ok && prev && WinExist("ahk_id " prev)) {
            target := prev
            ok := SkEligibleFor(target)
        }
        if ok {
            SkLastGoodWin := target
            SkScroll("Up", target)
            SkFinalCleanup()      ; 滚完再补收一次晚弹的 Listary（不占关键路径）
        }
    } else {
        SkLastG := now
        SkGWin := WinExist("A")
        ; ★ 预热 UIA：Chromium/Electron 的 AXTree 是懒加载的，第一次查询才构建。
        ;   第一个 g 到第二个 g 之间通常有几百 ms，先触发一次，第二个 g 判定时就绪了。
        try {
            if (WinGetClass("ahk_id " SkGWin) ~= "i)^Chrome_WidgetWin")
                SkUIAIsEditRaw()
        }
    }
}

; G（Shift+g）→ 底部
~+g:: {
    global SkEnabled, SkLastGoodWin
    if !SkEnabled
        return
    ; ★ Chrome 里不接管 G：交给 Vimium 自己处理。
    ; 关键在下面那句 KeyWait("Shift", "T0.5") —— 它会把 AHK 的钩子线程阻塞最多
    ; 0.5 秒，期间 Shift / G 的投递时序被打乱，可能让输入法把「Shift 轻点 + 字母」
    ; 判成中英切换并打开输入法上下文（对应的表现是会打开Windows TSF 的输入法 UI 窗口），之后页面上的字母键全被组词吃掉进入这个UI 窗口
    if WinActive("ahk_exe chrome.exe")
        return
    ; 先等物理 Shift 松开（最多 0.5 秒）。等不到就直接放弃，
    ; 宁可这次不滚，也绝不注入 Shift up/down 把键盘状态搞乱。
    KeyWait("Shift", "T0.5")
    if GetKeyState("Shift", "P")
        return
    ; Listary 的"输入即搜索"连 Shift+g 都当输入吃掉（实测：G 会被塞进它的
    ; 搜索框做文件名过滤），此时前台是 Listary。
    ; ★ 收它必须重试：它弹窗刚出现那几十毫秒里 Esc 会被丢掉，
    ;   一次没关掉就变成"G 被 Listary 拦截"（屏幕留着搜索框）。
    ; ★ 偶发失败的真凶：Esc 让 Listary 销毁弹窗的那一瞬间，系统里没有前台窗口，
    ;   WinExist("A") 会返回 0（日志实测 21:29:05 G: Esc后 fg=0 → target=0 → 放弃）。
    ;   所以这里等一下让前台稳定下来，并保留兜底链。
    target := SkForegroundStable()
    if (SkIsThief(target) || SkIsDesktop(target))
        target := 0                  ; 抢焦点工具 / 桌面：一律当"没有前台窗口"
    ok := target ? SkEligibleFor(target) : false

    ; 兜底链（只在"根本没拿到前台窗口"时启用；真在输入框里打字时绝不兜底，
    ; 否则会去滚别的窗口）
    if (!ok && !target) {
        cand := SkRootAtCursor()
        if (cand && (SkIsThief(cand) || SkIsDesktop(cand)))
            cand := 0
        if (cand && SkEligibleFor(cand)) {
            target := cand
            ok := true
        } else if (SkLastGoodWin && WinExist("ahk_id " SkLastGoodWin) && SkEligibleFor(SkLastGoodWin)) {
            target := SkLastGoodWin
            ok := true
        }
    }

    if ok {
        SkLastGoodWin := target
        SkScroll("Down", target)
        SkFinalCleanup()          ; 滚完再补收一次晚弹的 Listary（不占关键路径）
    }
}

; 等前台窗口稳定（Esc 关窗瞬间会短暂为 0），最多约 120ms
SkForegroundStable() {
    Loop 6 {
        h := WinExist("A")
        if h
            return h
        Sleep(20)
    }
    return 0
}

; 桌面 / 任务栏：等于"没有可滚的窗口"
SkIsDesktop(hwnd) {
    if !hwnd
        return false
    c := ""
    try c := WinGetClass("ahk_id " hwnd)
    return (c = "Progman" || c = "WorkerW" || c = "Shell_TrayWnd")
}

; 这个窗口是不是"输入即搜索"类工具（Listary 等）
SkIsThief(hwnd) {
    global SkFocusThiefs
    if !hwnd
        return false
    proc := ""
    try proc := WinGetProcessName("ahk_id " hwnd)
    return SkFocusThiefs.Has(proc)
}

; 光标所在位置的顶层窗口（焦点被抢走时，用它确定用户其实在哪个窗口里）
;  ★ 只用来"认窗口"，绝不 WinActivate —— 抢焦点会把 Listary 搞崩。
SkRootAtCursor() {
    MouseGetPos(, , &hUnder)
    if !hUnder
        return 0
    root := DllCall("GetAncestor", "ptr", hUnder, "uint", 2, "ptr")   ; GA_ROOT
    return root ? root : hUnder
}

; ============================================================
; "输入即搜索"类工具（Listary）的弹窗处理
;
; 背景：Listary 的"输入即搜索"会在资源管理器里按任意字母时弹出搜索框并抢走
; 焦点，我们按的 g 就变成它的搜索词。要滚页面就得先把它收起来。
;
; ★ 收它只有一种安全方式：Send "{Esc}"（等价于人手按 Esc）。
;   三个已经被实测否掉的写法，别再试：
;   1) WinActivate 抢焦点 —— Listary 的 WPF 弹窗在 HwndSource 释放过程中抛
;      System.ObjectDisposedException 直接崩（已复现）。
;   2) PostMessage 直接把 WM_KEYDOWN/WM_KEYUP 投给它的窗口 —— 绕过 WPF 的输入
;      队列，Esc 可能在 Popup 还在 PopupSecurityHelper.BuildWindow() 建窗口时就
;      送达，触发 Popup.OnIsOpenChanged → HwndSource.AddHook(已释放) → 同样崩。
;      崩溃栈实测就是这条链（AddHook ← BuildWindow ← OnIsOpenChanged）。
;      Send 走系统输入队列，WPF 线程建完窗口才处理，安全。
;   3) 别连珠炮 —— 同一个弹窗连按多次 Esc 更容易踩到它的重入 bug，最多 2 轮。
; ============================================================

; 这些"输入即搜索"类工具是否在跑（没跑就完全跳过所有收弹窗逻辑，零延迟）
SkThiefActive() {
    global SkFocusThiefs
    for name, _ in SkFocusThiefs
        if ProcessExist(name)
            return true
    return false
}

; 收 "输入即搜索" 弹窗。返回是否已收干净。
; ★ 日志 21:36:30 / 21:45:31 实测：Listary 对 g 键的反应比热键线程慢几十毫秒，
;   我们检查时它还没弹出来（一个 Esc 都没发），检查完它才弹。
;   —— 但**不能**为了抓它在这里盲等：那会让每次 gg/G 在浏览器、WorkBuddy 里
;   也白白变慢（Listary 进程常驻）。所以这里只在"确实看到它是前台"时才 Esc；
;   漏掉的晚弹窗口交给滚完之后的 SkFinalCleanup()。
SkDismissSettled() {
    if !SkThiefActive()          ; Listary 没在跑 → 立即返回，零延迟
        return true
    if SkDismissThief()
        return true
    Sleep(30)
    return SkDismissThief()
}

; 滚完再看一眼：万一弹窗这会儿才冒出来，顺手收掉。
; ★ 必须等一下再按 Esc：这个弹窗可能几毫秒前才建出来，立刻按会踩到 Listary
;   的 WPF Popup 重入 bug。滚动已经做完了，这里等不占关键路径。
SkFinalCleanup() {
    global SkTouchListary
    if !SkTouchListary
        return
    if !SkThiefActive()
        return
    h := WinExist("A")
    if !(h && SkIsThief(h))
        return
    Sleep(150)
    SkDismissThief()
}

SkDismissThief() {
    global SkFocusThiefs, SkTouchListary
    if !SkTouchListary
        return true
    Loop 2 {
        round := A_Index
        cur := WinExist("A")
        if !cur
            return true
        proc := ""
        try proc := WinGetProcessName("ahk_id " cur)
        if !SkFocusThiefs.Has(proc)
            return true
        Send "{Esc}"
        Loop 3 {
            Sleep(30)
            c2 := WinExist("A")
            if !c2
                return true
            p2 := ""
            try p2 := WinGetProcessName("ahk_id " c2)
            if !SkFocusThiefs.Has(p2)
                return true
        }
    }
    return false
}

; 当前是不是「可以安全地滚动」的状态（非编辑态、非黑名单进程）
SkEligible() {
    return SkEligibleFor(WinExist("A"))
}

; 同上，但针对指定窗口（gg 要检查「第一个 g 时的那个窗口」，而不是被抢走焦点后的窗口）
SkEligibleFor(hwnd) {
    global SkBlacklist
    if !hwnd || !WinExist("ahk_id " hwnd)
        return false
    try {
        proc := WinGetProcessName("ahk_id " hwnd)
        winCls := WinGetClass("ahk_id " hwnd)
    } catch {
        return false
    }
    if SkBlacklist.Has(proc)
        return false

    cls := ""
    try cls := ControlGetFocus("ahk_id " hwnd)

    ; 原生输入类控件：ClassNN 直接判掉。
    ;  ★ 必须包含 ComboBox！实测踩坑：Win+R 的"打开"框不是 Edit 而是 ComboBox，
    ;    漏掉它就会被判成非编辑态 → 发滚轮 → 滚轮在 ComboBox 上等于切换历史项，
    ;    刚输入的字符被换成历史命令（表现为"输不进 gg"）。
    if (cls ~= "i)^(Edit|RichEdit|Scintilla|ComboBox|TEdit|TAdvEdit|TRichEdit|TMemo|TComboBox|TAdvComboBox|TextBox|SysIPAddress32)")
        return false

    ; Chromium / Electron / 自绘界面（ClassNN 拿不到有用信息）：交给 UIA
    if (cls = "" || cls = "0" || InStr(cls, "Chrome_RenderWidgetHostHWND") || winCls ~= "i)^Chrome_WidgetWin") {
        ; ★ 只有「目标窗口就是前台窗口」时，UIA 的全局焦点元素才是这个窗口的焦点。
        ;   焦点被 Listary 抢走时，全局焦点是 Listary 的搜索框，拿它来判断会把
        ;   资源管理器误判成"在输入框里"→ 偶尔不滚（已实测复现）。
        if (hwnd != WinExist("A"))
            return true
        ; ★ 用 OrUnknown 版本：UIA 拿不到结论时当「在输入框里」→ 不滚。
        ;   实测 WorkBuddy（Electron）重启后第一次 gg 会误滚：Chromium 的 UIA
        ;   provider 是懒加载的，首次查询拿不到结果，被当成「非编辑态」放行。
        r := SkUIAIsEditOrUnknown(hwnd)
        return !r
    }

    return true
}

; 滚动：优先用 UIA 的 ScrollPattern 直接设百分比（0% / 100%）。
;   - 一步到位、精确、零滚轮事件，不会被程序的"单次滚轮幅度上限"钳制，
;     也不可能触发系统提示音。（实测：资源管理器 SetScrollPercent 返回 0，精确生效）
;   - Chromium / Electron 不实现可写 ScrollPattern（返回 E_INVALIDOPERATION），
;     这时退化成发滚轮。
SkScroll(dir, target := 0) {
    global SkNotches, SkBatches, SkTip
    if SkSetScrollPercent(dir, target) {
        if SkTip {
            ToolTip("scroll " dir " (uia)")
            SetTimer(() => ToolTip(), -600)
        }
        return
    }
    ; ---- 退路：把滚轮消息投给目标窗口 ----
    ;  ★ 踩过的坑：
    ;    1) 绝不能注入 Shift up/down 去消修饰键 —— 用户松手比注入快，Shift 会永久
    ;       卡住，之后点击选字、打字变大写。
    ;    2) 不能把 200 个刻度一口气发出去 —— 系统会连续"嘟嘟嘟"报错音（实测确认：
    ;       手动滚轮不响，只有瞬间灌 200 个事件才响）。所以拆成 SkBatches 批，
    ;       每批间隔 12ms，接近人手滚动速度。
    ;    3) 不用 mouse_event：它是"发给光标底下那个窗口"的，光标不在目标窗口上
    ;       就会滚错窗口（实测光标停在同一时刻的同花顺图表上）。曾经靠
    ;       SetCursorPos 挪过去再挪回来，但用户能明显看到鼠标跳一下 —— 已删除。
    ;       改成 WM_MOUSEWHEEL 直接投给目标窗口正文区那个点：消息自带坐标，
    ;       一次都不动鼠标。
    if !(target && WinExist("ahk_id " target) && SkWindowCenter(target, &cx, &cy)) {
        return
    }
    n := (SkBatches < 1) ? 1 : SkBatches
    per := Round(SkNotches / n)
    if (per < 1)
        per := 1
    delta := (dir = "Up") ? (120 * per) : (-120 * per)
    Loop n {
        SkWheelDirect(cx, cy, delta)
        if (A_Index < n)
            Sleep(12)
    }
    if SkTip {
        ToolTip("scroll " dir " (wheel-post)")
        SetTimer(() => ToolTip(), -600)
    }
}

; 把滚轮消息直接投给屏幕坐标 (cx,cy) 处的窗口，不需要移动鼠标。
; WM_MOUSEWHEEL: wParam 高 16 位是带符号的滚动量，lParam 是**屏幕**坐标。
SkWheelDirect(cx, cy, delta) {
    pt := Buffer(8, 0)
    NumPut("int", cx, pt, 0)
    NumPut("int", cy, pt, 4)
    hChild := DllCall("WindowFromPoint", "int64", NumGet(pt, 0, "int64"), "ptr")
    if !hChild
        return false
    wParam := (delta << 16) & 0xFFFFFFFF
    lParam := (((cy & 0xFFFF) << 16) | (cx & 0xFFFF))
    try PostMessage(0x020A, wParam, lParam, , "ahk_id " hChild)
    return true
}

; 窗口客户区里的一个探测点（屏幕坐标）。成功返回 true 并填 cx/cy。
; 默认取偏右的中部（0.62, 0.5）而不是正中：资源管理器左边是导航树、
; 右边才是文件列表，正中有时会落在分栏线上；滚轮/探测点落在导航树上
; 就会出现"滚了但页面没动"。其他程序（浏览器、Electron）落在正文里。
SkWindowCenter(hwnd, &cx, &cy, rx := 0.62, ry := 0.5) {
    cx := 0, cy := 0
    try {
        WinGetClientPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
    } catch {
        return false
    }
    if (ww < 20 || wh < 20)
        return false
    cx := wx + Round(ww * rx)
    cy := wy + Round(wh * ry)
    return true
}

; 鼠标底下那个元素如果支持可写 ScrollPattern，就直接设 0% / 100%。
;  ★ 关键：ElementFromPoint 拿到的是「光标正下方最深的那个元素」，
;    在资源管理器里光标常常停在某个文件图标上，而文件项本身没有 ScrollPattern。
;    所以必须沿父级往上走，找到第一个「可垂直滚动」的容器再设百分比。
;  ★ 第二个关键（实测踩坑）：光标还可能停在列标题、状态栏、甚至 Listary 的
;    搜索框上，从那儿往上爬根本没有可滚容器 —— 这时改从「目标窗口客户区中心」
;    再探一次，成功率立刻回来。全程不移动鼠标。
SkSetScrollPercent(dir, target := 0) {
    pUIA := SkUIACreate()
    if !pUIA
        return false
    pct := (dir = "Up") ? 0.0 : 100.0
    MouseGetPos(&mx, &my)
    if SkSetPctFromPoint(pUIA, mx, my, pct, "光标")
        return true
    if (target && SkWindowCenter(target, &cx, &cy)) {
        if SkSetPctFromPoint(pUIA, cx, cy, pct, "窗口中心")
            return true
    }
    return false
}

; 从某个屏幕坐标点取元素，沿父级上爬，找到第一个可垂直滚动的容器并设百分比
SkSetPctFromPoint(pUIA, x, y, pct, tag) {
    try {
        pCur := SkElementFromPoint(pUIA, x, y)
        if !pCur {
            return false
        }
        iid := Buffer(16, 0)
        DllCall("ole32\CLSIDFromString", "wstr", "{88F4D42A-E881-459D-A77C-73BBBB7E02DC}", "ptr", iid)
        pWalker := 0
        DllCall(SkVtbl(pUIA, 14), "ptr", pUIA, "ptr*", &pWalker, "int")
        result := false
        level := 0
        while (pCur && level < 12) {
            pPat := 0
            hr := DllCall(SkVtbl(pCur, 14), "ptr", pCur, "int", 10004, "ptr", iid, "ptr*", &pPat, "int")
            if (hr = 0 && pPat) {
                b := Buffer(8, 0)
                scrollable := false
                if (DllCall(SkVtbl(pPat, 10), "ptr", pPat, "ptr", b, "int") = 0)   ; get_CurrentVerticallyScrollable
                    scrollable := (NumGet(b, 0, "int") != 0)
                if scrollable {
                    ; ★ ret=0 只代表"调用成功"，不代表"画面真滚了"。
                    ;   实测 21:36:30：setPct(100.0) ret=0，但页面纹丝不动 ——
                    ;   因为命中的是一个"自称可滚、也返回 S_OK"的容器，实际不是
                    ;   用户看的那块列表。所以必须读回真实百分比来验证。
                    hr2 := DllCall(SkVtbl(pPat, 4), "ptr", pPat, "double", -1.0, "double", pct, "int")
                    Sleep(15)
                    after := SkUIAVertPct(pPat)
                    result := (hr2 = 0 && after >= 0 && Abs(after - pct) <= 2)
                }
                DllCall(SkVtbl(pPat, 2), "ptr", pPat, "int")
                if result
                    break
            }
            if !pWalker
                break
            pParent := 0
            hr3 := DllCall(SkVtbl(pWalker, 3), "ptr", pWalker, "ptr", pCur, "ptr*", &pParent, "int")
            DllCall(SkVtbl(pCur, 2), "ptr", pCur, "int")
            pCur := (hr3 = 0) ? pParent : 0
            level += 1
        }
        if pCur
            DllCall(SkVtbl(pCur, 2), "ptr", pCur, "int")
        if pWalker
            DllCall(SkVtbl(pWalker, 2), "ptr", pWalker, "int")
        return result
    } catch {
        return false
    }
}

; IUIAutomation::ElementFromPoint —— POINT 按值传，8 字节打进一个寄存器
SkElementFromPoint(pUIA, x, y) {
    pt := Buffer(8, 0)
    NumPut("int", x, pt, 0)
    NumPut("int", y, pt, 4)
    p := 0
    hr := DllCall(SkVtbl(pUIA, 7), "ptr", pUIA, "int64", NumGet(pt, 0, "int64"), "ptr*", &p, "int")
    if (hr != 0)
        return 0
    return p
}

; ============================================================
; UIA（UI Automation）极简封装
; 只用来问一句：当前焦点元素是不是文本输入框。
; IUIAutomation 不支持 IDispatch，只能按 vtable 序号裸调。
; ============================================================

SkVtbl(pObj, index) {
    return NumGet(NumGet(pObj, 0, "ptr"), index * A_PtrSize, "ptr")
}

SkUIACreate() {
    static pUIA := 0, failed := false
    if pUIA
        return pUIA
    if failed
        return 0
    clsid := Buffer(16, 0), iid := Buffer(16, 0)
    DllCall("ole32\CLSIDFromString", "wstr", "{FF48DBA4-60EF-4201-AA87-54103EEF594E}", "ptr", clsid)
    DllCall("ole32\CLSIDFromString", "wstr", "{30CBE57D-D9D0-452A-AB13-7AC5AC4825EE}", "ptr", iid)
    p := 0
    hr := DllCall("ole32\CoCreateInstance", "ptr", clsid, "ptr", 0, "uint", 1, "ptr", iid, "ptr*", &p)
    if (hr != 0 || !p) {
        failed := true
        return 0
    }
    pUIA := p
    return pUIA
}

; GetCurrentPropertyValue 取整数属性；失败返回 -1
SkUIAIntProp(pElem, propId) {
    v := Buffer(24, 0)
    if (DllCall(SkVtbl(pElem, 10), "ptr", pElem, "int", propId, "ptr", v, "int") != 0)
        return -1
    if (NumGet(v, 0, "ushort") != 3)      ; VT_I4
        return -1
    return NumGet(v, 8, "int")
}

; GetCurrentPropertyValue 取字符串属性（VT_BSTR）；失败返回 ""
SkUIAStrProp(pElem, propId) {
    v := Buffer(24, 0)
    if (DllCall(SkVtbl(pElem, 10), "ptr", pElem, "int", propId, "ptr", v, "int") != 0)
        return ""
    if (NumGet(v, 0, "ushort") != 8)      ; VT_BSTR
        return ""
    p := NumGet(v, 8, "ptr")
    if !p
        return ""
    s := StrGet(p, "UTF-16")
    DllCall("oleaut32\SysFreeString", "ptr", p)
    return s
}

; IUIAutomationScrollPattern::get_CurrentVerticalScrollPercent（vtable 6）
; 读不到 / NoScroll 返回 -1
SkUIAVertPct(pPat) {
    d := 0.0
    if (DllCall(SkVtbl(pPat, 6), "ptr", pPat, "double*", &d, "int") != 0)
        return -1
    return d
}

; 查一次 UIA 焦点元素的 ControlType。
; 返回 ControlType（>=0）；拿不到结论返回 -1。
;   50004 = Edit，50003 = ComboBox，50030 = Document，等等。
SkUIAIsEditRaw() {
    try {
        pUIA := SkUIACreate()
        if !pUIA
            return -1
        pElem := 0
        if (DllCall(SkVtbl(pUIA, 8), "ptr", pUIA, "ptr*", &pElem, "int") != 0 || !pElem)
            return -1
        ct := SkUIAIntProp(pElem, 30003)          ; UIA_ControlTypePropertyId
        DllCall(SkVtbl(pElem, 2), "ptr", pElem, "int")   ; Release
        if (ct < 0)
            return -1
        return ct
    } catch {
        return -1
    }
}

; 焦点在输入框里吗？
; ★ Electron / Chromium 的 UIA provider 是懒加载的：进程刚启动、第一次被
;   查询时 GetFocusedElement 可能拿不到结果。所以拿不到结论就重试几次
;   （第一次调用本身会触发 provider 初始化）。
; 语义：「判不了就不擦」（见上面 WinF 补救）→ 拿不到结论当「不是编辑态」。
SkUIAIsEdit() {
    Loop 3 {
        ct := SkUIAIsEditRaw()
        if (ct >= 0)
            return (ct = 50004 || ct = 50003)
        Sleep 20
    }
    return false
}

; 同上，但语义反过来：「判不了就别滚」（gg / G 用）。
; 在输入框里误滚比漏滚烦人得多，拿不到结论就当「是编辑态」→ 不滚。
; ★ 实测踩坑（2026-12-19 日志）：WorkBuddy（Electron）重启后第一次 gg 时，
;   UIA 连续 3 次都返回 Document(50030)，60ms 的重试窗口不够，被当成网页正文
;   放行 → 误滚。Chromium 刚启动时 AXTree 还没建好，这段时间的 Document 是
;   「占位」不是「正文」，光看 ControlType 分不出来。
;   处理：拿到 Document 时多等一会儿再查（最多 5 次 × 50ms），
;   等 AXTree 建好后就会返回 Edit；真的网页正文则会一直是 Document。
SkUIAIsEditOrUnknown(hwnd := 0) {
    sawDoc := false
    Loop 5 {
        ct := SkUIAIsEditRaw()
        if (ct = 50004 || ct = 50003)
            return true
        if (ct = 50030) {          ; Document：可能是占位，重试
            sawDoc := true
            Sleep 50
            continue
        }
        if (ct >= 0)
            return false           ; 明确非编辑态（Pane / Button / ...）
        Sleep 50                   ; -1：UIA 调用失败，重试
    }
    if sawDoc
        return false               ; 重试后仍是 Document → 真的网页正文
    return true                    ; 一直失败 → 保守当编辑态，不滚
}

; ============================================================
; Shortcat 式「字母提示点击」：按 Win+D（#d，2026-12-30 原 #+h）把当前窗口里
; 可点击的元素（按钮/链接/列表项/输入框/菜单项…）用黄色字母标签标出来，
; 再按对应字母就直接触发它 —— 全程不用碰鼠标。
;
; 流程：
;   1) UIA 从当前前台窗口根元素 FindAll(Descendants) 拿所有元素；
;   2) 只留「可点击类型」+ 在屏幕上可见 + 未禁用 + 在窗口范围内；
;   3) 按 从上到下、从左到右 排序，依次分配字母：
;        ≤26 个 → 全部单字母 a..z；>26 个 → 全部双字母 aa..zz（最多 676 个）
;        （单字母和双字母不混用，所以输入到完整标签就立即触发 —— 见 ScMatchBuf）
;   3b) 其它「肉眼可见」的窗口（非当前窗口、未最小化、未被盖住）每个只给 1 个标签
;        （蓝底），排在当前窗口元素的后面；点它 = 切到那个窗口（见 ScCollectWindows）
;   4) 建一个全屏分层窗口（WS_EX_LAYERED + WS_EX_TRANSPARENT +
;      WS_EX_NOACTIVATE + WS_EX_TOPMOST），用 GDI 画到 32 位 DIB 上再
;      UpdateLayeredWindow 显示；鼠标点击穿透、不抢焦点；
;   5) InputHook 接键盘（只收 a-z，Esc 取消，Backspace 删一位）：
;        输入的前缀能对上某个标签 → 立刻收起标签并触发该元素：
;          - 优先 UIA 动作：Invoke → SelectionItem.Select → Toggle → Expand
;          - 都没有（如 Edit）→ 把光标挪到元素中心点一下，再挪回原位
;        对不上任何标签 → 清空缓冲重新输入；
;   6) 前台窗口变了（Alt+Tab、点了别的窗口、点了鼠标）→ 自动收起。
;
; 为什么用 InputHook 而不是 #HotIf 字母热键：InputHook 在钩子层就把按键吃掉，
;   不会触发脚本里其它热键（实测 ~g / gg 不会被误触发，也不会把字母打进目标窗口）。
;
; ★ 交易软件/微信等 SkBlacklist 里的进程：不给它标元素（误点代价太大），
;   但仍可标其它可见窗口（切换窗口无风险）。要完全放开就把 ScUseBlacklist 改 false。
; ★ 标签位置：元素矩形中心；互相重叠时向下挪，挪出屏幕会再夹回来。
; ★ 其它窗口的标签放在它「没被上层窗口盖住的部分」的最大矩形中心（见 ScCollectWindows）。
; ★ 实测耗时（3440x1440）：Chrome ~190ms，WorkBuddy ~360ms，资源管理器(153项) ~600ms。
; ★ UIA 裸调用到的 vtable 序号（0 起）：
;   IUIAutomation: ElementFromHandle=6, CreateTrueCondition=21
;   IUIAutomationElement: Release=2, FindAll=6, GetCurrentPropertyValue=10,
;     GetCurrentPattern=16, get_CurrentBoundingRectangle=43
;   IUIAutomationElementArray: get_Length=3, GetElement=4
;   Pattern 的触发方法都是 vtable[3]（Invoke/Select/Toggle/Expand）
;   ControlType: 50000 Button, 50002 CheckBox, 50003 ComboBox, 50004 Edit,
;     50005 Hyperlink, 50007 ListItem, 50011 MenuItem, 50013 RadioButton,
;     50015 Slider, 50016 Spinner, 50019 TabItem, 50024 TreeItem,
;     50029 DataItem, 50031 SplitButton
; ============================================================

ScUseBlacklist := false    ; 字母提示点击不启用黑名单（2026-12-30 用户要求：所有应用都标元素）
                           ; 注：gg 滚动的黑名单（SkEligibleFor 里的 SkBlacklist）不受此开关影响

g_scActive    := false     ; 是否正在显示提示
g_scWinDown   := false     ; （已不再置 true：提示层中按左Win 现在直接收起提示层并把左Win 放行给系统，见 *LWin::）
g_scWinUsed   := false     ; 本次按住左Win 期间是否已经按过字母（没按过=轻点左Win 关闭提示层）
g_scCtrlRight := false     ; 本次输入字母时按着 Ctrl（= 右键点击对应元素，取代原「按住左Win+字母」）
g_scStartMenu := false     ; 本次提示层标的是开始菜单窗口（前台可能是 SearchApp 的搜索小窗，ScWatch 特殊放行）
g_scMenuHwnd  := 0         ; 右键弹出菜单窗口（菜单模式：只标菜单里的项，其它窗口各 1 个蓝标签）
g_scMenuOwner := 0         ; 弹出菜单所属窗口（菜单打开时前台仍是它，ScWatch 放行）
g_scHiddenStart := 0       ; 开始菜单模式下被暂时藏起来的开始菜单窗口句柄（关提示层时要 ShowWindow 还原）
g_scHiddenPops := []       ; 开始菜单模式下一起藏起来的 XAML 弹出菜单窗口（右键菜单 Xaml_WindowedPopupClass 小窗）
g_scCapL := 0, g_scCapT := 0, g_scCapR := 0, g_scCapB := 0   ; 开始菜单模式快照要截的区域（菜单项包围盒）
g_scTrayHwnd := 0          ; 开始菜单模式下收集任务栏项用的任务栏窗口句柄
g_scHiddenTray := 0        ; 开始菜单模式下被藏起来的任务栏窗口句柄
g_scThumbHwnd := 0         ; 任务栏按钮弹出的窗口缩略图浮窗（TaskListThumbnailWnd）句柄
g_scHiddenThumb := 0       ; 被藏起来的缩略图浮窗句柄
g_scNeedsStartUnhide := 0  ; 点任务栏项后开始菜单 CoreWindow 留在 SW_HIDE，下次弹菜单/#d 前要先还原
g_scUnhideRetry := 0       ; ScUnhideStartAfterCtrlEsc 异步等 cloak 解开的重试次数
g_scHwnd      := 0         ; 覆盖层窗口句柄
g_scItems     := []        ; [{elem, ct, l, t, r, b, cx, cy, label}]
g_scBuf       := ""        ; 已输入的前缀
g_scTarget    := 0         ; 触发时的前台窗口
g_scWatchMiss := 0         ; 前台窗口连续对不上次数（防抖）
g_scIH        := 0         ; InputHook
g_scHdcMem    := 0         ; 画标签用的内存 DC
g_scHbm       := 0
g_scOldBmp    := 0
g_scFont      := 0
g_scOldFont   := 0
g_scFontSm    := 0         ; 窄格（同花顺周期页签等 16~24px 小按钮）用的紧凑标签小字号
g_scVx := 0, g_scVy := 0, g_scVw := 0, g_scVh := 0
g_scUiaCache := []         ; 自绘窗口 UIA 元素缓存：[{hwnd,x,y,w,h,items:[{ct,l,t,r,b,cx,cy}]}]（最多 4 个）
g_scPxSrvLast := -100000   ; 上次尝试启动像素助手的时间（节流用）

; 单窗口模式：只把指定窗口（右键菜单、弹出对话框、新开窗口等）当「当前窗口」逐项标字母，
; 其它所有顶层窗口（含资源管理器主窗）各只给一个蓝标签（点击切过去）。
ScStartOneWindow(menuHwnd) {
    global g_scActive, g_scStartMenu, g_scItems, g_scTarget, g_scBuf, g_scIH, g_scWatchMiss, g_scAutoHlActive, g_scCtrlRight
    g_scAutoHlActive := false
    g_scCtrlRight := false
    global g_scMenuHwnd, g_scMenuOwner, g_scTrayHwnd, g_scThumbHwnd, g_scCapL, g_wmMenuHwnd
    if g_scActive {               ; 再按一次 = 取消
        ScClose()
        return
    }
    if (!DllCall("IsWindow", "ptr", menuHwnd, "int") || !DllCall("IsWindowVisible", "ptr", menuHwnd, "int"))
        return
    g_scStartMenu := false
    g_scTrayHwnd := 0
    g_scThumbHwnd := 0
    g_scCapL := 0
    g_scMenuHwnd := menuHwnd
    g_scMenuOwner := DllCall("GetWindow", "ptr", menuHwnd, "uint", 4, "ptr")   ; GW_OWNER
    if (!g_scMenuOwner || !DllCall("IsWindowVisible", "ptr", g_scMenuOwner, "int"))
        g_scMenuOwner := DllCall("GetForegroundWindow", "ptr")
    mr := Buffer(16, 0)
    DllCall("GetWindowRect", "ptr", menuHwnd, "ptr", mr)
    ml := NumGet(mr, 0, "int"), mt := NumGet(mr, 4, "int")
    rr := NumGet(mr, 8, "int"), mb := NumGet(mr, 12, "int")
    ; ★ 本脚本自绘的托盘菜单：按行几何直接构造 ScItem（gm=命令名），不走 UIA
    ;   （同进程对自己的 Gui 调 UIA FindAll 有卡死风险；菜单行位置本来就是已知的）
    if (g_wmMenuHwnd && menuHwnd = g_wmMenuHwnd)
        items := WmMenuItems()
    else
        items := ScCollect(menuHwnd)
    if (items.Length = 0)
        items := ScCollectPixels(menuHwnd, [[ml, mt, rr, mb]])
    for wi in ScCollectWindows(menuHwnd)
        items.Push(wi)
    if (items.Length = 0) {
        ToolTip("没有找到可点击的元素")
        SetTimer(() => ToolTip(), -900)
        return
    }
    g_scActive := true
    g_scItems := items
    g_scTarget := menuHwnd
    ScAssignLabels()
    Critical "On"
    ok := ScShowOverlay()
    Critical "Off"
    if (!ok || !g_scActive) {
        ScClose()
        return
    }
    g_scBuf := ""
    g_scCtrlRight := false
    g_scWatchMiss := 0
    g_scIH := InputHook("T30 M", "{Esc}{Backspace}")
    g_scIH.OnChar := ScOnChar
    g_scIH.OnEnd := ScOnEnd
    g_scIH.Start()
    SetTimer(ScWatch, 200)
    if (!g_scActive)
        ScClose()
}

ScStart(targetHwnd := 0, fromAuto := false) {
    global g_scActive, g_scStartMenu, g_scItems, g_scTarget, g_scBuf, g_scIH, g_scWatchMiss, g_scCtrlRight
    global g_scCapL, g_scCapT, g_scCapR, g_scCapB, g_scTrayHwnd, g_scThumbHwnd
    global g_scMenuHwnd, g_scMenuOwner, g_scAutoHlActive, g_wmMenuHwnd, g_scLongAutoHlAt, g_scSmTries
    global g_scStatusText, g_scTargetStatus
    global ScUseBlacklist, SkBlacklist
    g_scMenuHwnd := 0
    g_scMenuOwner := 0
    g_scAutoHlActive := fromAuto
    g_scStatusText := ""
    g_scTargetStatus := ""
    ; 缩略图浮窗自动重标时不能还原开始菜单 CoreWindow（会盖住缩略图）
    if (!targetHwnd || targetHwnd != DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr"))
        ScUnhidePendingStart()
    ; 自动重标时若明确传入弹出菜单窗口 → 走菜单模式（菜单项逐个标、其它窗口各 1 个蓝标签）
    if (targetHwnd && ScIsPopupWindow(targetHwnd)) {
        ScStartOneWindow(targetHwnd)
        return true
    }
    ; #d 热键时前台是本脚本自绘的托盘菜单：直接走单窗口菜单模式（WmMenuItems，不走 UIA）
    if (g_wmMenuHwnd && DllCall("GetForegroundWindow", "ptr") = g_wmMenuHwnd) {
        ScStartOneWindow(g_wmMenuHwnd)
        return true
    }
    if g_scActive {               ; 再按一次 = 取消
        ScClose(true)
        return true
    }
    ; targetHwnd：自动重标（右键菜单弹出后）指定要标的窗口；0 = 当前前台窗口（#d 热键路径）
    ; ★ 不能用 WinExist("A")：长按左Win 自动高亮跑在 RunAsync 定时器线程里，
    ;   开始菜单 Windows.UI.Core.CoreWindow 前台时 WinExist("A") 会返回 0 → 直接 return，
    ;   菜单弹出却永远不出覆盖层。改用 GetForegroundWindow。
    hwnd := targetHwnd ? targetHwnd : DllCall("GetForegroundWindow", "ptr")
    if !hwnd {
        g_scAutoHlActive := false   ; 不能把自动高亮占位标志留在 true（否则之后长按左Win 永远不再自动高亮）
        return false
    }
    ; 开始菜单（长按左Win 弹出）开着时：#d 要标的是整个菜单里的可点项（固定磁贴/所有应用/搜索框…），
    ; 它们都在 StartMenuExperienceHost 的整屏窗口里，不在前台的 SearchApp「搜索」小窗里
    g_scStartMenu := false
    g_scTrayHwnd := 0
    g_scThumbHwnd := 0
    sm := ScFindStartMenuWindow()
    onlyThumb := false
    if (sm && (!targetHwnd || targetHwnd = sm || IsStartLikeWindow(targetHwnd))) {
        hwnd := sm
        g_scStartMenu := true
    } else {
        ; 前台是任务栏按钮弹出的缩略图浮窗（点任务栏 cmd 后那 3 个缩略图）：它也在 band 6，
        ; 和开始菜单一样走「快照 + 藏窗口」模式；不标任务栏（藏任务栏可能把缩略图带没了）
        th0 := DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr")
        if (th0 && hwnd = th0 && DllCall("IsWindowVisible", "ptr", th0, "int")) {
            hwnd := th0
            g_scStartMenu := true
            onlyThumb := true
        } else {
            ; 托盘「显示隐藏图标」溢出浮窗（NotifyIconOverflowWindow）同样在 band 6，
            ; 普通覆盖层会被它盖住（标签画了却看不见）→ 走快照 + 藏窗口模式
            ovf := DllCall("FindWindowW", "wstr", "NotifyIconOverflowWindow", "ptr", 0, "ptr")
            if (ovf && (!targetHwnd || hwnd = ovf) && DllCall("IsWindowVisible", "ptr", ovf, "int")) {
                hwnd := ovf
                g_scStartMenu := true
            }
        }
    }
    ; ★ 前台本身是个小弹出菜单/下拉框（如 xiadan 的 DuiMenuWnd：WS_POPUP 小窗，UIA 只给空 Pane）：
    ;   这种窗口面积小，ScPixelsWanted 的面积门槛（>=240000）会把它挡掉 → 单独标记，走像素/菜单行检测
    popupActive := false
    if (!g_scStartMenu && !IsStartLikeWindow(hwnd)) {
        pr := Buffer(16, 0)
        if DllCall("GetWindowRect", "ptr", hwnd, "ptr", pr, "int") {
            pwx := NumGet(pr, 0, "int"), pwy := NumGet(pr, 4, "int")
            pww := NumGet(pr, 8, "int") - pwx, pwh := NumGet(pr, 12, "int") - pwy
        } else
            pww := 0, pwh := 0
        if (pww >= 40 && pwh >= 40 && pww <= 600 && pwh <= 800) {
            st := DllCall("GetWindowLongW", "ptr", hwnd, "int", -16, "uint")
            exs := DllCall("GetWindowLongPtrW", "ptr", hwnd, "int", -20, "ptr")
            cbuf := Buffer(128, 0)
            DllCall("GetClassNameW", "ptr", hwnd, "ptr", cbuf, "int", 64)
            cn := StrGet(cbuf, "UTF-16")
            ; ★ 微信托盘右键菜单是 Qt 的 Qt51514QWindowPopupSaveBits：没有 WS_POPUP（style=0x16000000），
            ;   只有 WS_EX_TOOLWINDOW(0x80) 且类名含 Popup。只判 WS_POPUP 会漏掉它 →
            ;   面积小又被 ScPixelsWanted 的 240000 门槛挡掉 → UIA 空且像素检测不跑 → 菜单项没有标签
            if ((st & 0x80000000) || (exs & 0x80) || InStr(cn, "Popup"))
                popupActive := true
        }
    }
    ; ★ 先占位再收集（2026-12-31）：本函数跑在定时器线程里，收集元素/建覆盖层要 ~0.4s，
    ;   期间用户若轻点左Win（关闭热键线程会插进来），ScClose 会把 g_scActive 置 false；
    ;   这里每步之后都检查它，被取消了就把刚收集的元素/刚建的窗口清理掉直接退出，
    ;   不会再出现「关闭落空、覆盖层照常弹出」的竞态。
    g_scActive := true
    try {
    blocked := false, proc := ""
    if ScUseBlacklist {
        try proc := WinGetProcessName("ahk_id " hwnd)
        if (proc != "" && SkBlacklist.Has(proc))
            blocked := true
    }
    ; 当前窗口被置顶窗口/任务栏盖住的部分不出标签
    ; （开始菜单模式不扣：SearchApp 搜索小窗在 z 序上盖着菜单右半，但磁贴其实看得见；
    ;   也不标其它窗口——菜单整屏盖住了它们）
    parts := g_scStartMenu ? [] : ScVisiblePartsOfActive(hwnd)
    ; ★ 自绘窗口（同花顺等）的 UIA 元素（菜单栏/窗口按钮）位置固定，但 ScCollect 的 FindAll 要 ~300-400ms：
    ;   按 hwnd + 窗口矩形 缓存复用（缓存的项没有 UIA 元素指针，点击时用鼠标点中心，见 ScInvokeElem 的 mc 分支）
    items := []
    usedHybrid := false
    if (!blocked) {
        if (!g_scStartMenu)
            items := ScUiaCacheGet(hwnd)
        ; ★ 进文件夹后的自动高亮：文件列表项来自导航探测（g_exProbeItems，已拿到），
        ;   外壳项（标题栏/功能区/地址栏/导航树/状态栏）复用上次整窗收集的缓存 → 跳过整窗 ScCollect（~125ms）
        if (items.Length = 0 && fromAuto && !g_scStartMenu) {
            items := ScExHybridItems(hwnd)
            if (items.Length > 0)
                usedHybrid := true
        }
        if (items.Length = 0) {
            items := ScCollect(hwnd)
            ; ★ 开始菜单刚弹出时 UIA 树可能还没建好：ScCollect 拿到 0 个菜单项。
            ;   以前不重试 → 只剩后面补的任务栏标签（ba…），菜单项一个标签都没有（实测偶发）。
            ;   这里等 120ms 重试，最多 4 次（~1.5s），期间被取消（g_scActive=false）立刻停。
            if (g_scStartMenu) {
                tries := 0
                g_scSmTries := 0
                while (items.Length = 0 && tries < 4 && g_scActive) {
                    Sleep 120
                    items := ScCollect(hwnd)
                    tries += 1
                    g_scSmTries := tries
                }
            }
            if (!g_scStartMenu && items.Length > 0 && ScPixelsWanted(hwnd, items, parts))
                ScUiaCachePut(hwnd, items)
            ; 记下资源管理器的外壳项，供下次进文件夹后的自动高亮复用
            if (!g_scStartMenu && items.Length > 0 && ScIsExplorerWindow(hwnd))
                ScExChromePut(hwnd, items)
        }
        ; 缩略图浮窗（onlyThumb）的 UIA ListItem 矩形中心比实际预览图偏左 ~50px，
        ; 标签和点击都会落到浮窗外的桌面上 → 把 cx 修正到预览图横向中心（浮窗右边缘往左 110px）
        if (onlyThumb && items.Length > 0) {
            tr := Buffer(16, 0)
            if DllCall("GetWindowRect", "ptr", hwnd, "ptr", tr, "int") {
                tx := NumGet(tr, 8, "int") - 110
                for it in items
                    it.cx := tx
            }
        }
    }
    g_scTargetStatus := g_scStatusText
    if (parts.Length > 0 && items.Length > 0) {
        kept := []
        for it in items {
            if ScPointInParts(it.cx, it.cy, parts)
                kept.Push(it)
        }
        items := kept
    }
    ; ★ 自绘界面（同花顺等 UIA 拿不到几个元素的窗口）：UIA 几乎空壳 → 改用像素检测找「可点区域」
    ;   （Z:\sc_px.py：抓屏幕可见像素 → Canny 轮廓 → 矩形框；只保留完整落在 parts 里的框，
    ;     被别的窗口挡住的部分不处理；不做 OCR，框里是什么字不管）
    ;   只在「UIA 可点元素很少 + 窗口够大 + 内部几乎没有 UIA 元素」时启用（见 ScPixelsWanted），
    ;   普通窗口（Chrome/资源管理器等 UIA 已够用）不跑像素检测，避免多余标签和延迟
    if (popupActive ? (items.Length <= 3) : ScPixelsWanted(hwnd, items, parts)) {
        for it in ScCollectPixels(hwnd, parts) {
            ; 和 UIA 元素重合的像素框不要（UIA 已经标了）
            dup := false
            for ex in items {
                if (it.cx >= ex.l && it.cx <= ex.r && it.cy >= ex.t && it.cy <= ex.b) {
                    dup := true
                    break
                }
            }
            if (!dup)
                items.Push(it)
        }
    }
    ; ★ 当前窗口之上的同进程弹出菜单/下拉框（如 xiadan 的 DuiMenuWnd，UIA 只给一个空 Pane）：
    ;   弹窗是独立顶层小窗口，不在主窗的 UIA 树里，主窗可见区又把它的范围扣掉了 → 单独收集
    ;   （UIA 有内容就用 UIA，否则抓弹窗矩形做像素/菜单行检测；点击走 ScClickAt 点中心）
    if (!g_scStartMenu && !blocked) {
        popItems := []
        for pw in ScPopupWindows(hwnd) {
            ; 弹出菜单盖住的主窗元素先去掉（如资源管理器详细信息列表整行项横跨菜单区，
            ; 中心点在菜单左边界上导致可见区过滤没扣掉它们），否则会跟菜单项抢标签
            kept := []
            for ex in items {
                if (ex.cx >= pw[2] && ex.cx <= pw[4] && ex.cy >= pw[3] && ex.cy <= pw[5]) {
                    if (ex.elem) {
                        DllCall(SkVtbl(ex.elem, 2), "ptr", ex.elem, "int")
                        ex.elem := 0
                    }
                    continue
                }
                kept.Push(ex)
            }
            items := kept
            pitems := ScCollect(pw[1])
            if (pitems.Length = 0)
                pitems := ScCollectPixels(pw[1], [[pw[2], pw[3], pw[4], pw[5]]])
            ; 菜单项之间去重即可：菜单本来就叠在主窗上，坐标必然和底层文件行重合，
            ; 不能再拿主窗元素当「重复」把菜单项过滤掉
            for it in pitems {
                dup := false
                for ex in popItems {
                    if (it.cx >= ex.l && it.cx <= ex.r && it.cy >= ex.t && it.cy <= ex.b) {
                        dup := true
                        break
                    }
                }
                if (!dup)
                    popItems.Push(it)
            }
        }
        for it in popItems
            items.Push(it)
    }
    ; ★ 自绘标题栏对话框的「关闭 X」（如 xiadan 的 #32770 弹窗：标题栏是自绘的 ConditionToolBar，
    ;   UIA 只给空 Pane，像素检测也抓不到细线 X；但窗口里还藏着一个隐藏的 Button 子窗，位置正好是 X 的 32x32 命中区）
    ;   → 把「隐藏 + 在窗口右上角标题栏区」的 Button 子窗当成关闭按钮补进来（点击用鼠标点它中心）
    if (!g_scStartMenu && !blocked) {
        for it in ScHiddenTitleButtons(hwnd, parts) {
            dup := false
            for ex in items {
                if (it.cx >= ex.l && it.cx <= ex.r && it.cy >= ex.t && it.cy <= ex.b) {
                    dup := true
                    break
                }
            }
            if (!dup)
                items.Push(it)
        }
    }
    if (!g_scStartMenu) {
        for wi in ScCollectWindows(hwnd)
            items.Push(wi)
    }
    if (g_scStartMenu) {
        ; 开始菜单上弹着 XAML 右键菜单（Xaml_WindowedPopupClass 小窗）时：只标右键菜单里的项
        ; （菜单后面的磁贴/应用列表被盖住了，再标出来会和菜单项混在一起分不清哪个是菜单项）
        popOnly := false
        popItems := []
        for pw in ScStartPopupWindows() {
            for it in ScCollect(pw) {
                it.sm := 1
                popItems.Push(it)
            }
        }
        ; 快照范围先用「开始菜单所有元素」的包围盒算（整个菜单面板，别把任务栏/桌面也截进去）；
        ; 即使随后改成只标右键菜单项，底图仍保留完整菜单面板，不会露出后面的桌面
        g_scCapL := 100000, g_scCapT := 100000, g_scCapR := -100000, g_scCapB := -100000
        for it in items {
            if (it.l < g_scCapL)
                g_scCapL := it.l
            if (it.t < g_scCapT)
                g_scCapT := it.t
            if (it.r > g_scCapR)
                g_scCapR := it.r
            if (it.b > g_scCapB)
                g_scCapB := it.b
        }
        if (popItems.Length > 0) {
            ScReleaseItems(items)
            items := popItems
            popOnly := true
            for it in items {
                if (it.l < g_scCapL)
                    g_scCapL := it.l
                if (it.t < g_scCapT)
                    g_scCapT := it.t
                if (it.r > g_scCapR)
                    g_scCapR := it.r
                if (it.b > g_scCapB)
                    g_scCapB := it.b
            }
        }
        ; 托盘溢出浮窗被 SW_HIDE 藏着时对其子控件调 UIA Invoke 有卡死风险 → 一律走「还原后鼠标点中心」
        ; ★ 必须判本地 hwnd：此时 g_scTarget 还是上一轮的目标（开始菜单 CoreWindow），
        ;   判它会漏掉 ovfMode，溢出浮窗项就没打上 mc=1
        ovfMode := false
        if (g_scStartMenu && hwnd) {
            oc := Buffer(128, 0)
            if (DllCall("GetClassNameW", "ptr", hwnd, "ptr", oc, "int", 64)
                && StrGet(oc, "UTF-16") = "NotifyIconOverflowWindow")
                ovfMode := true
        }
        ; 自己的托盘图标（Shell_NotifyIcon 注册）记个标记 gmi=1（标签导出/测试定位用）
        trc := WmTrayIconRect()
        for it in items {
            it.sm := 1
            if (ovfMode)
                it.mc := 1
            if (trc && it.cx >= trc[1] && it.cx <= trc[3] && it.cy >= trc[2] && it.cy <= trc[4])
                it.gmi := 1
            if (onlyThumb) {
                it.tb := 1
                it.thumb := 1
            }
        }
        ; 开始菜单弹出时自动隐藏的任务栏也会滑出来：任务栏里的可点项（各应用按钮、托盘图标…）也标上
        if (!onlyThumb && !popOnly) {
            vx := SysGet(76), vw := SysGet(78)
            for th in ScTaskbarHwnds() {
                ; ★ 不能用 try WinGetPos(&wx,...)：失败时 AHK v2 会把 ByRef 变量置为未赋值，
                ;   下一行读 ww 抛 "This local variable has not been assigned a value"，
                ;   被 ScStart 的 catch 吞掉并 ScClose() → 长按后自动高亮闪一下/不出。
                tr := Buffer(16, 0)
                if !DllCall("GetWindowRect", "ptr", th, "ptr", tr, "int")
                    continue
                wx := NumGet(tr, 0, "int"), wy := NumGet(tr, 4, "int")
                ww := NumGet(tr, 8, "int") - wx, wh := NumGet(tr, 12, "int") - wy
                if (ww <= 0 || wx + ww - 20 > vx + vw)   ; 任务栏缩在屏幕外（没滑出来）→ 不标
                    continue
                g_scTrayHwnd := th
                trc := WmTrayIconRect()
                for it in ScCollect(th) {
                    it.tb := 1
                    if (trc && it.cx >= trc[1] && it.cx <= trc[3] && it.cy >= trc[2] && it.cy <= trc[4])
                        it.gmi := 1
                    items.Push(it)
                }
            }
        }
        ; 点任务栏按钮弹出的窗口缩略图浮窗（TaskListThumbnailWnd，band 6）：里面的每个缩略图（ListItem）也标上
        ; onlyThumb 模式下主目标就是缩略图浮窗，已在上面收集过，别重复标
        if (!popOnly && !onlyThumb) {
            th := DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr")
            if (th && DllCall("IsWindowVisible", "ptr", th, "int")) {
                g_scThumbHwnd := th
                for it in ScCollect(th) {
                    it.tb := 1
                    it.thumb := 1
                    items.Push(it)
                }
            }
        }
    }
    if (!g_scActive) {            ; 收集期间被取消：释放刚拿到的 UIA 元素
        ScReleaseItems(items)
        return true
    }
    if (items.Length = 0) {
        g_scActive := false
        ; ★ 自动高亮时收集到 0 个元素（开始菜单刚弹出 UIA 树还没建好等）：必须把占位标志和冷却一起清掉。
        ;   以前只清 g_scActive，g_scAutoHlActive 永远留 true → ScLongHoldAutoHlWait 每次都直接 return，
        ;   之后长按左Win 再也自动高亮不出来（直到重启脚本）。
        g_scAutoHlActive := false
        g_scLongAutoHlAt := 0
        if (blocked) {
            ToolTip("此窗口不启用字母提示点击（" proc "）")
            SetTimer(() => ToolTip(), -1200)
        } else {
            ToolTip("没有找到可点击的元素")
            SetTimer(() => ToolTip(), -900)
        }
        return false
    }
    g_scItems := items
    g_scTarget := hwnd
    ScAssignLabels()
    ; 建覆盖层这几毫秒不让热键插进来（ScClose 中途释放 GDI 会和绘制抢句柄）
    Critical "On"
    ok := ScShowOverlay()
    Critical "Off"
    if (!ok || !g_scActive) {
        ScClose()
        return false
    }
    g_scBuf := ""
    g_scCtrlRight := false
    g_scWatchMiss := 0
    g_scIH := InputHook("T30 M", "{Esc}{Backspace}")
    g_scIH.OnChar := ScOnChar
    g_scIH.OnEnd := ScOnEnd
    g_scIH.Start()
    SetTimer(ScWatch, 200)
    if (!g_scActive)              ; 初始化期间被取消
        ScClose()
    return true
    } catch Error as e {
        try FileAppend(e.Message " | line " e.Line " | " e.Extra "`n", A_Temp "\sc_err.log", "UTF-8")
        ScClose()
        return false
    }
}

; closeMenu=true：本次取消连「正被字母高亮标着的右键弹出菜单」一起关掉
;   （#d 高亮窗口 → 按住左Win 输入字母右键弹出菜单并自动高亮 → 轻点左Win/Esc 退出时，菜单别留在屏幕上）
;   鼠标点击路径（~*LButton/~*RButton）必须保持默认 false：点菜单项是要选中它，不能把菜单取消掉
ScClose(closeMenu := false) {
    global g_scActive, g_scHwnd, g_scItems, g_scBuf, g_scIH, g_scMenuHwnd, g_scMenuOwner, g_scAutoHlActive, g_scLongAutoHlSeq, g_scLongAutoHlAt
    global g_wmMenuHwnd, g_scTarget
    g_scAutoHlActive := false
    g_scLongAutoHlSeq += 1   ; 取消尚未触发的长按自动高亮等待
    g_scLongAutoHlAt := 0    ; 上一次覆盖层已收起：允许立刻再次长按触发自动高亮
    SetTimer(ScWatch, 0)
    g_scActive := false
    menuToClose := g_scMenuHwnd
    wmMenu := g_wmMenuHwnd
    if (closeMenu && !menuToClose && g_scTarget && (!wmMenu || g_scTarget != wmMenu)) {
        ; ScStart 在「再按一次取消」分支前已把 g_scMenuHwnd 清零 → 退回用 g_scTarget
        ; （菜单模式里它就是菜单窗口；Qt 弹窗等非 WS_POPUP 菜单走普通窗口模式时 g_scTarget 也是那个弹窗）
        if ScIsMenuPopupWindow(g_scTarget)
            menuToClose := g_scTarget
    }
    g_scMenuHwnd := 0
    g_scMenuOwner := 0
    g_scBuf := ""
    ; 自绘托盘菜单开着（正被本覆盖层标着字母）时，收覆盖层也把菜单收起（Esc / 取消）
    if (wmMenu)
        WmMenuClose()
    ; 系统/应用右键菜单正被本覆盖层标着字母（#32768 等）→ 定向投递取消消息把它也关掉
    if (closeMenu && menuToClose && !(wmMenu && menuToClose = wmMenu))
        ScCloseMenuWindow(menuToClose)
    if (g_scIH) {
        ih := g_scIH
        g_scIH := 0
        try ih.Stop()
    }
    if (g_scHwnd) {
        DllCall("DestroyWindow", "ptr", g_scHwnd)
        g_scHwnd := 0
    }
    ScRestoreStart()
    for it in g_scItems {
        if (it.elem) {
            DllCall(SkVtbl(it.elem, 2), "ptr", it.elem, "int")
            it.elem := 0
        }
    }
    g_scItems := []
    ScFreeGdi()
}

; 关闭正被字母高亮标着的右键弹出菜单（系统 #32768 / 应用自绘弹出菜单）。
; 只向菜单窗口本身定向 PostMessage 取消消息，不向任意前台窗口盲发 Esc（避免误伤应用，如取消对话）。
; 自绘托盘菜单（g_wmMenuHwnd）不走这里，由 ScClose 里的 WmMenuClose 负责。
ScCloseMenuWindow(menuHwnd) {
    global g_wmMenuHwnd
    if (!menuHwnd || (g_wmMenuHwnd && menuHwnd = g_wmMenuHwnd))
        return
    if !DllCall("IsWindow", "ptr", menuHwnd, "int")
        return
    if !DllCall("IsWindowVisible", "ptr", menuHwnd, "int")
        return
    ; 只关「菜单类」弹出窗口（#32768 / 带 WS_EX_TOOLWINDOW 或类名含 Popup 的小弹窗，如微信 Qt 菜单）；
    ; #32770 对话框等其它窗口不关（用户只是取消字母高亮，不该顺手把对话框关掉）
    if !ScIsMenuPopupWindow(menuHwnd)
        return
    ; 定向投递 Esc 按键消息给菜单窗口自身：系统菜单循环从所属线程消息队列取键盘消息，
    ; 收到 VK_ESCAPE 即取消菜单（实测记事本/资源管理器 #32768、微信 Qt 弹窗、Chrome 托盘菜单均生效）；
    ; 消息只发给该菜单窗口，前台应用收不到
    DllCall("PostMessageW", "ptr", menuHwnd, "uint", 0x0100, "uptr", 0x1B, "ptr", 0x00010001)   ; WM_KEYDOWN VK_ESCAPE
    DllCall("PostMessageW", "ptr", menuHwnd, "uint", 0x0101, "uptr", 0x1B, "ptr", 0xC0010001)   ; WM_KEYUP   VK_ESCAPE
}

; 是否是「右键弹出菜单」类窗口（取消字母高亮时允许连带关闭的窗口）。
;   · 系统菜单 #32768 → 是；
;   · 应用自绘菜单弹窗：微信托盘右键菜单是 Qt51514QWindowPopupSaveBits（style 0x16000000 没有 WS_POPUP，
;     只有 WS_EX_TOOLWINDOW + 类名含 Popup，尺寸 210x92）→ 必须放行，否则 #d/右键高亮它后轻点左Win 关不掉；
;   · #32770 对话框、自绘托盘菜单、任务栏/桌面/溢出浮窗、普通小工具窗（带 WS_EX_APPWINDOW）等一律不算。
ScIsMenuPopupWindow(h) {
    global g_wmMenuHwnd
    if (!h || !DllCall("IsWindow", "ptr", h, "int"))
        return false
    if (g_wmMenuHwnd && h = g_wmMenuHwnd)
        return false
    cls := Buffer(128, 0)
    if (!DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64))
        return false
    cn := StrGet(cls, "UTF-16")
    if (cn = "#32768")
        return true
    if (cn = "#32770" || cn = "AutoHotkeyGUI" || cn = "NotifyIconOverflowWindow" || cn = "Shell_TrayWnd"
        || cn = "Progman" || cn = "tooltips_class32" || cn = "Windows.UI.Core.CoreWindow"
        || cn = "ApplicationFrameWindow" || cn = "CabinetWClass" || cn = "TaskListThumbnailWnd"
        || ScIsImeWindow(h))
        return false
    ex := DllCall("GetWindowLongPtrW", "ptr", h, "int", -20, "ptr")
    ; WS_EX_APPWINDOW(0x40000) 的是任务栏窗口（不是菜单）；必须有 WS_EX_TOOLWINDOW(0x80)、类名含 Popup，
    ; 或本身就是 ScIsPopupWindow 认的小 WS_POPUP 弹窗（Chrome/Electron 自绘右键菜单等）
    if (ex & 0x40000) && !InStr(cn, "Popup")
        return false
    if !(ex & 0x80) && !InStr(cn, "Popup") && !ScIsPopupWindow(h)
        return false
    mr := Buffer(16, 0)
    if (!DllCall("GetWindowRect", "ptr", h, "ptr", mr, "int"))
        return false
    ww := NumGet(mr, 8, "int") - NumGet(mr, 0, "int")
    wh := NumGet(mr, 12, "int") - NumGet(mr, 4, "int")
    return (ww >= 30 && wh >= 30 && ww <= 800 && wh <= 1000)
}

; 开始菜单模式：把被藏起来的开始菜单窗口还原显示。
; （Win11 开始菜单在 ZBID_SYSTEM_TOOLS 这个更高的窗口 band 上，普通置顶窗口盖不住它，
;   所以显示提示层前先把它 ShowWindow(SW_HIDE) 藏起来、显示带字母的菜单快照；
;   关提示层时再 SW_SHOW 还原：菜单逻辑上还开着就恢复原样，逻辑上已关就只是把状态复位。）

; ScPick 兜底看门狗：ScInvokeElem 若卡在跨进程 UIA 调用里，由独立定时线程还原被藏的窗口
ScRestoreWatchdog() {
    global g_scActive
    if (!g_scActive) {
        ScRestoreStart()
    }
}

; 点任务栏项后开始菜单 CoreWindow 被留在 SW_HIDE（避免盖住缩略图浮窗）。
; Windows 的 Ctrl+Esc 只解除 DWM cloak，不会清掉 SW_HIDE，所以下次长按左Win / #d 之前要处理：
;   · 未 cloak（菜单逻辑仍开着）→ 直接 ShowWindow(SW_SHOW) 还原，返回 true 让调用方跳过 Ctrl+Esc；
;   · 已 cloak（Windows 已把菜单逻辑关闭，但 CoreWindow 还带着我们的 SW_HIDE）→ 照常发 Ctrl+Esc，
;     由 OnLWinLongHoldRestore 调 ScUnhideStartAfterCtrlEsc 清掉 SW_HIDE（cloak 没解开时 ShowWindow 无效）。
ScUnhidePendingStart() {
    global g_scNeedsStartUnhide
    if (!g_scNeedsStartUnhide)
        return false
    g_scNeedsStartUnhide := 0
    for ttl in ["启动", "开始", "Start"] {
        h := DllCall("FindWindowW", "wstr", "Windows.UI.Core.CoreWindow", "wstr", ttl, "ptr")
        if (!h)
            continue
        if (!ScWinCloaked(h) && !DllCall("IsWindowVisible", "ptr", h, "int")) {
            DllCall("ShowWindow", "ptr", h, "int", 5)
            return true
        }
    }
    return false
}

ScUnhideStartAfterCtrlEsc() {
    global g_scUnhideRetry
    stillCloaked := false
    for ttl in ["启动", "开始", "Start"] {
        h := DllCall("FindWindowW", "wstr", "Windows.UI.Core.CoreWindow", "wstr", ttl, "ptr")
        if (!h)
            continue
        if (ScWinCloaked(h)) {
            stillCloaked := true
            continue
        }
        if (!DllCall("IsWindowVisible", "ptr", h, "int"))
            DllCall("ShowWindow", "ptr", h, "int", 5)
    }
    ; Ctrl+Esc 解除 cloak 是异步的：5ms 时可能还没解开，最多再补两次
    if (stillCloaked && g_scUnhideRetry < 2) {
        g_scUnhideRetry += 1
        SetTimer(ScUnhideStartAfterCtrlEsc, -120)
    } else
        g_scUnhideRetry := 0
}

ScRestoreStart() {
    global g_scHiddenStart, g_scHiddenPops, g_scHiddenTray
    shown := 0
    if (g_scHiddenStart) {
        h := g_scHiddenStart
        g_scHiddenStart := 0
        if DllCall("IsWindow", "ptr", h, "int") {
            ok := true
            ; 缩略图浮窗被当成目标时（没开开始菜单、前台就是缩略图）：触发后系统已把它收掉，
            ; 前台已经不是它/开始菜单了就别翻出来
            cls := Buffer(128, 0)
            if (DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64) && StrGet(cls, "UTF-16") = "TaskListThumbnailWnd") {
                fg := WinExist("A")
                if !(fg = h || ScFgIsShellish(fg))
                    ok := false
            }
            if ok {
                DllCall("ShowWindow", "ptr", h, "int", 5)
                shown := h
            }
        }
    }
    for h in g_scHiddenPops {
        if DllCall("IsWindow", "ptr", h, "int")
            DllCall("ShowWindow", "ptr", h, "int", 5)
    }
    g_scHiddenPops := []
    ScRestoreTray()
    return shown
}

; 藏起开始菜单进程（StartMenuExperienceHost）的可见 XAML 弹出菜单窗口（右键菜单 Xaml_WindowedPopupClass 小窗）。
; 这些弹窗不随开始菜单 CoreWindow 的 ShowWindow(SW_HIDE) 一起隐藏，会继续盖在覆盖层上把标签挡住 →
; 显示开始菜单快照时一起藏起来（快照里已经截到菜单画面），关提示层时由 ScRestoreStart 还原。
; （EnumWindows 枚举不到这类 UWP 弹窗，只能用 FindWindowExW 按类名找）
ScStartPopupWindows() {
    global g_scTarget
    out := []
    tpid := 0
    if (g_scTarget)
        DllCall("GetWindowThreadProcessId", "ptr", g_scTarget, "uint*", &tpid)
    h := 0
    loop {
        h := DllCall("FindWindowExW", "ptr", 0, "ptr", h, "wstr", "Xaml_WindowedPopupClass", "ptr", 0, "ptr")
        if (!h)
            break
        if !DllCall("IsWindowVisible", "ptr", h, "int")
            continue
        pid := 0
        DllCall("GetWindowThreadProcessId", "ptr", h, "uint*", &pid)
        if (tpid && pid != tpid)
            continue
        ww := 0, wh := 0
        try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " h)
        catch
            continue
        if (ww < 60 || wh < 24 || ww > 1000 || wh > 1000)
            continue
        out.Push(h)
    }
    return out
}

ScHideStartPopups() {
    out := ScStartPopupWindows()
    for h in out
        DllCall("ShowWindow", "ptr", h, "int", 0)
    return out
}

; 开始菜单快照模式下把「本该藏着」的窗口重新藏回去（真菜单 / 任务栏 / 缩略图浮窗 / XAML 弹出菜单）。
; 系统偶发会在我们 SW_HIDE 之后又把开始菜单窗口显示出来：它在更高 band（ZBID_SYSTEM_TOOLS），
; 一显示就压在覆盖层上面，菜单快照和菜单项标签全被挡住，只剩任务栏那列标签可见
; （用户报的「长按左Win 有时候只有任务栏图标有字母高亮、系统菜单里的元素没有」）。
; 由 ScShowOverlay 建好后确认、$*LWin Up 松手时、ScWatch 每 200ms 兜底调用。
ScRehideStartMenu() {
    global g_scHiddenStart, g_scHiddenTray, g_scHiddenThumb, g_scHiddenPops
    for h in [g_scHiddenStart, g_scHiddenTray, g_scHiddenThumb] {
        if (h && DllCall("IsWindow", "ptr", h, "int") && DllCall("IsWindowVisible", "ptr", h, "int"))
            DllCall("ShowWindow", "ptr", h, "int", 0)
    }
    for h in g_scHiddenPops {
        if (h && DllCall("IsWindow", "ptr", h, "int") && DllCall("IsWindowVisible", "ptr", h, "int"))
            DllCall("ShowWindow", "ptr", h, "int", 0)
    }
}

; 还原被藏起来的任务栏（开始菜单模式里任务栏和菜单一样升到了 band 6，只能先藏再镜像）
ScRestoreTray() {
    global g_scHiddenTray
    if (g_scHiddenTray) {
        h := g_scHiddenTray
        g_scHiddenTray := 0
        if DllCall("IsWindow", "ptr", h, "int") {
            DllCall("ShowWindow", "ptr", h, "int", 5)
        }
    }
    ScRestoreThumb()
}

; 还原被藏起来的缩略图浮窗（TaskListThumbnailWnd 也是 band 6，先藏再镜像）。
; 触发缩略图项切换了窗口后，系统已经把浮窗收掉了 —— 别把它翻出来；
; 只有前台仍是浮窗本身、或开始菜单还开着时才还原（Esc / #d / 轻点左Win 取消都走这条）。
ScRestoreThumb() {
    global g_scHiddenThumb
    if (g_scHiddenThumb) {
        h := g_scHiddenThumb
        g_scHiddenThumb := 0
        if !DllCall("IsWindow", "ptr", h, "int")
            return
        fg := WinExist("A")
        if (fg = h || ScFgIsShellish(fg))
            DllCall("ShowWindow", "ptr", h, "int", 5)
    }
}

; 前台窗口是不是「外壳」类（开始菜单/任务栏/桌面/缩略图浮窗）：
; 是的话缩略图浮窗该还原显示；若是切过去的普通应用窗口，说明缩略图已被系统收掉，别再翻出来
ScFgIsShellish(fg) {
    if (!fg || IsStartLikeWindow(fg))
        return true
    c := Buffer(128, 0)
    DllCall("GetClassNameW", "ptr", fg, "ptr", c, "int", 64)
    cls := StrGet(c, "UTF-16")
    return (cls = "Shell_TrayWnd" || cls = "Shell_SecondaryTrayWnd" || cls = "Progman" || cls = "WorkerW" || cls = "TaskListThumbnailWnd")
}

; 释放一批元素项里的 UIA 元素引用
ScReleaseItems(items) {
    for it in items {
        if (it.elem) {
            DllCall(SkVtbl(it.elem, 2), "ptr", it.elem, "int")
            it.elem := 0
        }
    }
}

; 前台窗口变了就收起（连续两次对不上才关：前台偶发抖动一下不误关）
ScWatch() {
    global g_scActive, g_scTarget, g_scWatchMiss, g_scStartMenu, g_scThumbHwnd, g_scTrayHwnd
    global g_scMenuHwnd, g_scMenuOwner, g_scAutoHlActive
    if !g_scActive
        return
    ; 开始菜单模式：真菜单/任务栏/缩略图都被我们自己藏着，前台会掉到下面任意窗口（比如之前的 Chrome），
    ; 不能按前台变化判退出 —— 只靠 Esc / 再按 #d / 轻点左Win / 超时 收起
    ; 但系统/外壳偶发会把这些窗口又显示出来（压在覆盖层上面挡标签）→ 每 200ms 重新藏回去
    if g_scStartMenu {
        ScRehideStartMenu()
        return
    }
    ; ★ 不能用 WinExist("A")：右键菜单（如微信的 tray_icon_app 菜单）打开时它返回 0，
    ;   下面 fg = g_scMenuOwner 不成立 → 连续 2 次 miss 就把刚画出的菜单覆盖层关掉
    ;   （用户看到「右键菜单没有自动字母高亮」）。统一改用 GetForegroundWindow。
    fg := DllCall("GetForegroundWindow", "ptr")
    if (g_scMenuHwnd && (fg = g_scMenuOwner || fg = g_scMenuHwnd || !fg
        || DllCall("IsWindowVisible", "ptr", g_scMenuHwnd, "int"))) {
        ; 菜单窗口还开着（或前台是它的所属窗口/暂时为 0）→ 不判退出
        g_scWatchMiss := 0
        return
    }
    if (fg = g_scTarget || (g_scThumbHwnd && fg = g_scThumbHwnd) || (g_scTrayHwnd && fg = g_scTrayHwnd)) {
        g_scWatchMiss := 0
        return
    }
    g_scWatchMiss += 1
    if (g_scWatchMiss >= 2) {
        ; 自动高亮期间前台换到了另一个 explorer 窗口（如先弹出「网络」文件夹、紧接着弹出
        ; 网络发现 #32770 对话框）→ 别只是收起，直接把前台新窗口接上自动高亮
        wasAuto := g_scAutoHlActive
        ScClose()
        if (wasAuto)
            ScExplorerAutoHl(fg)
    }
}

ScOnChar(ih, ch) {
    global g_scActive, g_scBuf, g_scWinDown, g_scWinUsed, g_scCtrlRight
    if !g_scActive
        return
    if (StrLen(ch) != 1)
        return
    ; 按住 Ctrl 再输入字母 = 右键点击对应元素（取代原「按住左Win+字母」）。
    ; InputHook 开了 "M"（允许修饰键组合产生文本）：Ctrl+字母 会以控制字符 Chr(1..26) 传进来 → 映射回 a-z 并标记右键
    code := Ord(ch)
    if (code >= 1 && code <= 26) {
        ch := Chr(code + 96)
        g_scCtrlRight := true
    } else if (GetKeyState("Ctrl", "P")) {
        g_scCtrlRight := true
    } else {
        g_scCtrlRight := false
    }
    if (!RegExMatch(ch, "[a-z]"))
        return
    if (g_scWinDown)
        g_scWinUsed := true
    g_scBuf .= ch
    ScMatchBuf()
}

; 按当前缓冲匹配标签（标签要么全是单字母，要么全是双字母，不会混）：
;   · 输入到完整标签 → 立刻触发
;   · 只是双字母的第一位（是某些标签的前缀）→ 继续等第二个字母
;   · 对不上任何标签 → 清空缓冲重新输入
ScMatchBuf() {
    global g_scActive, g_scBuf, g_scItems
    if !g_scActive
        return
    len := StrLen(g_scBuf)
    prefix := false
    for it in g_scItems {
        lb := it.label
        if (lb = g_scBuf) {
            ScPick(it)
            return
        }
        if (StrLen(lb) > len && SubStr(lb, 1, len) = g_scBuf)
            prefix := true
    }
    if (!prefix)
        g_scBuf := ""
}

ScOnEnd(ih) {
    global g_scActive, g_scIH, g_scBuf
    if !g_scActive
        return
    if (ih != g_scIH)
        return
    if (ih.EndReason = "EndKey" && ih.EndKey = "Backspace") {
        if (StrLen(g_scBuf) > 0)
            g_scBuf := SubStr(g_scBuf, 1, StrLen(g_scBuf) - 1)
        try ih.Start()
        return
    }
    ; Esc / 超时 / 其他 → 收起（连高亮中的右键菜单一起关掉）
    ScClose(true)
}

; 收起标签 → 触发元素 → 释放全部 UIA 元素
ScPick(it) {
    global g_scItems, g_scHwnd, g_scActive, g_scBuf, g_scIH, g_scWinDown, g_scCtrlRight, g_scStartMenu
    global g_scMenuHwnd, g_scMenuOwner, g_scHiddenStart, g_scNeedsStartUnhide
    global g_scReFg, g_scReSnap, g_scReStartMenu, g_scReWasPopup, g_scReT0, g_scReCand, g_scReCandTick
    global g_scReCx, g_scReCy, g_scRePtHwnd, g_scReRightClick, g_scAutoHlActive, g_scTarget
    g_scAutoHlActive := false
    ; 按住 Ctrl 再输入字母 = 右键点击（不再看左Win：左Win 按住时字母是普通左键点击）
    rightClick := (g_scCtrlRight || GetKeyState("Ctrl", "P"))
    g_scCtrlRight := false
    SetTimer(ScWatch, 0)
    g_scActive := false
    g_scMenuHwnd := 0
    g_scMenuOwner := 0
    g_scBuf := ""
    if (g_scIH) {
        ih := g_scIH
        g_scIH := 0
        try ih.Stop()
    }
    if (g_scHwnd) {
        DllCall("DestroyWindow", "ptr", g_scHwnd)
        g_scHwnd := 0
    }
    ScFreeGdi()
    ; ★ 立刻清空全局 g_scItems、把旧元素表存成本地 oldItems：
    ;   缩略图点击路径要 Sleep ~1s（ScInvokeElem 里 500ms + 下面 450ms），
    ;   期间 ScExplorerAutoHl 已经可能为切过去的新窗口启动新一轮 ScStart（写入新的 g_scItems）。
    ;   若等到本函数末尾才清空全局 g_scItems，会把新提示层的元素表抹成空数组
    ;   （覆盖层还在、InputHook 还在，但输入任何字母 ScMatchBuf 都匹配不到 → 看似「没反应」）。
    oldItems := g_scItems
    g_scItems := []
    ; 触发前记录：前台窗口 + 当前所有顶层窗口快照 + 点击点处的顶层窗口
    ; （用于发现点击后新弹出的窗口：右键菜单、对话框、新开的资源管理器窗口等）
    g_scReFg := DllCall("GetForegroundWindow", "ptr")
    g_scReSnap := ScSnapWindows()
    g_scReStartMenu := g_scStartMenu
    g_scReWasPopup := ScIsPopupWindow(g_scReFg)
    g_scReCx := it.HasProp("ix") ? it.ix : it.cx, g_scReCy := it.HasProp("iy") ? it.iy : it.cy
    g_scRePtHwnd := ScRootWindowAt(it.cx, it.cy)
    g_scReRightClick := rightClick
    ; 任务栏项（开始菜单快照模式）：点任务栏图标 = 开始菜单逻辑上关闭。
    ; 别把藏起来的开始菜单 CoreWindow 翻回来（它在更高 band，会盖住缩略图浮窗），
    ; 但也别让它永远停在 SW_HIDE —— 记下待还原标记，下次长按左Win / #d 前由 ScUnhidePendingStart 还原。
    if (it.HasProp("tb") && it.tb && !(it.HasProp("thumb") && it.thumb) && g_scHiddenStart) {
        cls := Buffer(128, 0)
        if (DllCall("GetClassNameW", "ptr", g_scHiddenStart, "ptr", cls, "int", 64)
            && StrGet(cls, "UTF-16") = "Windows.UI.Core.CoreWindow")
            g_scNeedsStartUnhide := 1
        g_scHiddenStart := 0
    }
    ; 兜底：万一 ScInvokeElem 卡在跨进程 UIA/Shell COM 调用里，由独立定时线程强制还原被藏的窗口
    SetTimer(ScRestoreWatchdog, -1800)
    ; ★ 点击前记录资源管理器窗口标题：左侧树节点单击的 UIA Invoke 返回时导航可能已经完成、
    ;   标题已变成新文件夹；若等 ScInvokeElem 之后再取基线，就会把新标题当基线 →
    ;   阶段 1 永远等不到标题变化 → 不自动高亮（用户反馈：点快速访问里的文件夹偶尔不高亮）
    exBaseTitle := ""
    if (!rightClick && g_scTarget && ScIsExplorerWindow(g_scTarget)) {
        tb0 := Buffer(512, 0)
        DllCall("GetWindowTextW", "ptr", g_scTarget, "ptr", tb0, "int", 255)
        exBaseTitle := StrGet(tb0)
    }
    ScInvokeElem(it, rightClick)
    SetTimer(ScRestoreWatchdog, 0)
    ; 资源管理器窗口里点了文件列表项（文件夹双击进入）或左侧树节点（单击导航）：
    ; 同一个窗口会加载新文件夹内容 → 盯住它，等文件列表加载稳定后自动字母高亮一次
    if (!rightClick && g_scTarget && ScIsExplorerWindow(g_scTarget)
        && !(it.HasProp("win") && it.win) && !(it.HasProp("tb") && it.tb) && !(it.HasProp("thumb") && it.thumb)
        && (it.ct = 50007 || it.ct = 50029 || it.ct = 50024))
        ; 只有从文件列表里进文件夹（双击文件夹）才允许走混合快路径：此时外壳部分（功能区/地址栏/导航树）不变；
        ; 点左侧树节点导航时树可能展开/滚动，缓存的树项位置会失效 → 仍走完整收集
        ScExNavStart(g_scTarget, it.ct = 50007 || it.ct = 50029, exBaseTitle)
    ; 缩略图项：Invoke 是异步切窗口（约 0.3-0.5s 后前台才变），等一下再还原窗口，
    ; 否则还原缩略图浮窗时前台还是它，会把它又翻出来
    if (it.thumb)
        Sleep 450
    ; 开始菜单模式：菜单窗口还藏着 —— 触发完把窗口显示回来（逻辑上菜单已关的话不会画出来，只把状态复位）
    ScRestoreStart()
    for x in oldItems {
        if (x.elem) {
            DllCall(SkVtbl(x.elem, 2), "ptr", x.elem, "int")
            x.elem := 0
        }
    }
    ; 单击/右键触发后：若弹出新窗口，自动对新窗口做一次字母高亮（见 ScRehighlightTick）
    g_scReT0 := A_TickCount
    g_scReCand := 0
    g_scReCandTick := 0
    SetTimer(ScRehighlightTick, 50)
}

; 当前所有顶层窗口句柄快照（Map: hwnd → 1），用于右键后找新出现的菜单窗口
ScSnapWindows() {
    global g_scEnumAll
    g_scEnumAll := []
    cb := CallbackCreate(ScEnumProc, "F", 2)
    DllCall("EnumWindows", "ptr", cb, "ptr", 0)
    CallbackFree(cb)
    m := Map()
    for w in g_scEnumAll
        m[w[1]] := 1
    return m
}

; h 是不是小弹出菜单窗口（经典菜单 #32768 / 应用自绘弹出菜单如 xiadan 的 DuiMenuWnd）
ScIsPopupWindow(h) {
    if (!h)
        return false
    cls := Buffer(128, 0)
    DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64)
    cn := StrGet(cls, "UTF-16")
    if (cn = "#32768")
        return true
    ; 托盘「显示隐藏图标」溢出浮窗也在更高的 band（ZBID_SYSTEM_TOOLS），普通置顶覆盖层压不过它，
    ; 必须走开始菜单那套「藏窗口 + 截底图 + 画标签」快照模式，不能走单窗口模式
    if (cn = "NotifyIconOverflowWindow")
        return false
    ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " h)
    catch
        return false
    if (ww >= 40 && wh >= 40 && ww <= 600 && wh <= 800) {
        st := DllCall("GetWindowLongW", "ptr", h, "int", -16, "uint")
        if (st & 0x80000000)       ; WS_POPUP
            return true
    }
    return false
}

; 右键后在快照之外新出现的可见小顶层窗口（菜单/下拉框）；没有返回 0
; 输入法/TSF 候选窗及其承载的系统框架窗：不是应用弹出的菜单，不该触发自动字母高亮
ScIsImeWindow(h) {
    if (!h)
        return false
    cls := Buffer(128, 0)
    DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64)
    cn := StrGet(cls, "UTF-16")
    return (cn = "CiceroUIWndFrame" || cn = "IME" || cn = "MSCTFIME UI"
        || cn = "EdgeUiInputTopWndClass" || cn = "InputIndicator" || cn = "ApplicationFrameWindow")
}

ScFindNewPopup(snap) {
    global g_scEnumAll, g_scReFg
    g_scEnumAll := []
    cb := CallbackCreate(ScEnumProc, "F", 2)
    DllCall("EnumWindows", "ptr", cb, "ptr", 0)
    CallbackFree(cb)
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    myPid := DllCall("GetCurrentProcessId", "uint")
    best := 0, bestA := 0
    for w in g_scEnumAll {
        h := w[1], l := w[2], t := w[3], r := w[4], b := w[5]
        if (snap.Has(h) || r <= l || b <= t)
            continue
        if !DllCall("IsWindowVisible", "ptr", h, "int")
            continue
        if DllCall("IsIconic", "ptr", h, "int")
            continue
        pid := 0
        DllCall("GetWindowThreadProcessId", "ptr", h, "uint*", &pid)
        cls := Buffer(128, 0)
        DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64)
        cn := StrGet(cls, "UTF-16")
        ; ★ 托盘图标的右键菜单 #32768 属于本 AHK 进程，不能因为 pid = myPid 跳过；
        ;   本脚本自绘的托盘菜单（g_wmMenuHwnd）不走这里 —— 它的高亮统一由 WmMenuAutoHl 触发
        ;   （若这里也把它当新弹窗，会和 WmMenuAutoHl 同时各调一次 ScStart，后者命中
        ;    「if g_scActive → ScClose」把刚画出的覆盖层关掉 = 菜单标签闪一下没了）
        if (pid = myPid && cn != "#32768")
            continue
        if (r <= vx || l >= vx + vw || b <= vy || t >= vy + vh)
            continue
        if ScWinCloaked(h)
            continue
        ww := r - l, hh := b - t
        if (ww > 1000 || hh > 1000 || ww < 30 || hh < 16)   ; 只要菜单/下拉这种小窗
            continue
        ; 托盘溢出浮窗若是「刚从它的快照里点过、被 ScRestoreStart() 还原」的同一个窗口，
        ; 就不是新弹出的菜单（否则会在真正的 #32768 右键菜单出现前 120ms 停表误标它）；
        ; 但点托盘箭头新开溢出浮窗时 g_scReFg != ovf，必须照常识别为弹窗并自动高亮
        if (cn = "NotifyIconOverflowWindow" && g_scReFg = h)
            continue
        if (ScIsImeWindow(h) || cn = "SysShadow" || cn = "Static" || cn = "tooltips_class32"
            || cn = "Windows.UI.Core.CoreWindow")
            continue
        a := ww * hh
        if (a > bestA)
            bestA := a, best := h
    }
    return best
}

; 屏幕 (x,y) 处最上层的顶层窗口（WindowFromPoint 的 POINT 按值传：x64 打包成 int64，低 32 位=x、高 32 位=y）
ScRootWindowAt(x, y) {
    w := DllCall("WindowFromPoint", "int64", (y << 32) | (x & 0xFFFFFFFF), "ptr")
    if (!w)
        return 0
    return DllCall("GetAncestor", "ptr", w, "uint", 2, "ptr")     ; GA_ROOT = 2
}

; 右键后轮询：发现新出现的右键菜单 → 自动再做一次字母高亮（ScStart）
ScRehighlightTick() {
    global g_scActive, g_scReFg, g_scReSnap, g_scReStartMenu, g_scReWasPopup, g_scReT0, g_scReCand, g_scReCandTick
    global g_scReCx, g_scReCy, g_scRePtHwnd, g_scReRightClick, g_scNeedsStartUnhide, g_wmMenuHwnd
    ; 超时检查放在最前面：下面「开始菜单/搜索」分支会提前 return，
    ; 若只在末尾判超时，残留定时器会一直跑，等下次长按左Win 弹菜单时误触发 ScStart() 自动字母高亮
    if (A_TickCount - g_scReT0 >= 2500) {
        SetTimer(ScRehighlightTick, 0)
        return
    }
    ; 点击原本不在开始菜单里，随后用户自己长按左Win 弹出系统菜单：
    ; 「搜索」CoreWindow 是新前台，但这是用户主动开菜单，不是点击弹出的窗口 → 停表，别自动高亮
    if (!g_scReStartMenu && IsStartLikeWindow(DllCall("GetForegroundWindow", "ptr"))) {
        SetTimer(ScRehighlightTick, 0)
        return
    }
    ; ★ 兜底：右键点击后新出现的 #32768 系统菜单（托盘图标右键菜单等）就是当前窗口。
    ;   这类菜单的前台可能是 AHK 自身脚本窗口或已还原的托盘溢出浮窗，
    ;   走 fgNew / ptMenu / ScFindNewPopup 的多层判断容易被抢目标或提前停表；
    ;   直接按类名锁定新菜单句柄并显式高亮，绕开前台归属与进程判断。
    if (g_scReRightClick) {
        mh := DllCall("FindWindowW", "wstr", "#32768", "ptr", 0, "ptr")
        if (mh && DllCall("IsWindowVisible", "ptr", mh, "int") && !g_scReSnap.Has(mh)) {
            if (g_scReCand != mh) {
                g_scReCand := mh
                g_scReCandTick := A_TickCount
            } else if (A_TickCount - g_scReCandTick >= 120) {
                SetTimer(ScRehighlightTick, 0)
                if (g_scActive)
                    ScClose()
                RunAsync(() => ScStart(mh, true))
            }
            return
        }
    }
    if (g_scActive) {               ; 期间已有别的提示层开着 → 放弃
        SetTimer(ScRehighlightTick, 0)
        return
    }
    ; 点任务栏项后开始菜单 CoreWindow 仍留在 SW_HIDE，等下次长按左Win/#d 还原；
    ; 但任务栏按钮弹出的缩略图浮窗是新窗口，要逐项字母高亮（显式传 th，别让 ScStart 拉回开始菜单模式）
    if (g_scNeedsStartUnhide) {
        th := DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr")
        if (th && DllCall("IsWindowVisible", "ptr", th, "int")) {
            if (g_scReCand != th) {
                g_scReCand := th
                g_scReCandTick := A_TickCount
            } else if (A_TickCount - g_scReCandTick >= 150) {
                SetTimer(ScRehighlightTick, 0)
                RunAsync(() => ScStart(DllCall("FindWindowW", "wstr", "TaskListThumbnailWnd", "ptr", 0, "ptr")))
            }
        } else if (A_TickCount - g_scReT0 >= 400) {
            ; 没弹出缩略图浮窗（如点了托盘箭头弹出溢出浮窗）→ 别一直卡在这个分支，
            ; 清掉待还原标记，继续走下面的「新窗口/新菜单自动高亮」检测
            g_scNeedsStartUnhide := 0
        } else
            return
    }
    el := A_TickCount - g_scReT0
    fg := DllCall("GetForegroundWindow", "ptr")
    ; 前台变成了点击前不存在的新窗口（对话框、新开的资源管理器/程序窗口等）
    ; ★ 排除本 AHK 进程自己的窗口：托盘图标右键菜单弹出时前台会是本脚本主窗，
    ;   它会被误当成 fgNew 抢走目标（真正的目标是 #32768 菜单本身）
    ; ★ 从溢出浮窗快照点出来的场景里，还原的溢出浮窗也不是新窗口
    myPid := DllCall("GetCurrentProcessId", "uint")
    fgPid := 0
    DllCall("GetWindowThreadProcessId", "ptr", fg, "uint*", &fgPid)
    ovf := DllCall("FindWindowW", "wstr", "NotifyIconOverflowWindow", "ptr", 0, "ptr")
    ovfFromClick := (ovf && g_scReFg = ovf)
    fgNew := (fg && fg != g_scReFg && !g_scReSnap.Has(fg) && fgPid != myPid
        && (!ovfFromClick || fg != ovf)
        && DllCall("IsWindowVisible", "ptr", fg, "int") && !ScWinCloaked(fg) && !ScIsImeWindow(fg))
    ; 点击点被新弹出的窗口盖住了？（开始菜单的 Xaml_WindowedPopupClass、经典 #32768、应用自绘弹窗都算）
    ; 必须排除点击前快照里已有的窗口：菜单关掉后露出的是原来的主窗，不是新弹窗
    cur := ScRootWindowAt(g_scReCx, g_scReCy)
    ; ★ 本脚本自绘的托盘菜单（g_wmMenuHwnd）不算「点击点被新弹窗盖住」：它由 WmMenuAutoHl 单独触发高亮，
    ;   否则这里 RunAsync(ScStart(c)) 会和 WmMenuAutoHl 的 ScAutoHighlight 撞车（双 ScStart → 闪一下没了）
    ptMenu := (cur && cur != g_scRePtHwnd && !g_scReSnap.Has(cur)
        && !(g_wmMenuHwnd && cur = g_wmMenuHwnd)
        && (!ovfFromClick || cur != ovf)
        && DllCall("IsWindowVisible", "ptr", cur, "int") && !ScWinCloaked(cur) && !ScIsImeWindow(cur))
    cand := ScFindNewPopup(g_scReSnap)
    ; 菜单窗口句柄可能被 Windows 复用（不在「新窗口」快照里）→ 直接查前台之上的 #32768 菜单兜底
    if (!cand && !g_scReStartMenu) {
        for pw in ScPopupWindows(fg) {
            cls := Buffer(128, 0)
            DllCall("GetClassNameW", "ptr", pw[1], "ptr", cls, "int", 64)
            if (StrGet(cls, "UTF-16") = "#32768" && !ScIsImeWindow(pw[1]) && pw[4] - pw[2] >= 80 && pw[5] - pw[3] >= 100) {
                cand := pw[1]
                break
            }
        }
    }
    if ((g_scReStartMenu || g_scReWasPopup || IsStartLikeWindow(fg)) && !fgNew) {
        ; 开始菜单/搜索面板里的右键菜单（Win11 是 Xaml_WindowedPopupClass 小窗盖在点击点上，不新建可枚举的顶层窗口，
        ; 前台可能还是「搜索」或变「启动」）、弹出菜单的子菜单（同一个弹窗窗口）：
        ; 检测到点击点被弹窗盖住后等 ~120ms（画完）再重标；没检测到（如任务栏跳转列表不盖点击点）900ms 兜底重标一次
        if (ptMenu || cand) {
            c := ptMenu ? cur : cand
            if (g_scReCand != c) {
                g_scReCand := c
                g_scReCandTick := A_TickCount
            } else if (A_TickCount - g_scReCandTick >= 120) {
                SetTimer(ScRehighlightTick, 0)
                ; ★ 必须把刚弹出的菜单/弹窗句柄显式传进去：托盘溢出浮窗右键菜单弹出时
                ;   前台会变成 AHK 自己的主窗、溢出浮窗也被还原可见，无参 ScStart() 会错把
                ;   溢出浮窗当成目标（菜单 #32768 盖在标签上，看起来像「没自动高亮」）
                RunAsync(() => ScStart(c))
            }
            return
        }
        ; 只有右键才走 900ms 兜底：左键点任务栏启动程序（cmd.exe 等）可能需要 >900ms 才抢到前台，
        ; 若此时兜底 ScStart() 会再次进入开始菜单快照模式把任务栏/菜单重新藏起来
        if (el >= 900 && g_scReRightClick) {
            SetTimer(ScRehighlightTick, 0)
            fc := g_scReCand
            RunAsync(() => ScStart(fc))
        }
        return
    }
    if (ptMenu || cand || fgNew) {
        ; 新弹出窗口 / 菜单 / 点击点被新窗口盖住：等它稳定 ~120ms（画完、UIA 树建好）再标
        ; 优先级：新前台窗口（属性对话框等） > 新弹窗 > 点击点被新窗口盖住
        tgt := fgNew ? fg : (cand ? cand : cur)
        c := tgt
        if (g_scReCand != c) {
            g_scReCand := c
            g_scReCandTick := A_TickCount
        } else if (A_TickCount - g_scReCandTick >= 120) {
            SetTimer(ScRehighlightTick, 0)
            if (tgt)
                ScAutoHighlight(tgt)                   ; 与 SHOW/ACTIVATED 路径共用去重，防止双路触发互相关掉覆盖层
            else
                RunAsync(() => ScStart())
            return
        }
        return
    }
}

; ============================================================
; explorer.exe 新窗口自动字母高亮（2027-01-01）
;   挂在 EventMessageHandler 的 SHOW / ACTIVATED 自动置顶之后：
;   新出现的 explorer.exe 窗口自动高亮一次（原 WH_KEYBOARD_LL 按键监听方案已撤销）。
;   SHOW 与 ACTIVATED 会对同一窗口各来一次，用 g_scAutoHlSeen 按句柄去重。
; ============================================================
g_scAutoHlSeen := Map()       ; hwnd → 上次自动高亮时间（SHOW/ACTIVATED 与点击重标两条路径共用）
g_scAutoHlActive := false     ; 当前覆盖层是不是「自动高亮」产生的（区别于用户手动 #d）
g_scLongAutoHlSeq := 0        ; 长按左Win 自动高亮的任务序号（用于取消过期的等待定时器）
g_scLongAutoHlAt := 0         ; 上次发起长按自动高亮的时间（防 Restore 与 Up 两路各触发一次互相 toggle）
g_scSmTries := 0              ; 开始菜单 UIA 收集 0 项时的重试次数（调试日志用）
g_scStatusText := ""          ; ScCollect 顺带抓到的状态栏文本（「N 个项目」/「正在处理…」）
g_scTargetStatus := ""        ; ScStart 收集目标窗口时的状态栏文本（导航监听基线用）
g_scReT0 := 0

ScExplorerAutoHlInit() {
    global g_scAutoHlSeen, g_scAutoHlActive, g_scReT0
    g_scAutoHlSeen := Map()
    g_scAutoHlActive := false
    g_scReT0 := 0
}

; 自动高亮统一入口：SHOW/ACTIVATED 置顶后（ScExplorerAutoHl）和点击重标（ScRehighlightTick）
; 两条路径都会发现同一个新窗口，若各调一次 ScStart/ScStartOneWindow，第二次会命中
; 「if g_scActive → ScClose()」把第一次刚画出来的覆盖层关掉（实测点「网络」弹出的 #32770
; 对话框高亮闪一下就没了）。这里用同一份 g_scAutoHlSeen 去重，且同一窗口已在高亮时直接返回，
; 不复用 #d 手动热键的「再按一次收起」语义。
ScAutoHighlight(hwnd) {
    global g_scAutoHlSeen, g_scAutoHlActive, g_scActive, g_scTarget, g_scMenuHwnd
    if (!hwnd || !DllCall("IsWindow", "ptr", hwnd, "int"))
        return
    now := A_TickCount
    if (g_scAutoHlSeen.Has(hwnd) && now - g_scAutoHlSeen[hwnd] < 2000)
        return
    if (g_scActive && (g_scTarget = hwnd || g_scMenuHwnd = hwnd))
        return
    g_scAutoHlSeen[hwnd] := now
    if (g_scAutoHlSeen.Count > 200) {
        for h, t in g_scAutoHlSeen {
            if (now - t > 5000)
                g_scAutoHlSeen.Delete(h)
        }
    }
    if (g_scActive)
        ScClose()
    g_scAutoHlActive := true
    RunAsync(() => ScStart(hwnd, true))
}

; 长按左Win 弹出系统菜单后自动字母高亮菜单和任务栏（用户长按就是为了操作它们，不必再按 #d）。
; 等菜单真正到前台再标；若期间触发了慢按 Win+组合键（g_lwinCombo）或菜单已关，就放弃，
; 避免把慢按 #e/#w/#c 等组合键的菜单关掉流程搅乱。
ScLongHoldAutoHlSchedule() {
    global g_scLongAutoHlSeq
    seq := ++g_scLongAutoHlSeq
    ; ★ 必须是一次性定时器（负周期）：用正 30 会变成每 30ms 重复触发，
    ;   且下面用新 lambda 调 SetTimer(..., 0) 根本停不掉原定时器 → 每 1500ms 重跑一次 ScStart
    ;   把覆盖层 toggle 关掉（「闪一下」），还会残留定时器。
    SetTimer(() => ScLongHoldAutoHlWait(seq, A_TickCount), -30)
}

ScLongHoldAutoHlWait(seq, t0, tBase := 0) {
    global g_scLongAutoHlSeq, g_scActive, g_lwinCombo, g_scAutoHlActive, g_scLongAutoHlAt
    if (seq != g_scLongAutoHlSeq)
        return
    if (!tBase)
        tBase := t0
    ; ★ 总时限 900→2500ms：开机后第一次弹开始菜单（冷启动 + 动画 + UIA 建树）实测可能 >0.9s，
    ;   旧 900ms 直接放弃 = 用户看到「长按左Win 菜单弹出来了但没有字母」
    if (A_TickCount - tBase > 2500 || g_lwinCombo)
        return
    ; ★ 菜单前台已到「搜索」小窗 ≠ 整屏开始菜单窗口已解除 DWM cloak。
    ;   cloak 未解开时 ScFindStartMenuWindow() 返回 0，ScStart 会拿小搜索窗去收集，
    ;   拿到 0 个元素或卡住 → 长按后不自动高亮（偶发）。等整屏菜单就绪再触发。
    if (!IsStartLikeWindow(DllCall("GetForegroundWindow", "ptr")) || !ScFindStartMenuWindow()) {
        SetTimer(() => ScLongHoldAutoHlWait(seq, t0, tBase), -30)
        return
    }
    ; OnLWinLongHoldRestore 与 $*LWin Up 两路都会调度，且 ScStart 是异步的：
    ; 若两次都在 g_scActive 置位前通过检查，后会命中 ScStart 的「if g_scActive → ScClose」
    ; 把刚画出的覆盖层关掉 = 用户看到的「闪一下」。这里用时间戳 + 活动态双重去重。
    if (g_scActive || A_TickCount - g_scLongAutoHlAt < 1500)
        return
    ; 占位标志 g_scAutoHlActive 还亮着但早已超过 1.5s 冷却、覆盖层又没起来：
    ; 说明上一次自动高亮的 ScStart 中途失败没收尾（旧版会把标志永久留 true → 长按再也不高亮）→ 按过期清掉
    if (g_scAutoHlActive)
        g_scAutoHlActive := false
    g_scLongAutoHlAt := A_TickCount
    g_scAutoHlActive := true
    RunAsync(() => ScLongHoldAutoHlRun(seq, tBase))
}

; 长按自动高亮的实际执行：ScStart 返回 false（开始菜单 UIA 还没建好、收集到 0 个元素等）时
; 清掉占位标志并在总时限内重试，避免「菜单弹出来了但字母永远不出来」
ScLongHoldAutoHlRun(seq, tBase) {
    global g_scLongAutoHlSeq, g_scActive, g_scAutoHlActive, g_scLongAutoHlAt
    ok := ScStart(0, true)
    if (ok || g_scActive)
        return
    g_scAutoHlActive := false
    g_scLongAutoHlAt := 0
    try FileAppend(A_TickCount " longhold-autohl fail seq=" seq " dt=" (A_TickCount - tBase) "`n", A_Temp "\sc_long.log", "UTF-8")
    if (seq != g_scLongAutoHlSeq || A_TickCount - tBase > 2500)
        return
    SetTimer(() => ScLongHoldAutoHlWait(seq, A_TickCount, tBase), -120)
}

ScExplorerAutoHlSchedule(hwnd) {
    if (!hwnd)
        return
    ; 延迟 150ms：等窗口画完、UIA 树建好，也避免事件回调占住主线程
    SetTimer(() => ScExplorerAutoHl(hwnd), -150)
}

ScExplorerAutoHl(hwnd) {
    global g_scActive, g_lwinHeld, g_scAutoHlActive, g_scTarget, g_scStartMenu
    if (!hwnd || !DllCall("IsWindow", "ptr", hwnd, "int"))
        return
    ; 左Win 长按弹系统菜单中 → 不插手
    ; ★ 不能用 g_scReT0（点击重标 2500ms）挡：从任务栏缩略图切到「已打开」的资源管理器窗口时
    ;   ScRehighlightTick 的 fgNew 不成立，只能靠这里的 ACTIVATED 分支兜底
    if (g_lwinHeld)
        return
    ; 提示层开着时：若是自动高亮且对象已不是前台（如先弹出「网络」文件夹、紧接着弹出网络发现
    ; #32770 对话框），允许换到新前台窗口；用户手动 #d 的高亮不打断
    if (g_scActive) {
        if (!g_scAutoHlActive || g_scStartMenu || g_scTarget = DllCall("GetForegroundWindow", "ptr"))
            return
    }
    if (!DllCall("IsWindowVisible", "ptr", hwnd, "int") || DllCall("IsIconic", "ptr", hwnd, "int") || ScWinCloaked(hwnd))
        return
    if (IsStartLikeWindow(hwnd) || ScIsImeWindow(hwnd))
        return
    try {
        if (WinGetProcessName("ahk_id " hwnd) != "explorer.exe")
            return
    } catch
        return
    cls := Buffer(128, 0)
    DllCall("GetClassNameW", "ptr", hwnd, "ptr", cls, "int", 64)
    cn := StrGet(cls, "UTF-16")
    if (cn = "Shell_TrayWnd" || cn = "Shell_SecondaryTrayWnd" || cn = "Progman" || cn = "WorkerW"
        || cn = "TaskListThumbnailWnd" || cn = "Xaml_WindowedPopupClass" || cn = "SysShadow"
        || cn = "tooltips_class32" || cn = "Static" || cn = "ScHintOverlay" || cn = "#32768"
        || cn = "NotifyIconOverflowWindow")
        ; 托盘溢出浮窗在 band 6，由 ScStart 的快照模式专门处理；
        ; 这里若放进 ScIsInputFocus 的 UIA 调用，会在它还原/右键菜单出现时卡死主线程
        return
    ; 输入状态（如 Win+R 的「运行」对话框也是 explorer.exe）不高亮
    if (ScIsInputFocus(hwnd))
        return
    ScAutoHighlight(hwnd)
}

; 窗口是否处于「输入状态」：焦点子控件是 Edit/TextBox/RichEdit/ComboBox、
; 有闪烁插入符，或 UIA 焦点元素支持 ValuePattern / 是 Edit、ComboBox。
ScIsInputFocus(h) {
    pid := 0
    tid := DllCall("GetWindowThreadProcessId", "ptr", h, "uint*", &pid, "uint")
    gi := Buffer(72, 0)                       ; GUITHREADINFO (x64)
    NumPut("uint", 72, gi, 0)
    if (DllCall("GetGUIThreadInfo", "uint", tid, "ptr", gi, "int")) {
        flags := NumGet(gi, 4, "uint")
        focus := NumGet(gi, 16, "ptr")
        caret := NumGet(gi, 48, "ptr")
        if (focus) {
            cls := Buffer(128, 0)
            DllCall("GetClassNameW", "ptr", focus, "ptr", cls, "int", 64)
            cn := StrGet(cls, "UTF-16")
            if (cn = "Edit" || cn = "TextBox" || InStr(cn, "RichEdit") = 1 || InStr(cn, "ComboBox") = 1)
                return true
        }
        if (caret && (flags & 1))             ; GUI_CARETBLINKING
            return true
    }
    if (DllCall("GetForegroundWindow", "ptr") = h && SkUIAIsEdit())
        return true
    return false
}

; 标签分配：≤26 个 → 全部单字母 a..z；>26 个 → 全部双字母 aa..zz（不混用）
ScAssignLabels() {
    global g_scItems
    two := (g_scItems.Length > 26)
    n := 0
    for it in g_scItems {
        if (!two)
            it.label := Chr(97 + n)
        else
            it.label := Chr(97 + (n // 26)) . Chr(97 + Mod(n, 26))
        n += 1
    }
}

; 插入排序：先按 t（上→下），再按 l（左→右）
ScSortItems(a) {
    n := a.Length
    Loop n - 1 {
        i := A_Index + 1
        cur := a[i]
        j := i - 1
        while (j >= 1 && (a[j].t > cur.t || (a[j].t = cur.t && a[j].l > cur.l))) {
            a[j + 1] := a[j]
            j -= 1
        }
        a[j + 1] := cur
    }
}

ScIsClickableType(ct) {
    switch ct {
        case 50000, 50002, 50003, 50004, 50005, 50007, 50011, 50013, 50015, 50016, 50019, 50024, 50029, 50031:
            return true
    }
    return false
}

; 读 BOOL 型 UIA 属性（VARIANT VT_BOOL=11，值在偏移 8 的 short）。读不到返回 -1。
ScUIABoolProp(pElem, propId) {
    v := Buffer(24, 0)
    if (DllCall(SkVtbl(pElem, 10), "ptr", pElem, "int", propId, "ptr", v, "int") != 0)
        return -1
    if (NumGet(v, 0, "ushort") != 11)
        return -1
    return NumGet(v, 8, "short")
}

; 是否该跑像素检测：UIA 空壳窗口才跑
;   - 非开始菜单模式，且有可见区域
;   - UIA 可点元素 <= 30 个（同花顺主窗 28 个：菜单栏 + 窗口按钮 + 短线精灵工具条）
;   - 窗口 >= 600x400（排除小浮窗/对话框）
;   - UIA 元素落在窗口内部（去掉顶部 50px 菜单/标题栏、底部 50px 状态栏）的面积占比 < 1.5%
;     （同花顺 0.4%；Chrome 等 8%+，不会误触发）
ScPixelsWanted(hwnd, items, parts) {
    global g_scStartMenu
    if (g_scStartMenu || parts.Length = 0)
        return false
    if (items.Length > 30)
        return false
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id" hwnd)
    catch
        return false
    if (ww * wh < 240000)
        return false
    ia := 0
    for it in items {
        if (it.l > wx + 6 && it.r < wx + ww - 6 && it.t > wy + 50 && it.b < wy + wh - 50)
            ia += (it.r - it.l) * (it.b - it.t)
    }
    return (ia / (ww * wh) < 0.015)
}

; 自绘窗口 UIA 元素缓存：命中条件 = 同一 hwnd 且窗口矩形没变（菜单栏/窗口按钮相对窗口固定）
ScUiaCacheGet(hwnd) {
    global g_scUiaCache
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id" hwnd)
    catch
        return []
    for e in g_scUiaCache {
        if (e.hwnd = hwnd && e.x = wx && e.y = wy && e.w = ww && e.h = wh) {
            out := []
            for it in e.items {
                out.Push({elem: 0, ct: it.ct, l: it.l, t: it.t, r: it.r, b: it.b
                    , cx: it.cx, cy: it.cy, label: "", nm: "", win: 0, tb: 0, thumb: 0, px: 0, mc: 1})
            }
            return out
        }
    }
    return []
}

ScUiaCachePut(hwnd, items) {
    global g_scUiaCache
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id" hwnd)
    catch
        return
    rec := {hwnd: hwnd, x: wx, y: wy, w: ww, h: wh, items: []}
    for it in items
        rec.items.Push({ct: it.ct, l: it.l, t: it.t, r: it.r, b: it.b, cx: it.cx, cy: it.cy})
    while (g_scUiaCache.Length >= 4)
        g_scUiaCache.RemoveAt(1)
    g_scUiaCache.Push(rec)
}

; 拉起像素检测常驻助手 Z:\sc_px.py（无参数 = 命名管道服务模式；与一次性命令行是同一个文件）（3 秒内不重复尝试；助手自己会在主脚本退出后退出）
ScPxSrvEnsure() {
    global g_scPxSrvLast
    if (A_TickCount - g_scPxSrvLast < 3000)
        return
    g_scPxSrvLast := A_TickCount
    try Run('C:\Python314\python.exe "Z:\sc_px.py"', , "Hide")
}

; 像素检测命名管道客户端：向常驻助手 \\.\pipe\sc_px_srv_v1 发一行请求并读回结果（一问一答，按需调用）
; 请求："l t r b parts`n"；响应：每行 "l t r b [r|c]"，服务端写完断开（读到 EOF 即结束）
; 返回 true=成功（resp 可为空串=确实没检出），false=失败（助手不在/忙/超时，由调用方走一次性兜底）
; 用 OVERLAPPED + 事件等待：超时 timeoutMs 自动放弃，助手异常时不会卡住主线程
ScPxPipeCall(req, &resp, timeoutMs := 400) {
    static PIPE_NAME := "\\.\pipe\sc_px_srv_v1"
    resp := ""
    tm := A_TickCount
    h := 0
    loop {
        h := DllCall("CreateFileW", "wstr", PIPE_NAME, "uint", 0xC0000000, "uint", 0, "ptr", 0, "uint", 3, "uint", 0x40000000, "ptr", 0, "ptr")
        if (h && h != -1)
            break
        err := A_LastError
        if (err = 231) {          ; ERROR_PIPE_BUSY：助手正处理上一个请求
            if (A_TickCount - tm >= timeoutMs)
                return false
            DllCall("WaitNamedPipeW", "wstr", PIPE_NAME, "uint", 20)
            continue
        }
        return false              ; 2=管道不存在（助手未运行）等
    }
    ev := DllCall("CreateEventW", "ptr", 0, "int", 1, "int", 0, "ptr", 0, "ptr")
    ov := Buffer(32, 0)
    NumPut("ptr", ev, ov, A_PtrSize * 3)
    ; 发送请求（UTF-8，一行，换行结尾）
    payload := req "`n"
    n := StrPut(payload, "UTF-8") - 1
    wbuf := Buffer(n + 1, 0)
    StrPut(payload, wbuf, "UTF-8")
    wr := 0
    ok := DllCall("WriteFile", "ptr", h, "ptr", wbuf, "uint", n, "uint*", &wr, "ptr", ov, "int")
    if (!ok && A_LastError = 997) {     ; ERROR_IO_PENDING
        DllCall("WaitForSingleObject", "ptr", ev, "uint", timeoutMs)
        DllCall("GetOverlappedResult", "ptr", h, "ptr", ov, "uint*", &wr, "int", 0)
    }
    ; 循环读回响应，直到服务端断开（ReadFile 返回 0 且非 IO_PENDING）
    rbuf := Buffer(65536)
    deadline := A_TickCount + timeoutMs
    loop {
        left := deadline - A_TickCount
        if (left <= 0)
            break
        DllCall("ResetEvent", "ptr", ev)
        rd := 0
        ok := DllCall("ReadFile", "ptr", h, "ptr", rbuf, "uint", 65536, "uint*", &rd, "ptr", ov, "int")
        if (!ok) {
            if (A_LastError = 997) {
                w := DllCall("WaitForSingleObject", "ptr", ev, "uint", left, "uint")
                if (w != 0) {          ; 超时或异常 → 放弃本次（仍按已读到的内容返回）
                    DllCall("CancelIoEx", "ptr", h, "ptr", ov)
                    break
                }
                got := 0
                if (!DllCall("GetOverlappedResult", "ptr", h, "ptr", ov, "uint*", &got, "int", 0))
                    break
                rd := got
            } else {
                break                  ; ERROR_BROKEN_PIPE(109)/ERROR_PIPE_NOT_CONNECTED(233)：服务端已断开
            }
        }
        if (rd = 0)
            break
        resp .= StrGet(rbuf, rd, "UTF-8")
    }
    DllCall("CloseHandle", "ptr", h)
    if (ev)
        DllCall("CloseHandle", "ptr", ev)
    return true
}

; 像素检测（自绘界面）：抓屏 + 找矩形可点区域，返回与 ScCollect 同结构的 items（px:1）
; 抓屏范围 = parts 的包围盒；被其它窗口挡住的部分不在 parts 里，脚本里按可见比例 >=85% 过滤掉
; 快路径：命名管道直接问常驻助手（按需一问一答，空闲 0 轮询、0 CPU，~30-50ms）；助手不在/超时 → 退回一次性启动 sc_px.py（~300ms）并把助手拉起来
ScCollectPixels(hwnd, parts) {
    items := []
    try {
        l0 := 100000, t0 := 100000, r0 := -100000, b0 := -100000, ps := ""
        for p in parts {
            if (p[3] <= p[1] || p[4] <= p[2])
                continue
            if (p[1] < l0)
                l0 := p[1]
            if (p[2] < t0)
                t0 := p[2]
            if (p[3] > r0)
                r0 := p[3]
            if (p[4] > b0)
                b0 := p[4]
            ps .= (ps = "" ? "" : ";") p[1] "," p[2] "," p[3] "," p[4]
        }
        if (r0 - l0 < 60 || b0 - t0 < 60)
            return items
        ; 1) 常驻助手：命名管道发请求，同步读回结果
        txt := ""
        if !ScPxPipeCall(l0 " " t0 " " r0 " " b0 " " ps, &txt, 400) {
            ; 2) 兜底：一次性启动 sc_px.py（并确保助手起来）
            ScPxSrvEnsure()
            out := A_Temp "\sc_px_out.txt"
            try FileDelete(out)
            cmd := 'C:\Python314\python.exe "Z:\sc_px.py" "' out '" ' l0 " " t0 " " r0 " " b0 ' "' ps '"'
            ; 注：Run 返回空 PID 也可能已启动，不要以 PID 判断；以 out 文件出现为准
            Run(cmd, , "Hide")
            tm := A_TickCount
            while (!FileExist(out) && A_TickCount - tm < 3000)
                Sleep 15
            if !FileExist(out)
                return items
            Sleep 5
            txt := FileRead(out, "UTF-8")
        }
        for line in StrSplit(txt, "`n", "`r") {
            if (Trim(line) = "")
                continue
            f := StrSplit(Trim(line), " ")
            if (f.Length < 4)
                continue
            l := Integer(f[1]), t := Integer(f[2]), r := Integer(f[3]), b := Integer(f[4])
            if (r - l < 10 || b - t < 10)
                continue
            rk := 0                        ; 列表行标记：1=行首是行号（整行可点，标签放行首） 2=行首是代码列（窄标签放行首）
            if (f.Length >= 5) {
                if (f[5] = "r")
                    rk := 1
                else if (f[5] = "c")
                    rk := 2
            }
            items.Push({elem: 0, ct: 0, l: l, t: t, r: r, b: b, cx: (l + r) // 2, cy: (t + b) // 2, label: "", nm: "", win: 0, tb: 0, thumb: 0, px: 1, mc: 0, row: rk})
        }
    }
    return items
}

ScCollect(hwnd) {
    global g_scStatusText
    g_scStatusText := ""
    items := []
    pUIA := SkUIACreate()
    if !pUIA
        return items
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
    catch
        return items
    if (ww < 50 || wh < 50)
        return items
    pRoot := 0
    if (DllCall(SkVtbl(pUIA, 6), "ptr", pUIA, "ptr", hwnd, "ptr*", &pRoot, "int") != 0 || !pRoot)
        return items
    pCond := 0
    DllCall(SkVtbl(pUIA, 21), "ptr", pUIA, "ptr*", &pCond, "int")
    pArr := 0
    hr := DllCall(SkVtbl(pRoot, 6), "ptr", pRoot, "int", 4, "ptr", pCond, "ptr*", &pArr, "int")
    if (pCond)
        DllCall(SkVtbl(pCond, 2), "ptr", pCond, "int")
    DllCall(SkVtbl(pRoot, 2), "ptr", pRoot, "int")
    if (hr != 0 || !pArr)
        return items
    len := 0
    DllCall(SkVtbl(pArr, 3), "ptr", pArr, "int*", &len, "int")
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    Loop len {
        pElem := 0
        DllCall(SkVtbl(pArr, 4), "ptr", pArr, "int", A_Index - 1, "ptr*", &pElem, "int")
        if !pElem
            continue
        keep := false
        ct := SkUIAIntProp(pElem, 30003)
        if (ct = 50020) {
            ; 状态栏文本（资源管理器底部「N 个项目」/ 加载中「正在处理…」）：导航监听用来判断文件夹是否加载完
            nmT := SkUIAStrProp(pElem, 30005)
            if (nmT != "" && (InStr(nmT, "项目") || InStr(nmT, "正在") || InStr(nmT, "处理") || InStr(nmT, "计算")))
                g_scStatusText := nmT
        }
        if ScIsClickableType(ct) {
            ; ★ 先取矩形（后面总要用），并提前丢掉「被列表项包住的 Edit」：资源管理器详细信息视图里
            ;   每个单元格（UIProperty）都暴露成一个 Edit，几百个全读 IsOffscreen/IsEnabled 要白花 ~100ms；
            ;   外层 ListItem/DataItem 在 UIA 树里排在它前面、已在 items 里 → 直接按矩形包含关系跳过
            rc := Buffer(16, 0)
            if (DllCall(SkVtbl(pElem, 43), "ptr", pElem, "ptr", rc, "int") = 0) {
                l := NumGet(rc, 0, "int"), t := NumGet(rc, 4, "int")
                r := NumGet(rc, 8, "int"), b := NumGet(rc, 12, "int")
                dropIn := false
                if (ct = 50004) {
                    for jt in items {
                        if ((jt.ct = 50007 || jt.ct = 50029 || jt.ct = 50024 || jt.ct = 50019 || jt.ct = 50011)
                            && l >= jt.l - 10 && t >= jt.t - 10 && r <= jt.r + 10 && b <= jt.b + 10) {
                            dropIn := true
                            break
                        }
                    }
                }
                if (!dropIn) {
                    off := ScUIABoolProp(pElem, 30022)      ; IsOffscreen
                    en := ScUIABoolProp(pElem, 30010)       ; IsEnabled（取不到按可用处理）
                    if (off = 0 && en != 0 && r > l && b > t && r > vx && b > vy && l < vx + vw && t < vy + vh
                        && r > wx && b > wy && l < wx + ww && t < wy + wh) {
                        keep := true
                        ; 详细信息列表的整行项（ListItem/DataItem 横跨整行，如资源管理器文件列表）：
                        ; 记下文件名，标签画在文件名后面而不是整行居中（居中会落到别的列上）
                        rowNm := ""
                        if ((ct = 50007 || ct = 50029) && (r - l) > 200 && (r - l) > 4 * (b - t) && (b - t) <= 44)
                            rowNm := SkUIAStrProp(pElem, 30005)   ; UIA_NamePropertyId
                        items.Push({elem: pElem, ct: ct, l: l, t: t, r: r, b: b
                            , cx: (l + r) // 2, cy: (t + b) // 2, label: "", nm: rowNm, win: 0, tb: 0, thumb: 0, px: 0, mc: 0})
                    }
                }
            }
        }
        if !keep
            DllCall(SkVtbl(pElem, 2), "ptr", pElem, "int")
        if (items.Length >= 676)
            break
    }
    DllCall(SkVtbl(pArr, 2), "ptr", pArr, "int")
    ; 去掉「被列表项/数据项包住的 Edit」：资源管理器每个单元格同时暴露
    ; ListItem/DataItem 和里面的 Edit，两个都标太密，只留外层那个。
    filtered := []
    for it in items {
        drop := false
        if (it.ct = 50004) {
            for jt in items {
                if (jt.ct = 50007 || jt.ct = 50029 || jt.ct = 50024 || jt.ct = 50019 || jt.ct = 50011) {
                    if (it.l >= jt.l - 10 && it.t >= jt.t - 10 && it.r <= jt.r + 10 && it.b <= jt.b + 10) {
                        drop := true
                        break
                    }
                }
            }
        }
        if drop {
            DllCall(SkVtbl(it.elem, 2), "ptr", it.elem, "int")
            continue
        }
        filtered.Push(it)
    }
    items := filtered
    ; ★ 嵌套的可点控件去重（如 Tauri/Electron/WebView2 的 ListItem 包着同尺寸 Button）：
    ;   两者中心点完全相同、点击目标也一样，留两个会让画标签时的重叠避让把后一个一路往下推
    ;   （8 次 ×22px），把这一行连同后面几行的字母挤到别处，看起来像漏标
    dedup := []
    for it in items {
        dup := false
        for ex in dedup {
            if (Abs(it.cx - ex.cx) <= 4 && Abs(it.cy - ex.cy) <= 4) {
                dup := true
                break
            }
        }
        if (dup) {
            if (it.elem)
                DllCall(SkVtbl(it.elem, 2), "ptr", it.elem, "int")
            continue
        }
        dedup.Push(it)
    }
    items := dedup
    ScSortItems(items)
    return items
}

; ---------------- 其它可见窗口（每个窗口 1 个标签，点了切过去） ----------------
; 返回 [{elem:0, ct:0, l,t,r,b, cx,cy, label:"", win: hwnd, wtitle}]
; 筛选：顶层窗口、可见、未最小化、非工具窗口、未被 DWM 隐藏、有标题、和屏幕有交集；
; 标签位置 = 扣掉所有上层可见窗口后剩下的最大矩形中心（完全被盖住的不算）。
; 注意 EnumWindows 的顺序就是 z 序（最上层在前）。
g_scEnumAll := []

ScEnumProc(hwnd, lParam) {
    global g_scEnumAll
    try {
        rc := Buffer(16, 0)
        if DllCall("GetWindowRect", "ptr", hwnd, "ptr", rc, "int")
            g_scEnumAll.Push([hwnd, NumGet(rc, 0, "int"), NumGet(rc, 4, "int")
                , NumGet(rc, 8, "int"), NumGet(rc, 12, "int")])
    }
    return 1
}

; 从矩形 rc 里扣掉 occ，返回剩余矩形列表（每项 [l,t,r,b]）
ScRectSubtract(rc, occ) {
    out := []
    if (occ[3] <= rc[1] || occ[1] >= rc[3] || occ[4] <= rc[2] || occ[2] >= rc[4]) {
        out.Push(rc)
        return out
    }
    if (occ[2] > rc[2])
        out.Push([rc[1], rc[2], rc[3], occ[2]])       ; 上方
    if (occ[4] < rc[4])
        out.Push([rc[1], occ[4], rc[3], rc[4]])       ; 下方
    mt := Max(rc[2], occ[2]), mb := Min(rc[4], occ[4])
    if (occ[1] > rc[1])
        out.Push([rc[1], mt, occ[1], mb])             ; 左侧
    if (occ[3] < rc[3])
        out.Push([occ[3], mt, rc[3], mb])             ; 右侧
    return out
}

ScCollectWindows(activeHwnd) {
    global g_scEnumAll
    g_scEnumAll := []
    cb := CallbackCreate(ScEnumProc, "F", 2)
    DllCall("EnumWindows", "ptr", cb, "ptr", 0)
    CallbackFree(cb)
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    myPid := DllCall("GetCurrentProcessId", "uint")
    out := []
    occs := []                    ; 已处理过的上层可见窗口矩形（按 z 序累积）
    for w in g_scEnumAll {
        hwnd := w[1], l := w[2], t := w[3], r := w[4], b := w[5]
        if (r <= l || b <= t)
            continue
        ; 跳过本脚本自己的窗口（ToolTip / 提示小窗等都是 AutoHotkeyGUI，会被误当成可见窗口）
        pid := 0
        DllCall("GetWindowThreadProcessId", "ptr", hwnd, "uint*", &pid)
        if (pid = myPid)
            continue
        if !DllCall("IsWindowVisible", "ptr", hwnd, "int")
            continue
        if DllCall("IsIconic", "ptr", hwnd, "int")
            continue
        if (r <= vx || l >= vx + vw || b <= vy || t >= vy + vh)
            continue
        cloaked := 0
        try DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "int", 14, "int*", &cloaked, "int", 4)
        if (cloaked)
            continue
        clsBuf := Buffer(256, 0)
        DllCall("GetClassNameW", "ptr", hwnd, "ptr", clsBuf, "int", 255)
        cname := StrGet(clsBuf)
        if (cname = "Progman" || cname = "WorkerW" || cname = "Shell_TrayWnd" || cname = "Shell_SecondaryTrayWnd"
            || cname = "Windows.UI.Core.CoreWindow" || cname = "MultitaskingViewFrame" || cname = "ForegroundStaging"
            || cname = "ApplicationManager_DesktopShellWindow" || cname = "Static")
            continue
        tbuf := Buffer(512, 0)
        DllCall("GetWindowTextW", "ptr", hwnd, "ptr", tbuf, "int", 255)
        title := StrGet(tbuf)
        ex := DllCall("GetWindowLongPtrW", "ptr", hwnd, "int", -20, "ptr")
        if (hwnd != activeHwnd) {
            if (title = "" || (ex & 0x80))        ; 无标题 / WS_EX_TOOLWINDOW → 跳过
                continue
            if (ex & 0x20)                        ; WS_EX_TRANSPARENT 点击穿透的透明覆盖层（如天狼50 的 TLBrowser，和主窗同 rect）：
                continue                          ; 激活不了、也不是「别的窗口」，不出蓝标签也不当遮挡物
        }
        rc := [l, t, r, b]
        if (hwnd = activeHwnd) {
            occs.Push(rc)
            continue
        }
        if (ex & 0x08000000) {                    ; WS_EX_NOACTIVATE：激活不了，只当遮挡物
            occs.Push(rc)
            continue
        }
        ; 扣掉所有上层可见窗口，取剩下最大的一块
        parts := [rc]
        for oc in occs {
            nxt := []
            for p in parts {
                subs := ScRectSubtract(p, oc)
                for q in subs
                    nxt.Push(q)
            }
            parts := nxt
            if (parts.Length = 0)
                break
        }
        occs.Push(rc)
        if (parts.Length = 0)
            continue
        best := 0, bestA := 0
        for p in parts {
            a := (p[3] - p[1]) * (p[4] - p[2])
            if (a > bestA)
                bestA := a, best := p
        }
        if (bestA < 4000 || (best[3] - best[1]) < 44 || (best[4] - best[2]) < 26)
            continue
        out.Push({elem: 0, ct: 0, l: best[1], t: best[2], r: best[3], b: best[4]
            , cx: (best[1] + best[3]) // 2, cy: (best[2] + best[4]) // 2
            , label: "", nm: "", win: hwnd, wtitle: title, tb: 0, thumb: 0, px: 0, mc: 0})
    }
    return out
}

; 是否是资源管理器窗口 / 桌面（explorer.exe）里的文件（夹）项：
; 这类 UIA 项（ListItem 50007 / DataItem 50029）单击只是选中，双击才打开。
; 只认资源管理器主窗 CabinetWClass 与桌面 Progman/WorkerW（属性对话框 #32770 等不算）。
ScIsExplorerFileItem(it) {
    global g_scTarget
    if (!g_scTarget || !(it.ct = 50007 || it.ct = 50029))
        return false
    if (!DllCall("IsWindow", "ptr", g_scTarget, "int"))
        return false
    cls := Buffer(128, 0)
    if (!DllCall("GetClassNameW", "ptr", g_scTarget, "ptr", cls, "int", 64))
        return false
    cn := StrGet(cls, "UTF-16")
    if (cn != "CabinetWClass" && cn != "Progman" && cn != "WorkerW")
        return false
    try {
        if (WinGetProcessName("ahk_id " g_scTarget) != "explorer.exe")
            return false
    } catch {
        return false
    }
    return true
}

; ---------------- 资源管理器：进入文件夹后等文件列表加载完再自动字母高亮（2027-01-02） ----------------
; 在资源管理器窗口里用字母选中文件夹（或左侧树节点）→ 双击/单击后同一个窗口导航到新文件夹，
; 前台窗口句柄不变，ScRehighlightTick 的「新前台窗口」检测抓不到 → 单独盯着这个窗口：
; 先等标题/列表变化（导航发生），再等文件列表不再变化（加载完成，像 D:\迅雷下载 这种慢目录
; 会逐步出项，必须等稳定，否则标签打在旧/半截列表上），最后自动字母高亮一次。
g_exNavHwnd := 0
g_exNavBase := ""
g_exNavLast := ""
g_exNavStable := 0
g_exNavPhase := 0
g_exNavT0 := 0
g_exNavNavAt := 0
g_exNavBaseTitle := ""
g_exNavTp := 0
g_exLstHwnd := 0
g_exDuiHwnd := 0
g_exCondText := 0
g_exProbeStatus := ""
g_exProbeFileN := 0
g_exProbeMaxB := 0
g_exProbeRowH := 0
g_exProbeViewB := 0
g_exProbeViewL := 0
g_exProbeViewT := 0
g_exProbeViewR := 0
g_exProbeItems := []
g_exProbeItemsHwnd := 0
g_exChrome := 0
g_exNavAllowHybrid := false

; 资源管理器主窗（explorer.exe 的 CabinetWClass）
ScIsExplorerWindow(h) {
    if (!h || !DllCall("IsWindow", "ptr", h, "int"))
        return false
    cls := Buffer(128, 0)
    if (!DllCall("GetClassNameW", "ptr", h, "ptr", cls, "int", 64))
        return false
    if (StrGet(cls, "UTF-16") != "CabinetWClass")
        return false
    try {
        if (WinGetProcessName("ahk_id " h) != "explorer.exe")
            return false
    } catch {
        return false
    }
    return true
}

; 轻量探测（导航监听专用，~15-20ms 一次；全窗 ScCollect 要 ~140ms，太慢）：
; 只查内容区子窗口：CabinetWClass → ShellTabWindowClass → DUIViewWndClassName → DirectUIHWND
;   DirectUIHWND 的直接子元素里 ClassName=UIItemsView 的那个才是文件列表（其余是树视图/属性/查看模式…）；
;   状态栏文本「N 个项目 / 正在处理…」在 DUIViewWndClassName 子树里（Text 50020，只有一个）。
; 返回签名 = 窗口标题 + 文件列表里已实例化的 ListItem/DataItem 名字与矩形；
; 同时更新 g_exProbeStatus（状态栏文本）与 g_exProbeFileN（列表项数）。

; 状态栏 Text 条件（ControlType=50020），建一次缓存复用
ScExTextCond(pUIA) {
    global g_exCondText
    if g_exCondText
        return g_exCondText
    v := Buffer(24, 0)
    NumPut("ushort", 3, v, 0)       ; VT_I4
    NumPut("int", 50020, v, 8)      ; UIA_TextControlTypeId
    pCond := 0
    if (DllCall(SkVtbl(pUIA, 23), "ptr", pUIA, "int", 30003, "ptr", v, "ptr*", &pCond, "int") = 0 && pCond)
        g_exCondText := pCond
    return pCond
}

ScExProbe(hwnd) {
    global g_exLstHwnd, g_exDuiHwnd, g_exProbeStatus, g_exProbeFileN, g_exProbeMaxB, g_exProbeRowH, g_exProbeViewB
    global g_exProbeViewL, g_exProbeViewT, g_exProbeViewR, g_exProbeItems, g_exProbeItemsHwnd
    g_exProbeStatus := ""
    g_exProbeFileN := 0
    g_exProbeMaxB := 0
    g_exProbeRowH := 0
    g_exProbeViewB := 0
    g_exProbeViewL := 0
    g_exProbeViewT := 0
    g_exProbeViewR := 0
    g_exProbeItems := []
    g_exProbeItemsHwnd := hwnd
    tbuf := Buffer(512, 0)
    DllCall("GetWindowTextW", "ptr", hwnd, "ptr", tbuf, "int", 255)
    sig := StrGet(tbuf) "|"
    lst := g_exLstHwnd, dui := g_exDuiHwnd
    if (!lst || !DllCall("IsWindow", "ptr", lst, "int")) {
        stab := DllCall("FindWindowExW", "ptr", hwnd, "ptr", 0, "wstr", "ShellTabWindowClass", "ptr", 0, "ptr")
        dui := stab ? DllCall("FindWindowExW", "ptr", stab, "ptr", 0, "wstr", "DUIViewWndClassName", "ptr", 0, "ptr") : 0
        lst := dui ? DllCall("FindWindowExW", "ptr", dui, "ptr", 0, "wstr", "DirectUIHWND", "ptr", 0, "ptr") : 0
        g_exLstHwnd := lst, g_exDuiHwnd := dui
    }
    pUIA := SkUIACreate()
    if !pUIA
        return sig
    if (!lst) {
        g_exProbeStatus := ScExStatusText(pUIA, dui, 0)
        return sig
    }
    lr := Buffer(16, 0)
    if (DllCall("GetWindowRect", "ptr", lst, "ptr", lr, "int")) {
        g_exProbeViewL := NumGet(lr, 0, "int")
        g_exProbeViewT := NumGet(lr, 4, "int")
        g_exProbeViewR := NumGet(lr, 8, "int")
        g_exProbeViewB := NumGet(lr, 12, "int")
    }
    ; 文件列表：在 DirectUIHWND 的直接子元素里找 ClassName=UIItemsView 的那个，再读它的子项
    pLst := 0
    if (DllCall(SkVtbl(pUIA, 6), "ptr", pUIA, "ptr", lst, "ptr*", &pLst, "int") != 0 || !pLst) {
        g_exProbeStatus := ScExStatusText(pUIA, dui, 0)
        return sig
    }
    pTrue := 0
    DllCall(SkVtbl(pUIA, 21), "ptr", pUIA, "ptr*", &pTrue, "int")
    pView := 0
    pArr := 0
    hr := DllCall(SkVtbl(pLst, 6), "ptr", pLst, "int", 2, "ptr", pTrue, "ptr*", &pArr, "int")
    if (hr = 0 && pArr) {
        len := 0
        DllCall(SkVtbl(pArr, 3), "ptr", pArr, "int*", &len, "int")
        Loop len {
            pElem := 0
            DllCall(SkVtbl(pArr, 4), "ptr", pArr, "int", A_Index - 1, "ptr*", &pElem, "int")
            if (!pElem)
                continue
            if (pView = 0 && SkUIAStrProp(pElem, 30012) = "UIItemsView")   ; UIA_ClassNamePropertyId=30012
                pView := pElem
            else
                DllCall(SkVtbl(pElem, 2), "ptr", pElem, "int")
        }
        DllCall(SkVtbl(pArr, 2), "ptr", pArr, "int")
    }
    if (pView) {
        pArr2 := 0
        hr2 := DllCall(SkVtbl(pView, 6), "ptr", pView, "int", 2, "ptr", pTrue, "ptr*", &pArr2, "int")
        if (hr2 = 0 && pArr2) {
            len2 := 0
            DllCall(SkVtbl(pArr2, 3), "ptr", pArr2, "int*", &len2, "int")
            Loop len2 {
                pElem := 0
                DllCall(SkVtbl(pArr2, 4), "ptr", pArr2, "int", A_Index - 1, "ptr*", &pElem, "int")
                if (!pElem)
                    continue
                ct := SkUIAIntProp(pElem, 30003)
                if (ct = 50007 || ct = 50029) {
                    rc := Buffer(16, 0)
                    if (DllCall(SkVtbl(pElem, 43), "ptr", pElem, "ptr", rc, "int") = 0) {
                        g_exProbeFileN += 1
                        il := NumGet(rc, 0, "int"), itop := NumGet(rc, 4, "int"), ir := NumGet(rc, 8, "int")
                        ib := NumGet(rc, 12, "int"), ih := ib - itop
                        if (ib > g_exProbeMaxB)
                            g_exProbeMaxB := ib
                        if (ih > 0 && (g_exProbeRowH = 0 || ih < g_exProbeRowH))
                            g_exProbeRowH := ih
                        inm := SkUIAStrProp(pElem, 30005)
                        sig .= ct ":" inm ":" il "," itop "," ir "," ib ";"
                        ; 自动高亮混合快路径直接用这份结果当文件列表项（省掉整窗 ScCollect ~125ms）
                        rowNm := ((ir - il) > 200 && (ir - il) > 4 * ih && ih <= 44) ? inm : ""
                        g_exProbeItems.Push({ct: ct, l: il, t: itop, r: ir, b: ib, nm: rowNm})
                    }
                }
                DllCall(SkVtbl(pElem, 2), "ptr", pElem, "int")
            }
            DllCall(SkVtbl(pArr2, 2), "ptr", pArr2, "int")
        }
        DllCall(SkVtbl(pView, 2), "ptr", pView, "int")
    }
    if (pTrue)
        DllCall(SkVtbl(pTrue, 2), "ptr", pTrue, "int")
    DllCall(SkVtbl(pLst, 2), "ptr", pLst, "int")
    ; 状态栏文本（列表项统计之后读：fileN=0 时要额外找「正在处理...」之类的忙碌文本，判断是否还在加载）
    g_exProbeStatus := ScExStatusText(pUIA, dui, g_exProbeFileN)
    return sig
}

; 读状态栏文本（DUIViewWndClassName 子树里的 Text 控件）。
; ★ 列表为空（fileN=0）时不能只看 FindFirst 拿到的第一个 Text：资源管理器加载慢目录
;   （实测进入 D://迅雷下载 91 项）时会同时出现「0 个项目」和「正在处理...」两个 Text，
;   FindFirst 常拿到「0 个项目」→ 会被当成空文件夹提前放行（覆盖层只有外壳、文件行没标签）。
;   fileN=0 时遍历全部 Text，只要有「正在/处理/计算/加载/读取」就优先返回它。
ScExStatusText(pUIA, dui, fileN) {
    if (!dui)
        return ""
    pDui := 0
    if (DllCall(SkVtbl(pUIA, 6), "ptr", pUIA, "ptr", dui, "ptr*", &pDui, "int") != 0 || !pDui)
        return ""
    st := ""
    pCond := ScExTextCond(pUIA)
    if (pCond) {
        pTxt := 0
        if (DllCall(SkVtbl(pDui, 5), "ptr", pDui, "int", 4, "ptr", pCond, "ptr*", &pTxt, "int") = 0 && pTxt) {
            st := SkUIAStrProp(pTxt, 30005)
            DllCall(SkVtbl(pTxt, 2), "ptr", pTxt, "int")
        }
        if (fileN = 0 && !(InStr(st, "正在") || InStr(st, "处理") || InStr(st, "计算") || InStr(st, "加载") || InStr(st, "读取"))) {
            pArr := 0
            if (DllCall(SkVtbl(pDui, 6), "ptr", pDui, "int", 4, "ptr", pCond, "ptr*", &pArr, "int") = 0 && pArr) {
                len := 0
                DllCall(SkVtbl(pArr, 3), "ptr", pArr, "int*", &len, "int")
                Loop len {
                    pT := 0
                    DllCall(SkVtbl(pArr, 4), "ptr", pArr, "int", A_Index - 1, "ptr*", &pT, "int")
                    if (!pT)
                        continue
                    nm := SkUIAStrProp(pT, 30005)
                    DllCall(SkVtbl(pT, 2), "ptr", pT, "int")
                    if (nm != "" && (InStr(nm, "正在") || InStr(nm, "处理") || InStr(nm, "计算") || InStr(nm, "加载") || InStr(nm, "读取"))) {
                        st := nm
                        break
                    }
                }
                DllCall(SkVtbl(pArr, 2), "ptr", pArr, "int")
            }
        }
    }
    DllCall(SkVtbl(pDui, 2), "ptr", pDui, "int")
    return st
}

ScExChromePut(hwnd, items) {
    global g_exChrome, g_exLstHwnd, g_exDuiHwnd
    if (!hwnd || items.Length = 0)
        return
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id" hwnd)
    catch
        return
    lst := g_exLstHwnd
    ; g_exLstHwnd 必须属于本窗口（可能是别的资源管理器窗口留下的）→ 用 GetAncestor(GA_ROOT) 校验
    if (!lst || !DllCall("IsWindow", "ptr", lst, "int") || DllCall("GetAncestor", "ptr", lst, "uint", 2, "ptr") != hwnd) {
        stab := DllCall("FindWindowExW", "ptr", hwnd, "ptr", 0, "wstr", "ShellTabWindowClass", "ptr", 0, "ptr")
        dui := stab ? DllCall("FindWindowExW", "ptr", stab, "ptr", 0, "wstr", "DUIViewWndClassName", "ptr", 0, "ptr") : 0
        lst := dui ? DllCall("FindWindowExW", "ptr", dui, "ptr", 0, "wstr", "DirectUIHWND", "ptr", 0, "ptr") : 0
        g_exLstHwnd := lst, g_exDuiHwnd := dui
    }
    if (!lst)
        return
    lr := Buffer(16, 0)
    if (!DllCall("GetWindowRect", "ptr", lst, "ptr", lr, "int"))
        return
    ll := NumGet(lr, 0, "int"), lt := NumGet(lr, 4, "int"), rr := NumGet(lr, 8, "int"), lb := NumGet(lr, 12, "int")
    rec := {hwnd: hwnd, x: wx, y: wy, w: ww, h: wh, ll: ll, lt: lt, lr: rr, lb: lb, items: []}
    ; DirectUIHWND 覆盖功能区以下整块（地址栏 + 导航树 + 文件列表 + 状态栏），不能按矩形区域区分，
    ; 按控件类型区分：文件列表里的文件行是 ListItem(50007)/DataItem(50029)（每次导航都变，由导航探测提供），
    ; 其余（标题栏/功能区/地址栏/导航树 TreeItem/状态栏）都是外壳项，导航时位置不变 → 进缓存
    for it in items {
        if (it.ct = 50007 || it.ct = 50029)
            continue
        rec.items.Push({ct: it.ct, l: it.l, t: it.t, r: it.r, b: it.b, nm: (it.HasProp("nm") ? it.nm : "")})
    }
    g_exChrome := rec
}

; 进文件夹后的自动高亮混合项：外壳缓存 + 本次导航探测到的文件列表项。
; 缓存不匹配（窗口/列表区域变了、没有探测结果、不是从文件列表进的）→ 返回 [] 走完整 ScCollect。
ScExHybridItems(hwnd) {
    global g_exChrome, g_exProbeItems, g_exProbeItemsHwnd, g_exProbeViewL, g_exProbeViewT, g_exProbeViewR, g_exProbeViewB, g_exNavAllowHybrid
    if (!g_exNavAllowHybrid || !g_exChrome)
        return []
    if (g_exProbeItemsHwnd != hwnd)
        return []
    g_exProbeItemsHwnd := 0          ; 探测结果只用一次
    rec := g_exChrome
    if (rec.hwnd != hwnd)
        return []
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id" hwnd)
    catch
        return []
    if (wx != rec.x || wy != rec.y || ww != rec.w || wh != rec.h)
        return []
    ; 列表区域位置也不能变（导航栏展开/折叠、功能区收起都会改变它）
    if (g_exProbeViewL != rec.ll || g_exProbeViewT != rec.lt || g_exProbeViewR != rec.lr || g_exProbeViewB != rec.lb)
        return []
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    items := []
    for it in rec.items {
        if (it.r <= vx || it.b <= vy || it.l >= vx + vw || it.t >= vy + vh)
            continue
        if (it.r <= wx || it.b <= wy || it.l >= wx + ww || it.t >= wy + wh)
            continue
        items.Push({elem: 0, ct: it.ct, l: it.l, t: it.t, r: it.r, b: it.b
            , cx: (it.l + it.r) // 2, cy: (it.t + it.b) // 2, label: "", nm: it.nm, win: 0, tb: 0, thumb: 0, px: 0, mc: 1})
    }
    nChrome := items.Length
    if (nChrome = 0)
        return []
    for it in g_exProbeItems {
        ; 只要可视区内的行（探测只实例化可见行，偶尔会带出视口外的缓存行）
        if (it.t >= g_exProbeViewB - 2 || it.b <= g_exProbeViewT)
            continue
        if (it.r <= vx || it.b <= vy || it.l >= vx + vw || it.t >= vy + vh)
            continue
        items.Push({elem: 0, ct: it.ct, l: it.l, t: it.t, r: it.r, b: it.b
            , cx: (it.l + it.r) // 2, cy: (it.t + it.b) // 2, label: "", nm: it.nm, win: 0, tb: 0, thumb: 0, px: 0, mc: 1})
    }
    ; 同中心点去重（与 ScCollect 一致）
    dedup := []
    for it in items {
        dup := false
        for ex in dedup {
            if (Abs(it.cx - ex.cx) <= 4 && Abs(it.cy - ex.cy) <= 4) {
                dup := true
                break
            }
        }
        if (!dup)
            dedup.Push(it)
    }
    ScSortItems(dedup)
    return dedup
}

ScExNavStart(hwnd, allowHybrid := false, baseTitle := "") {
    global g_exNavHwnd, g_exNavBase, g_exNavBaseTitle, g_exNavLast, g_exNavStable, g_exNavPhase, g_exNavT0, g_exNavNavAt
    global g_exLstHwnd, g_exDuiHwnd, g_exNavTp, g_exNavAllowHybrid, g_exProbeItemsHwnd
    ScExNavEndTp()
    g_exNavAllowHybrid := allowHybrid
    g_exProbeItemsHwnd := 0
    g_exNavHwnd := hwnd
    g_exLstHwnd := 0, g_exDuiHwnd := 0       ; 重新解析内容区子窗口
    tbuf := Buffer(512, 0)
    DllCall("GetWindowTextW", "ptr", hwnd, "ptr", tbuf, "int", 255)
    curTitle := StrGet(tbuf)
    ; 基线 = 点击前的标题（ScPick 传入）；没传就现取。基线只要标题（GetWindowText ~0.05ms；不做 UIA 探测，省掉冷启动 ~150ms）
    g_exNavBaseTitle := (baseTitle != "") ? baseTitle : curTitle
    g_exNavBase := ""
    g_exNavLast := ""
    g_exNavStable := 0
    g_exNavPhase := 1
    g_exNavT0 := A_TickCount
    g_exNavNavAt := 0
    ; 点击返回时标题已经是新文件夹（树节点单击的 Invoke 在返回前就导航完了）：直接进阶段 2，
    ; navAt 往前挪 30ms（等 Explorer 填列表的推迟量），下个 tick 就能探测
    if (baseTitle != "" && curTitle != baseTitle) {
        g_exNavPhase := 2
        g_exNavNavAt := g_exNavT0 - 30
        try FileAppend(A_TickCount " navtitle-early base=" baseTitle " cur=" curTitle "`n", A_Temp "\sc_nav.log", "UTF-8")
    }
    ; 监听期间把系统定时器精度提到 1ms（否则 SetTimer/Sleep 被量化到 ~15.6ms 一档，快文件夹也白等）
    DllCall("winmm\timeBeginPeriod", "uint", 1)
    g_exNavTp := 1
    try FileAppend(A_TickCount " navstart hwnd=" hwnd "`n", A_Temp "\sc_nav.log", "UTF-8")
    SetTimer(ScExNavTick, 10)
}

ScExNavEndTp() {
    global g_exNavTp
    if (g_exNavTp) {
        g_exNavTp := 0
        try DllCall("winmm\timeEndPeriod", "uint", 1)
    }
}

ScExNavTick() {
    global g_exNavHwnd, g_exNavBase, g_exNavBaseTitle, g_exNavLast, g_exNavStable, g_exNavPhase, g_exNavT0, g_exNavNavAt
    global g_scActive, g_exProbeStatus, g_exProbeFileN, g_exProbeMaxB, g_exProbeRowH, g_exProbeViewB
    hwnd := g_exNavHwnd
    if (!hwnd || !DllCall("IsWindow", "ptr", hwnd, "int")) {
        SetTimer(ScExNavTick, 0)
        ScExNavEndTp()
        return
    }
    ; 前台已不是这个资源管理器窗口（打开了新窗口/程序，或用户切走）或已有别的提示层 → 停止
    if (DllCall("GetForegroundWindow", "ptr") != hwnd || g_scActive) {
        SetTimer(ScExNavTick, 0)
        ScExNavEndTp()
        try FileAppend(A_TickCount " navstop phase=" g_exNavPhase " fg=" DllCall("GetForegroundWindow", "ptr") " active=" g_scActive "`n", A_Temp "\sc_nav.log", "UTF-8")
        return
    }
    now := A_TickCount
    if (g_exNavPhase = 1) {
        if (now - g_exNavT0 > 5000) {
            SetTimer(ScExNavTick, 0)
            ScExNavEndTp()
            try FileAppend(A_TickCount " navtimeout-phase1`n", A_Temp "\sc_nav.log", "UTF-8")
            return
        }
        ; 阶段1 只比窗口标题（GetWindowText ~0.05ms，不跑 UIA）：标题变了 = 已导航到新文件夹。
        ; 此时先不探测，等 ~30ms 让 Explorer 把新文件夹的列表填出来（刚切过去 UI 线程正忙：
        ; 立刻跑 UIA 探测会被拖到 80~130ms，还容易只拿到空列表），下个 tick 再探测。
        if (now - g_exNavT0 < 600) {
            tbuf := Buffer(512, 0)
            DllCall("GetWindowTextW", "ptr", hwnd, "ptr", tbuf, "int", 255)
            if (StrGet(tbuf) = g_exNavBaseTitle)
                return
            g_exNavPhase := 2
            g_exNavNavAt := now
            g_exNavLast := ""
            g_exNavStable := 0
            try FileAppend(A_TickCount " navtitle dt=" (now - g_exNavT0) "`n", A_Temp "\sc_nav.log", "UTF-8")
            return
        }
    } else {
        if (now - g_exNavT0 > 15000) {
            SetTimer(ScExNavTick, 0)
            ScExNavEndTp()
            try FileAppend(A_TickCount " navtimeout-phase2 dt=" (now - g_exNavNavAt) "`n", A_Temp "\sc_nav.log", "UTF-8")
            ScExNavAutoHl(hwnd)
            return
        }
        if (now - g_exNavNavAt < 30)       ; 标题刚变：稍等 Explorer 填充新列表
            return
    }
    sig := ScExProbe(hwnd)
    status := g_exProbeStatus
    fileN := g_exProbeFileN
    if (g_exNavPhase = 1) {
        ; 600ms 后标题还没变（极少见：同名文件夹间导航等）：退回完整探测，首次结果当基线，内容变了才算导航
        if (g_exNavBase = "")
            g_exNavBase := sig
        if (sig = g_exNavBase)
            return
        g_exNavPhase := 2
        g_exNavNavAt := now
        g_exNavLast := sig
        g_exNavStable := 0
        try FileAppend(A_TickCount " navdetect dt=" (now - g_exNavT0) " fileN=" fileN " status=" status "`n", A_Temp "\sc_nav.log", "UTF-8")
        return
    }
    ; 状态栏已给出项目数（如「0 个项目」「300 个项目」）= 枚举完成；空文件夹靠它放行
    loadedStatus := (status != "" && (InStr(status, "项目") || InStr(status, "选中") || InStr(status, "已选择") || InStr(status, "item")))
    ; 状态栏给出期望项目数（如「3 个项目」）时，列表里必须已经出现项（fileN>0）才算加载完：
    ; 实测进入文件夹 ~60ms 时标题/状态栏已是新值（「3 个项目」）但 UIA 列表还是空的，列表晚 ~40ms 才填充
    expN := -1
    if (loadedStatus && RegExMatch(status, "([\d,]+)\s*个项目", &sm))
        expN := StrReplace(sm[1], ",", "") + 0
    listReady := (fileN > 0) || (expN = 0) || (now - g_exNavNavAt >= 1500)
    if (sig = g_exNavLast)
        g_exNavStable += 1
    else {
        g_exNavStable := 0
        g_exNavLast := sig
    }
    ; 一次探测就确认加载完（不用再等下一轮确认）：
    ;   · 列表里已实例化的项数 = 状态栏给出的项目总数（小文件夹一次到位）；
    ;   · 或列表可视区已被项铺满（大文件夹只实例化可见的几十行，铺满即标签要用的行都在了；Explorer 按序增量插入，已显示的行不会挪）
    viewportFull := (fileN > 0 && g_exProbeRowH > 0 && g_exProbeViewB > 0 && g_exProbeMaxB >= g_exProbeViewB - g_exProbeRowH - 4)
    allShown := (fileN > 0 && (expN = fileN || viewportFull))
    ; 状态栏显示「正在处理…」等 = 还在加载：不算稳定，继续等。
    ; 但列表可视区已铺满（大文件夹只实例化可见行）时不受它阻塞：标签要用的行都已显示
    if (!allShown && (InStr(status, "正在") || InStr(status, "处理") || InStr(status, "计算") || InStr(status, "加载") || InStr(status, "读取"))) {
        g_exNavStable := 0
        g_exNavLast := ""
        try FileAppend(A_TickCount " navloading status=" status "`n", A_Temp "\sc_nav.log", "UTF-8")
        return
    }
    needStable := loadedStatus ? 1 : 2
    if (allShown || (g_exNavStable >= needStable && now - g_exNavNavAt >= 30 && listReady)) {
        SetTimer(ScExNavTick, 0)
        g_exNavHwnd := 0
        ScExNavEndTp()
        try FileAppend(A_TickCount " navdone dt=" (now - g_exNavNavAt) " all=" (allShown ? 1 : 0) " fileN=" fileN " status=" status "`n", A_Temp "\sc_nav.log", "UTF-8")
        ScExNavAutoHl(hwnd)
    }
}

ScExNavAutoHl(hwnd) {
    global g_scAutoHlSeen, g_scAutoHlActive, g_scActive
    if (!hwnd || !DllCall("IsWindow", "ptr", hwnd, "int"))
        return
    if (DllCall("GetForegroundWindow", "ptr") != hwnd || g_scActive)
        return
    g_scAutoHlSeen[hwnd] := A_TickCount
    g_scAutoHlActive := true
    try FileAppend(A_TickCount " navautohl hwnd=" hwnd "`n", A_Temp "\sc_nav.log", "UTF-8")
    RunAsync(() => ScStart(hwnd, true))
}

; 触发元素：优先 UIA 动作，都不行就点中心；rightClick=true（提示层显示中按住左Win+字母）→ 右键点元素中心
ScInvokeElem(it, rightClick := false) {
    global g_scHiddenTray, g_scHiddenThumb
    ; ★ 自绘托盘菜单的项（gm = 命令名）：直接执行命令，不模拟鼠标点击
    if (it.HasProp("gm") && it.gm) {
        WmMenuPick(it.gm)
        return true
    }
    ; it.ix/iy 是实际点击点（资源管理器详细信息文件行落在文件名文字上，不是整行中心）
    cx := it.HasProp("ix") ? it.ix : it.cx
    cy := it.HasProp("iy") ? it.iy : it.cy
    if (rightClick) {
        ScClickAt(cx, cy, !(it.HasProp("tb") && it.tb), true)
        return true
    }
    ; ★ 资源管理器窗口 / 桌面（explorer.exe）里的文件（夹）项：
    ;   这类项单击只是选中，要双击才会打开 → 输入字母后直接双击点击点打开文件
    ;   （其它场景仍是单击元素；左侧导航树 TreeItem、工具栏按钮、地址栏等不受影响）
    if ScIsExplorerFileItem(it) {
        ScClickAt(cx, cy, !(it.HasProp("tb") && it.tb), false, true)
        return true
    }
    ; ★ 任务栏项（开始菜单快照模式）：任务栏被我们 ShowWindow(SW_HIDE) 藏着，
    ;   对隐藏的 Shell_TrayWnd 子控件调 UIA Invoke 会卡死在跨进程 COM 调用里
    ;   （实测点 cmd.exe 图标后 ScPick 永远回不来，ScRestoreStart 不执行 → 任务栏一直隐藏、
    ;   长按左Win 不弹菜单）。先还原任务栏/缩略图浮窗，再走鼠标点击（不碰 UIA）。
    if (it.HasProp("tb") && it.tb && !(it.HasProp("thumb") && it.thumb)) {
        if (g_scHiddenTray || g_scHiddenThumb)
            ScRestoreTray()
        ScClickAt(cx, cy, false, false)
        return true
    }
    ; 其它可见窗口的标签：点了就切到那个窗口
    if (it.win) {
        ScActivateWindow(it.win)
        return true
    }
    ; 像素检测出来的可点区域（无 UIA 元素）：直接点框中心
    if (it.HasProp("px") && it.px) {
        ScClickAt(cx, cy, false)
        return true
    }
    ; 缓存的 UIA 元素（只有几何信息、没有元素指针）：鼠标点中心
    if (it.HasProp("mc") && it.mc) {
        ScClickAt(cx, cy, !it.tb)
        return true
    }
    ; 缩略图项：还原浮窗后等它重画（~0.5s），直接鼠标点字母所在的缩略图位置
    ; （浮窗和开始菜单一样在 band 6，画提示层时先 SW_HIDE 藏起来、靠快照显示字母）
    if (it.thumb) {
        global g_scHiddenThumb, g_scHiddenStart, g_scNeedsStartUnhide
        h := g_scHiddenThumb
        if (h) {
            g_scHiddenThumb := 0
        } else if (g_scHiddenStart) {
            cls := Buffer(128, 0)
            if (DllCall("GetClassNameW", "ptr", g_scHiddenStart, "ptr", cls, "int", 64)
                && StrGet(cls, "UTF-16") = "TaskListThumbnailWnd") {
                h := g_scHiddenStart
                g_scHiddenStart := 0
            }
        }
        if (h && DllCall("IsWindow", "ptr", h, "int")) {
            ; 光标先移到缩略图上（保持悬停），浮窗才会重画并保持打开，再直接点字母所在位置
            DllCall("SetCursorPos", "int", it.cx, "int", it.cy)
            DllCall("ShowWindow", "ptr", h, "int", 5)
            Sleep 500
        }
        ScClickAt(it.cx, it.cy, false)
        ; 缩略图点击已经切到目标窗口，清掉「开始菜单 CoreWindow 留着 SW_HIDE」的标记，
        ; 否则随后 ScExplorerAutoHl → ScStart(hwnd) 里的 ScUnhidePendingStart() 会把开始菜单翻出来盖住它
        g_scNeedsStartUnhide := 0
        return true
    }
    pElem := it.elem
    if !pElem
        return false
    ; ★ 文本输入框（Edit）不能走 UIA Invoke / SetFocus：
    ;   Chromium/Electron 的 Edit 也暴露 Invoke，但 Invoke 是无障碍聚焦，
    ;   Chromium 不会把正确的插入符位置报给输入法 → 候选窗停在旧位置
    ;   （实测 WorkBuddy 输入框：候选窗跑到左上角，而鼠标点击就正常）。
    ;   所以 Edit 一律走鼠标点击。
    if (it.ct = 50004) {
        ScClickAt(cx, cy, !it.tb)
        return true
    }
    ; ★ 树节点（TreeItem）不能走 UIA：资源管理器左侧导航树的 SelectionItem.Select
    ;   只会把节点选中（IsSelected 变 1），不会导航到该文件夹（2026-12-30 实测）；
    ;   鼠标点击节点中心才会切换右侧内容。所以 TreeItem 一律走点击。
    if (it.ct = 50024) {
        ScClickAt(cx, cy, !it.tb)
        return true
    }
    ; ★ 文本输入框（Chromium/Electron 的 contenteditable 有时报 Button 50000、有时报 Edit 50004）：
    ;   只要支持 ValuePattern(10002) 就是可编辑文本框，一律走鼠标点击；
    ;   若走 UIA Invoke/SetFocus，Chromium 不会把插入符位置报给输入法 → 候选框停在页面旧位置
    pVal := 0
    if (DllCall(SkVtbl(pElem, 16), "ptr", pElem, "int", 10002, "ptr*", &pVal, "int") = 0 && pVal) {
        DllCall(SkVtbl(pVal, 2), "ptr", pVal, "int")
        ScClickAt(cx, cy, !it.tb)
        return true
    }
    ; 10000 Invoke / 10010 SelectionItem / 10015 Toggle / 10005 ExpandCollapse
    for patId in [10000, 10010, 10015, 10005] {
        pPat := 0
        hr := DllCall(SkVtbl(pElem, 16), "ptr", pElem, "int", patId, "ptr*", &pPat, "int")
        if (hr = 0 && pPat) {
            hr2 := DllCall(SkVtbl(pPat, 3), "ptr", pPat, "int")
            DllCall(SkVtbl(pPat, 2), "ptr", pPat, "int")
            if (hr2 = 0)
                return true
        }
    }
    ScClickAt(cx, cy, !it.tb)
    return true
}

; 前台窗口在屏幕上的「可见矩形」列表（[l,t,r,b]...）：扣掉 z 序在它上面的可见窗口
; （置顶的 WorkBuddy/挂件、任务栏等）。用途：被上层窗口盖住的部分不该出标签
; （UIA 也会报被盖住的元素）。
; 当前窗口之上的同进程弹出窗口（菜单/下拉框等小窗口，如 xiadan 的 DuiMenuWnd）
; 返回 [[hwnd, l, t, r, b], ...]：EnumWindows 按 z 序从上到下，排在 hwnd 之前的就是盖在它上面的
ScPopupWindows(hwnd) {
    global g_scEnumAll
    g_scEnumAll := []
    cb := CallbackCreate(ScEnumProc, "F", 2)
    DllCall("EnumWindows", "ptr", cb, "ptr", 0)
    CallbackFree(cb)
    myPid := DllCall("GetCurrentProcessId", "uint")
    apid := 0
    DllCall("GetWindowThreadProcessId", "ptr", hwnd, "uint*", &apid)
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    out := []
    for w in g_scEnumAll {
        h := w[1], l := w[2], t := w[3], r := w[4], b := w[5]
        if (h = hwnd)
            break
        if (r <= l || b <= t)
            continue
        pid := 0
        DllCall("GetWindowThreadProcessId", "ptr", h, "uint*", &pid)
        if (pid != apid || pid = myPid)
            continue
        if !DllCall("IsWindowVisible", "ptr", h, "int")
            continue
        if DllCall("IsIconic", "ptr", h, "int")
            continue
        if (r <= vx || l >= vx + vw || b <= vy || t >= vy + vh)
            continue
        if (r - l > 600 || b - t > 800)       ; 只要菜单/下拉这种小窗，大浮窗不算
            continue
        out.Push([h, l, t, r, b])
    }
    return out
}

; 自绘标题栏对话框的关闭按钮：隐藏的 Button 子窗，位于窗口右上角标题栏区域（16~48px）
; （用 FindWindowExW 直接遍历 Button 类子窗，不走 EnumChildWindows 回调，避免回调线程上的堆问题）
ScHiddenTitleButtons(hwnd, parts) {
    out := []
    wx := 0, wy := 0, ww := 0, wh := 0
    try WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
    catch
        return out
    if (ww < 100 || wh < 100)
        return out
    c := 0
    loop {
        c := DllCall("FindWindowExW", "ptr", hwnd, "ptr", c, "wstr", "Button", "ptr", 0, "ptr")
        if !c
            break
        if DllCall("IsWindowVisible", "ptr", c, "int")
            continue
        rc := Buffer(16, 0)
        if !DllCall("GetWindowRect", "ptr", c, "ptr", rc, "int")
            continue
        l := NumGet(rc, 0, "int"), t := NumGet(rc, 4, "int"), r := NumGet(rc, 8, "int"), b := NumGet(rc, 12, "int")
        w := r - l, h := b - t
        if (w < 16 || w > 48 || h < 16 || h > 48)
            continue
        if (l < wx + ww - 70 || r > wx + ww + 4 || t < wy - 2 || b > wy + 64)
            continue
        cx := (l + r) // 2, cy := (t + b) // 2
        if (parts.Length > 0 && !ScPointInParts(cx, cy, parts))
            continue
        out.Push({elem: 0, ct: 0, l: l, t: t, r: r, b: b, cx: cx, cy: cy, label: "", nm: "", win: 0, tb: 0, thumb: 0, px: 1, mc: 0})
    }
    return out
}

ScVisiblePartsOfActive(hwnd) {
    global g_scEnumAll
    g_scEnumAll := []
    cb := CallbackCreate(ScEnumProc, "F", 2)
    DllCall("EnumWindows", "ptr", cb, "ptr", 0)
    CallbackFree(cb)
    myPid := DllCall("GetCurrentProcessId", "uint")
    rc := 0
    above := []
    for w in g_scEnumAll {
        h := w[1], l := w[2], t := w[3], r := w[4], b := w[5]
        if (h = hwnd) {
            rc := [l, t, r, b]
            break
        }
        if (r <= l || b <= t)
            continue
        pid := 0
        DllCall("GetWindowThreadProcessId", "ptr", h, "uint*", &pid)
        if (pid = myPid)
            continue
        if !DllCall("IsWindowVisible", "ptr", h, "int")
            continue
        if DllCall("IsIconic", "ptr", h, "int")
            continue
        clsBuf := Buffer(256, 0)
        DllCall("GetClassNameW", "ptr", h, "ptr", clsBuf, "int", 255)
        cname := StrGet(clsBuf)
        if (cname = "Progman" || cname = "WorkerW" || cname = "Static")
            continue
        exs := DllCall("GetWindowLongPtrW", "ptr", h, "int", -20, "ptr")
        if (exs & 0x20)               ; WS_EX_TRANSPARENT 点击穿透的透明覆盖层（如天狼50 的 TLBrowser，和主窗同 rect）不遮挡
            continue
        above.Push([l, t, r, b])
    }
    parts := []
    if !rc
        return parts
    parts := [rc]
    for oc in above {
        nxt := []
        for p in parts {
            subs := ScRectSubtract(p, oc)
            for q in subs
                nxt.Push(q)
        }
        parts := nxt
        if (parts.Length = 0)
            break
    }
    return parts
}

; 点 (cx,cy) 是否落在可见矩形列表里
ScPointInParts(cx, cy, parts) {
    for p in parts {
        if (cx >= p[1] && cx <= p[3] && cy >= p[2] && cy <= p[4])
            return true
    }
    return false
}

; 切到指定窗口（Shortcat 点其它窗口的标签时用）
ScActivateWindow(hwnd) {
    if !DllCall("IsWindow", "ptr", hwnd, "int")
        return false
    try WinActivate("ahk_id " hwnd)
    Sleep 40
    if (WinExist("A") = hwnd)
        return true
    ; 退路：按一下 Alt 解除前台锁，再 SetForegroundWindow
    DllCall("keybd_event", "uchar", 0x12, "uchar", 0, "uint", 0, "ptr", 0)
    DllCall("keybd_event", "uchar", 0x12, "uchar", 0, "uint", 2, "ptr", 0)
    DllCall("SetForegroundWindow", "ptr", hwnd)
    Sleep 40
    return (WinExist("A") = hwnd)
}

; 光标挪到 (cx,cy) 点一下，并停在点击位置（鼠标不自己跳回原处）；rightBtn=true 右键
; dblClick=true（仅左键）：双击（资源管理器文件项打开文件用）
ScClickAt(cx, cy, restoreStart := true, rightBtn := false, dblClick := false) {
    ; 开始菜单模式退路点击：先把藏起来的菜单/任务栏窗口还原，等它画出来再点
    ; （点任务栏项只还原任务栏，不把开始菜单也翻出来）
    global g_scHiddenStart, g_scHiddenTray, g_scHiddenThumb
    global g_injCtrlUpTick, g_ctrlHeld, g_ctrlRepeated
    rh := 0
    if (restoreStart && (g_scHiddenStart || g_scHiddenTray || g_scHiddenThumb)) {
        rh := ScRestoreStart()
        Sleep 120
    } else if (g_scHiddenTray || g_scHiddenThumb) {
        ScRestoreTray()
        Sleep 120
    }
    DllCall("SetCursorPos", "int", cx, "int", cy)
    ; 双击打开（资源管理器文件/文件夹）：压缩按下-抬起间隔（原来 30+25+25+25+25+30=160ms，太慢），
    ; 两次点击间隔 16ms 仍远小于系统双击判定时间（默认 500ms），Explorer 正常识别为双击
    if (dblClick && !rightBtn && !rh) {
        ; 临时把系统定时器精度提到 1ms：不然 Sleep(8) 会被量化成 ~15.6ms 一档，省不下来
        DllCall("winmm\timeBeginPeriod", "uint", 1)
        Sleep 8
        DllCall("mouse_event", "uint", 0x0002, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTDOWN
        Sleep 6
        DllCall("mouse_event", "uint", 0x0004, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTUP
        Sleep 10
        DllCall("mouse_event", "uint", 0x0002, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTDOWN
        Sleep 6
        DllCall("mouse_event", "uint", 0x0004, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTUP
        Sleep 4
        DllCall("winmm\timeEndPeriod", "uint", 1)
        return
    }
    Sleep 30
    if (rightBtn) {
        ; ★ 按住 Ctrl 输入字母触发的右键点击：Ctrl 物理还按着 → 系统收到 Ctrl+右键，
        ;   Win11 资源管理器会把它当成「文件夹空白处右键」弹背景菜单（不是该文件/文件夹的菜单）。
        ;   点击前先把按着的 Ctrl 从系统层面松开，点完再按回去（用户仍按着 Ctrl）。
        lc := GetKeyState("LCtrl", "P"), rc := GetKeyState("RCtrl", "P")
        if (lc) {
            g_injCtrlUpTick := A_TickCount      ; 让脚本自己的 $~*LCtrl Up 热键忽略这次注入（不判轻敲）
            SendInput "{Blind}{LCtrl up}"
        }
        if (rc)
            SendInput "{Blind}{RCtrl up}"
        if (lc || rc)
            Sleep 10
        DllCall("mouse_event", "uint", 0x0008, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; RIGHTDOWN
        Sleep 30
        DllCall("mouse_event", "uint", 0x0010, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; RIGHTUP
        if (lc) {
            SendInput "{Blind}{LCtrl down}"
            ; 注入的 down 会触发 $~*LCtrl 热键把状态重置成「新按下、未用过」→ 等它跑完再标记成「按住过」，
            ; 否则用户松开 Ctrl 时会被判成「轻敲 Ctrl」补发 Esc，把刚弹出的右键菜单关掉
            Sleep 30
            g_ctrlHeld := true
            g_ctrlRepeated := true
        }
        if (rc)
            SendInput "{Blind}{RCtrl down}"
    } else {
        DllCall("mouse_event", "uint", 0x0002, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTDOWN
        Sleep 25
        DllCall("mouse_event", "uint", 0x0004, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTUP
        if (dblClick) {
            Sleep 25
            DllCall("mouse_event", "uint", 0x0002, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTDOWN
            Sleep 25
            DllCall("mouse_event", "uint", 0x0004, "int", 0, "int", 0, "uint", 0, "ptr", 0)   ; LEFTUP
        }
    }
    Sleep 30
}

; ---------------- 覆盖层（分层窗口 + GDI 画标签） ----------------

; 在覆盖层底图（屏幕快照 DIB，ppv 指向 BGRA 像素）的 [x0,x1]×[y0,y1] 区域里找最右侧亮像素（文字墨迹）的 x 坐标；
; 开始菜单应用列表用它把标签紧跟在文字后面（按字体估算的宽度比实际菜单字体小，长名字会被盖掉一截）。
; 找不到返回 -1。
ScSnapInkRight(ppv, vw, vh, vx, vy, x0, y0, x1, y1) {
    x0 := Max(x0, vx), y0 := Max(y0, vy)
    x1 := Min(x1, vx + vw - 1), y1 := Min(y1, vy + vh - 1)
    if (x1 < x0 || y1 < y0)
        return -1
    best := -1
    rowBytes := vw * 4
    yy := y0
    while (yy <= y1) {
        base := ppv + (yy - vy) * rowBytes
        xx := x1
        while (xx >= x0) {
            p := base + (xx - vx) * 4
            b := NumGet(p, 0, "uchar"), g := NumGet(p, 1, "uchar"), r := NumGet(p, 2, "uchar")
            if (r > 120 || g > 120 || b > 120) {
                if (xx > best)
                    best := xx
                break
            }
            xx -= 1
        }
        yy += 1
    }
    return best
}

; 开始菜单弹出有淡入动画（本机实测 0.7s 时菜单面板还是半透明的，透出后面窗口的文字）。
; 动画没结束就 BitBlt 快照 → 截到的菜单是半透明的，随后真菜单被藏掉，用户看到的就是「半透明菜单」。
; 抓图前反复抓面板内一条横带（宽 r-l、高 3px）逐字节比对：动画期间整条带都在变，
; 连续 3 次（间隔 ~35ms）完全相同 = 淡入动画结束；最多等 2000ms。
; ★ 不能用屏幕 DC 的 GetPixel 逐点采样：每次 GetPixel 要跨 DWM 往返 ~20-30ms，25 个点一轮 0.7s，
;   两轮相等要 1.5s 以上，直接把 2s 超时耗光（实测等了 2s 才截图，覆盖层出现拖到 2.65s）。
ScWaitMenuPanelStable(l, t, r, b, maxMs := 2000) {
    cw := r - l, ch := 3
    if (cw < 40 || b - t < 40)
        return
    yy := t + (b - t) * 2 // 3
    if (yy + ch > b)
        yy := b - ch
    hdcScreen := DllCall("GetDC", "ptr", 0, "ptr")
    if !hdcScreen
        return
    hdcMem := DllCall("CreateCompatibleDC", "ptr", hdcScreen, "ptr")
    bmi := Buffer(40, 0)
    NumPut("uint", 40, bmi, 0)
    NumPut("int", cw, bmi, 4)
    NumPut("int", -ch, bmi, 8)
    NumPut("ushort", 1, bmi, 12)
    NumPut("ushort", 32, bmi, 14)
    NumPut("uint", 0, bmi, 16)
    ppv := 0
    hbm := DllCall("CreateDIBSection", "ptr", hdcScreen, "ptr", bmi, "uint", 0, "ptr*", &ppv, "ptr", 0, "uint", 0, "ptr")
    if (!hdcMem || !hbm || !ppv) {
        if (hbm)
            DllCall("DeleteObject", "ptr", hbm)
        if (hdcMem)
            DllCall("DeleteDC", "ptr", hdcMem)
        DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
        return
    }
    old := DllCall("SelectObject", "ptr", hdcMem, "ptr", hbm)
    n := cw * ch * 4
    prev := Buffer(n, 0)
    have := false, same := 0, t0 := A_TickCount
    Loop {
        DllCall("BitBlt", "ptr", hdcMem, "int", 0, "int", 0, "int", cw, "int", ch, "ptr", hdcScreen, "int", l, "int", yy, "uint", 0x40CC0020)
        if (have && DllCall("msvcrt\memcmp", "ptr", prev, "ptr", ppv, "uptr", n, "int") = 0 && A_TickCount - t0 >= 120) {
            same += 1
            if (same >= 2)
                break
        } else
            same := 0
        DllCall("RtlMoveMemory", "ptr", prev, "ptr", ppv, "uptr", n)
        have := true
        if (A_TickCount - t0 > maxMs)
            break
        Sleep 35
    }
    DllCall("SelectObject", "ptr", hdcMem, "ptr", old)
    DllCall("DeleteObject", "ptr", hbm)
    DllCall("DeleteDC", "ptr", hdcMem)
    DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
}

; 开始菜单模式底图：把屏幕上的菜单面板区域抓下来，画进覆盖层的 DIB（位置 1:1）。
; 抓「所有可点项的包围盒 + 四周 48px 边距」，基本正好盖住菜单面板（含圆角阴影）；
; 任务栏（开始菜单弹出时也会一起升到 band 6 盖住覆盖层）也截下来。
ScCaptureMenu(hdcMem, ppv, vw, vh, vx, vy) {
    global g_scCapL, g_scCapT, g_scCapR, g_scCapB, g_scTrayHwnd, g_scThumbHwnd
    if (g_scCapR > g_scCapL && g_scCapB > g_scCapT) {
        l := g_scCapL, t := g_scCapT, r := g_scCapR, b := g_scCapB
        tW := A_TickCount
        ScWaitMenuPanelStable(l, t, r, b)   ; 等淡入动画结束再截图，否则快照半透明
        m := 48
        l := Max(vx, l - m), t := Max(vy, t - m)
        r := Min(vx + vw, r + m), b := Min(vy + vh, b + m)
        ScCaptureRect(hdcMem, ppv, vw, vh, vx, vy, l, t, r - l, b - t)
        try {
            pcx := (g_scCapL + g_scCapR) // 2, pcy := (g_scCapT + g_scCapB) // 2
            pv := NumGet(ppv + (pcy - vy) * vw * 4 + (pcx - vx) * 4, "uint")
            FileAppend("  capture t=" A_TickCount " waited=" (A_TickCount - tW) " center=" Format("0x{:08X}", pv) "`n", A_Temp "\sc_items.log", "UTF-8")
        }
    }
    for wh in [g_scTrayHwnd, g_scThumbHwnd] {
        if (wh && DllCall("IsWindowVisible", "ptr", wh, "int")) {
            tr := Buffer(16, 0)
            if DllCall("GetWindowRect", "ptr", wh, "ptr", tr, "int") {
                l := Max(vx, NumGet(tr, 0, "int")), t := Max(vy, NumGet(tr, 4, "int"))
                r := Min(vx + vw, NumGet(tr, 8, "int")), b := Min(vy + vh, NumGet(tr, 12, "int"))
                if (r > l && b > t)
                    ScCaptureRect(hdcMem, ppv, vw, vh, vx, vy, l, t, r - l, b - t)
            }
        }
    }
}

; 截屏幕 (l,t,cw,ch) 一块 → 贴进覆盖层 DIB（hdcMem 已选入 DIB）→ 该块 alpha 设 255
ScCaptureRect(hdcMem, ppv, vw, vh, vx, vy, l, t, cw, ch) {
    hdcScreen := DllCall("GetDC", "ptr", 0, "ptr")
    if !hdcScreen
        return
    hdcCap := DllCall("CreateCompatibleDC", "ptr", hdcScreen, "ptr")
    hbmCap := DllCall("CreateCompatibleBitmap", "ptr", hdcScreen, "int", cw, "int", ch)
    if (!hdcCap || !hbmCap) {
        if (hbmCap)
            DllCall("DeleteObject", "ptr", hbmCap)
        if (hdcCap)
            DllCall("DeleteDC", "ptr", hdcCap)
        DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
        return
    }
    oldCap := DllCall("SelectObject", "ptr", hdcCap, "ptr", hbmCap)
    ; SRCCOPY | CAPTUREBLT（0x40CC0020）
    DllCall("BitBlt", "ptr", hdcCap, "int", 0, "int", 0, "int", cw, "int", ch, "ptr", hdcScreen, "int", l, "int", t, "uint", 0x40CC0020)
    DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
    DllCall("BitBlt", "ptr", hdcMem, "int", l - vx, "int", t - vy, "int", cw, "int", ch, "ptr", hdcCap, "int", 0, "int", 0, "uint", 0x00CC0020)
    DllCall("SelectObject", "ptr", hdcCap, "ptr", oldCap)
    DllCall("DeleteObject", "ptr", hbmCap)
    DllCall("DeleteDC", "ptr", hdcCap)
    ; GDI BitBlt 会把 alpha 字节写成 0（分层窗口下整块透明）→ 重设 alpha=255
    rowBytes := vw * 4
    p := ppv + (t - vy) * rowBytes + (l - vx) * 4
    Loop ch {
        addr := p
        Loop cw {
            NumPut("uchar", 255, addr + 3)
            addr += 4
        }
        p += rowBytes
    }
}

ScShowOverlay() {
    global g_scHwnd, g_scItems, g_scVx, g_scVy, g_scVw, g_scVh
    global g_scHdcMem, g_scHbm, g_scOldBmp, g_scFont, g_scOldFont, g_scFontSm, g_scFontMeas
    global g_scStartMenu, g_scTarget, g_scHiddenStart, g_scHiddenPops, g_scTrayHwnd, g_scHiddenTray
    global g_scThumbHwnd, g_scHiddenThumb, g_scCapL, g_scCapT, g_scCapR, g_scCapB, g_scSmTries
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    g_scVx := vx, g_scVy := vy, g_scVw := vw, g_scVh := vh
    if (vw <= 0 || vh <= 0)
        return false
    ; 调试：开始菜单模式把收集到的项（字母/坐标）覆盖写到 %TEMP%\sc_items.log，
    ; 用来定位「只有任务栏图标有标签、菜单项没标签」到底是菜单项收集到 0 个，还是坐标不对
    if (g_scStartMenu) {
        try {
            dbg := "t=" A_TickCount " n=" g_scItems.Length " tries=" g_scSmTries " target=" g_scTarget " cap=" g_scCapL "," g_scCapT "," g_scCapR "," g_scCapB "`n"
            for i, it in g_scItems {
                if (i > 60)
                    break
                dbg .= i " label=" (it.HasProp("label") ? it.label : "-") " l=" it.l " t=" it.t " r=" it.r " b=" it.b " cx=" it.cx " cy=" it.cy " tb=" (it.HasProp("tb") ? it.tb : 0) "`n"
            }
            f := FileOpen(A_Temp "\sc_items.log", "w", "UTF-8")
            f.Write(dbg)
            f.Close()
        }
    }
    hdcScreen := DllCall("GetDC", "ptr", 0, "ptr")
    if !hdcScreen
        return false
    hdcMem := DllCall("CreateCompatibleDC", "ptr", hdcScreen, "ptr")
    bmi := Buffer(40, 0)
    NumPut("uint", 40, bmi, 0)        ; biSize
    NumPut("int", vw, bmi, 4)         ; biWidth
    NumPut("int", -vh, bmi, 8)        ; biHeight（负数 = 自上而下）
    NumPut("ushort", 1, bmi, 12)      ; biPlanes
    NumPut("ushort", 32, bmi, 14)     ; biBitCount
    NumPut("uint", 0, bmi, 16)        ; biCompression = BI_RGB
    ppv := 0
    hbm := DllCall("CreateDIBSection", "ptr", hdcScreen, "ptr", bmi, "uint", 0, "ptr*", &ppv, "ptr", 0, "uint", 0, "ptr")
    DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
    if (!hdcMem || !hbm || !ppv) {
        if (hbm)
            DllCall("DeleteObject", "ptr", hbm)
        if (hdcMem)
            DllCall("DeleteDC", "ptr", hdcMem)
        return false
    }
    oldBmp := DllCall("SelectObject", "ptr", hdcMem, "ptr", hbm)
    DllCall("RtlZeroMemory", "ptr", ppv, "uptr", vw * vh * 4)
    ; 开始菜单模式：把菜单画面截下来画进覆盖层当底图（真菜单窗口马上要藏起来）
    if g_scStartMenu
        ScCaptureMenu(hdcMem, ppv, vw, vh, vx, vy)
    hFont := DllCall("CreateFontW", "int", -14, "int", 0, "int", 0, "int", 0, "int", 700
        , "uint", 0, "uint", 0, "uint", 0, "uint", 1, "uint", 0, "uint", 0, "uint", 4, "uint", 0
        , "wstr", "Segoe UI", "ptr")
    oldFont := DllCall("SelectObject", "ptr", hdcMem, "ptr", hFont)
    hFontSm := DllCall("CreateFontW", "int", -11, "int", 0, "int", 0, "int", 0, "int", 700
        , "uint", 0, "uint", 0, "uint", 0, "uint", 1, "uint", 0, "uint", 0, "uint", 4, "uint", 0
        , "wstr", "Segoe UI", "ptr")
    DllCall("SetBkMode", "ptr", hdcMem, "int", 1)       ; TRANSPARENT
    DllCall("SetTextColor", "ptr", hdcMem, "uint", 0)   ; 黑字
    ; 量文件名宽度用（近似资源管理器列表字体：Segoe UI 9pt 常规）
    hFontMeas := DllCall("CreateFontW", "int", -12, "int", 0, "int", 0, "int", 0, "int", 400
        , "uint", 0, "uint", 0, "uint", 0, "uint", 1, "uint", 0, "uint", 0, "uint", 4, "uint", 0
        , "wstr", "Segoe UI", "ptr")

    g_scHdcMem := hdcMem, g_scHbm := hbm, g_scOldBmp := oldBmp
    g_scFont := hFont, g_scOldFont := oldFont, g_scFontSm := hFontSm, g_scFontMeas := hFontMeas

    ; 开始菜单模式：任务栏（竖排在屏幕右侧）左侧那一列给任务栏标签用
    tbL := 0
    if (g_scStartMenu && g_scTrayHwnd) {
        tr := Buffer(16, 0)
        if DllCall("GetWindowRect", "ptr", g_scTrayHwnd, "ptr", tr, "int")
            tbL := NumGet(tr, 0, "int")
    }
    ; 资源管理器/桌面/任务栏（explorer.exe）：保留原来的居中方案（树节点放右侧、文件名后等专用规则）；
    ; 开始菜单也改用默认的「元素中心再向右下偏移」方案（2026-12-31 用户要求：原来放元素左边/磁贴右上角
    ; / 应用名后面，看起来都偏在元素左侧，改为统一中心右下偏移）
    keepCenter := false
    if (g_scTarget) {
        try {
            if (WinGetProcessName("ahk_id " g_scTarget) = "explorer.exe") {
                ; 属性对话框等 #32770 虽然也属于 explorer.exe，但不是资源管理器主窗，
                ; 也该走默认的「元素中心往右下偏移」；keepCenter 只给资源管理器/桌面/任务栏
                wc := WinGetClass("ahk_id " g_scTarget)
                if (g_scStartMenu || wc = "CabinetWClass" || wc = "Progman" || wc = "WorkerW")
                    keepCenter := true
            }
        }
    }
    placed := []
    dbgB := ""
    for it in g_scItems {
        len := StrLen(it.label)
        bw := 14 + len * 9
        bh := 20
        ; 窄格（同花顺周期页签「日 周 月 季 年 1分 5分 15分…」只有 16~24px 宽）：
        ; 按原尺寸 32px 宽的标签会互相压住 → 被挤到下一行，看着就像漏标了几个；
        ; 改成按格宽收窄 + 小字号，标签正好落在各自格上，互不重叠
        iw := it.r - it.l
        rowKind := (it.HasProp("row") && it.row) ? it.row : 0
        compact := (iw > 0 && iw < 26 && !it.win && it.HasProp("px") && it.px)
        if (compact) {
            bw := iw + 1
            if (bw < 17)
                bw := 17
            bh := 18
        }
        ; ★ 默认位置：先按元素中心居中，再整体向右下偏移半个标签（横 bw//2、竖 bh//2）——
        ;   标签左上角落在元素中心，只盖住元素右下半块，左上半块的原内容保持可见
        ;   （之前纯居中画 32x20 标签，遇到网页 40~60px 小按钮会把文字整块盖死，看不出下面是什么）
        ;   例外：窄格标签（同花顺周期页签）居中贴合格子；explorer.exe（资源管理器/桌面/任务栏）和开始菜单保持原居中方案
        if (compact || keepCenter)
            x1 := it.cx - bw // 2, y1 := it.cy - bh // 2
        else
            x1 := it.cx - bw // 2 + bw // 2, y1 := it.cy - bh // 2 + bh // 2
        ; 详细信息列表整行项（资源管理器文件列表等）：标签放文件名后面（量出文件名宽度），
        ; 不再按整行居中——整行横跨所有列，居中会落到「修改日期」等列的空地上
        if (it.HasProp("nm") && it.nm != "" && g_scFontMeas) {
            rcM := Buffer(16, 0)
            DllCall("SelectObject", "ptr", g_scHdcMem, "ptr", g_scFontMeas)
            DllCall("DrawTextW", "ptr", g_scHdcMem, "wstr", it.nm, "int", -1, "ptr", rcM, "uint", 0x400 | 0x20 | 0x800)
            tw := NumGet(rcM, 8, "int") - NumGet(rcM, 0, "int")
            x1 := it.l + 26 + tw + 4
            if (x1 + bw > it.r - 2)
                x1 := it.r - bw - 2
            ; 详细信息列表整行横跨所有列，it.cx 落在文件名右侧的空白列里，
            ; 右键那里弹的是文件夹空白菜单而不是这个文件的菜单 → 点击点单独落在文件名文字上
            it.ix := it.l + 26 + tw // 2
            it.iy := it.cy
        }
        ; 树节点（资源管理器左侧导航树等）：UIA 矩形只包住图标+文字（宽 28~210px），
        ; 居中画 32px 的标签会把整段文字盖住 → 放到条目右侧，紧贴文字后面
        if (it.ct = 50024) {
            x1 := it.r + 4
        }
        ; 像素检测出的列表行（同花顺左侧股票列表等，整行可点）：标签放行首，压住行号/代码开头，
        ; 不挡股票名和涨幅（居中会盖住涨幅数字）
        if (it.HasProp("row") && it.row) {
            x1 := it.l + 1
            y1 := it.cy - bh // 2
        }
        ; 开始菜单（长按左Win 弹出）也走上面的默认规则：标签左上角落在元素中心（即居中后再向右下偏移半个标签），
        ; 不再按元素类型分别贴左边/磁贴右上角/文字后面（那些规则会让标签偏在元素左侧）
        if (x1 < vx)
            x1 := vx
        if (y1 < vy)
            y1 := vy
        if (x1 + bw > vx + vw)
            x1 := vx + vw - bw
        if (y1 + bh > vy + vh)
            y1 := vy + vh - bh
        ; 和已放的标签重叠就往下挪（最多 8 次），挪到底再夹回屏幕内（窄格标签本身已按格宽收窄，不参与挪动）
        if !compact {
            Loop 8 {
                hit := false
                for r in placed {
                    if (x1 < r[3] && x1 + bw > r[1] && y1 < r[4] && y1 + bh > r[2]) {
                        hit := true
                        if (g_scStartMenu)       ; 开始菜单/任务栏：紧贴上一个标签下沿，不浪费行距
                            y1 := r[4] + 1
                        break
                    }
                }
                if !hit
                    break
                if (!g_scStartMenu)
                    y1 += bh + 2
            }
            if (y1 + bh > vy + vh) {
                y1 := vy + vh - bh
                if (g_scStartMenu) {         ; 到底了（如任务栏最下面的「显示桌面」）→ 往上找空位
                    Loop 8 {
                        hit := false
                        for r in placed {
                            if (x1 < r[3] && x1 + bw > r[1] && y1 < r[4] && y1 + bh > r[2]) {
                                hit := true
                                y1 := r[2] - bh - 1
                                break
                            }
                        }
                        if !hit
                            break
                    }
                    if (y1 < vy)
                        y1 := vy
                }
            }
        }
        placed.Push([x1, y1, x1 + bw, y1 + bh])
        ; 窗口标签=蓝底；当前窗口元素=黄底
        bg := it.win ? 0xFF5AD0FF : 0xFFD6F04A
        DllCall("SelectObject", "ptr", g_scHdcMem, "ptr", compact ? g_scFontSm : g_scFont)
        ScDrawBadge(ppv, vw, x1 - vx, y1 - vy, x1 - vx + bw, y1 - vy + bh, it.label, bg)
        if (g_scStartMenu && placed.Length <= 3)
            dbgB .= "  badge" placed.Length " " it.label " x=" x1 " y=" y1 " w=" bw "`n"
    }
    if (g_scStartMenu) {
        try FileAppend(dbgB "  loopdone t=" A_TickCount " ppv=" ppv " vx=" vx " vw=" vw "`n", A_Temp "\sc_items.log", "UTF-8")
    }

    ; 开始菜单模式：真菜单窗口和任务栏都在更高的 band（ZBID_SYSTEM_TOOLS）上盖着覆盖层 → 藏起来
    ; （窗口还在、UIA 还能点，只是不画；底图里已经有它们的画面）
    if (g_scStartMenu) {
        g_scHiddenStart := g_scTarget
        DllCall("ShowWindow", "ptr", g_scTarget, "int", 0)
        ; ★ 系统偶发会在 SW_HIDE 之后立刻又把开始菜单窗口显示出来（实测 ~1/8 概率）：真菜单在更高 band，
        ;   重新显示后压在覆盖层上面 → 菜单快照和 aa…az 标签全被挡住，只剩任务栏标签可见（用户报的「只有任务栏
        ;   图标有字母高亮、菜单项没有」）。这里确认它真的藏住了，没藏住就再藏（最多 ~90ms）。
        Loop 6 {
            if (!DllCall("IsWindowVisible", "ptr", g_scTarget, "int"))
                break
            Sleep 15
            DllCall("ShowWindow", "ptr", g_scTarget, "int", 0)
        }
        ; 开始菜单上弹着的右键菜单（Xaml_WindowedPopupClass 小窗）不会跟着藏，会盖在覆盖层上挡标签 → 一起藏
        g_scHiddenPops := ScHideStartPopups()
        if (g_scTrayHwnd) {
            g_scHiddenTray := g_scTrayHwnd
            DllCall("ShowWindow", "ptr", g_scTrayHwnd, "int", 0)
        }
        if (g_scThumbHwnd && g_scThumbHwnd != g_scTarget) {
            g_scHiddenThumb := g_scThumbHwnd
            DllCall("ShowWindow", "ptr", g_scThumbHwnd, "int", 0)
        }
    }
    ; WS_POPUP | WS_EX_LAYERED | [WS_EX_TRANSPARENT] | WS_EX_TOOLWINDOW | WS_EX_TOPMOST | WS_EX_NOACTIVATE
    ; 普通模式要 TRANSPARENT（点击穿透到下面的真窗口）；开始菜单模式真菜单藏着，
    ; 不能穿透 —— 否则点到快照上的菜单项会点到后面的桌面/窗口，所以不加 TRANSPARENT（点击被覆盖层吞掉）
    ex := 0x80000 | 0x80 | 0x8 | 0x08000000
    if (!g_scStartMenu)
        ex |= 0x20
    hwnd := DllCall("CreateWindowExW", "uint", ex, "wstr", "Static", "wstr", "ScHintOverlay", "uint", 0x80000000
        , "int", vx, "int", vy, "int", vw, "int", vh, "ptr", 0, "ptr", 0, "ptr", 0, "ptr", 0, "ptr")
    if !hwnd {
        ScRestoreStart()
        ScFreeGdi()
        return false
    }
    ptDst := Buffer(8, 0), sz := Buffer(8, 0), ptSrc := Buffer(8, 0), bf := Buffer(4, 0)
    NumPut("int", vx, ptDst, 0), NumPut("int", vy, ptDst, 4)
    NumPut("int", vw, sz, 0), NumPut("int", vh, sz, 4)
    NumPut("uchar", 0, bf, 0), NumPut("uchar", 0, bf, 1), NumPut("uchar", 255, bf, 2), NumPut("uchar", 1, bf, 3)
    hr := DllCall("UpdateLayeredWindow", "ptr", hwnd, "ptr", 0, "ptr", ptDst, "ptr", sz, "ptr", hdcMem, "ptr", ptSrc, "uint", 0, "ptr", bf, "uint", 2)
    if (hr = 0) {
        DllCall("DestroyWindow", "ptr", hwnd)
        ScRestoreStart()
        ScFreeGdi()
        return false
    }
    DllCall("ShowWindow", "ptr", hwnd, "int", 4)       ; SW_SHOWNOACTIVATE
    g_scHwnd := hwnd
    if (g_scStartMenu) {
        try FileAppend("  shown t=" A_TickCount " hwnd=" hwnd "`n", A_Temp "\sc_items.log", "UTF-8")
    }
    return true
}

ScFreeGdi() {
    global g_scHdcMem, g_scHbm, g_scOldBmp, g_scFont, g_scOldFont, g_scFontSm, g_scFontMeas
    if (g_scHdcMem) {
        if (g_scOldFont)
            DllCall("SelectObject", "ptr", g_scHdcMem, "ptr", g_scOldFont)
        if (g_scFont)
            DllCall("DeleteObject", "ptr", g_scFont)
        if (g_scFontSm)
            DllCall("DeleteObject", "ptr", g_scFontSm)
        if (g_scFontMeas)
            DllCall("DeleteObject", "ptr", g_scFontMeas)
        if (g_scOldBmp)
            DllCall("SelectObject", "ptr", g_scHdcMem, "ptr", g_scOldBmp)
        if (g_scHbm)
            DllCall("DeleteObject", "ptr", g_scHbm)
        DllCall("DeleteDC", "ptr", g_scHdcMem)
    }
    g_scHdcMem := 0, g_scHbm := 0, g_scOldBmp := 0, g_scFont := 0, g_scOldFont := 0, g_scFontSm := 0, g_scFontMeas := 0
}

ScFillRect(bits, w, x1, y1, x2, y2, argb) {
    rowBytes := w * 4
    p := bits + y1 * rowBytes + x1 * 4
    cnt := x2 - x1
    Loop (y2 - y1) {
        addr := p
        Loop cnt {
            NumPut("uint", argb, addr)
            addr += 4
        }
        p += rowBytes
    }
}

ScDrawBadge(bits, w, x1, y1, x2, y2, label, bg := 0xFFD6F04A) {
    global g_scHdcMem, g_scVh
    if (x1 < 0)
        x1 := 0
    if (y1 < 0)
        y1 := 0
    if (x2 > w)
        x2 := w
    if (y2 > g_scVh)
        y2 := g_scVh
    if (x2 <= x1 || y2 <= y1)
        return
    ScFillRect(bits, w, x1, y1, x2, y2, bg)                  ; 底色（黄=元素，蓝=窗口）
    ScFillRect(bits, w, x1, y1, x2, y1 + 1, 0xFF202020)      ; 上边框
    ScFillRect(bits, w, x1, y2 - 1, x2, y2, 0xFF202020)      ; 下边框
    ScFillRect(bits, w, x1, y1, x1 + 1, y2, 0xFF202020)      ; 左边框
    ScFillRect(bits, w, x2 - 1, y1, x2, y2, 0xFF202020)      ; 右边框
    rc := Buffer(16, 0)
    NumPut("int", x1 + 1, rc, 0), NumPut("int", y1 + 1, rc, 4)
    NumPut("int", x2 - 1, rc, 8), NumPut("int", y2 - 1, rc, 12)
    DllCall("DrawTextW", "ptr", g_scHdcMem, "wstr", label, "int", -1, "ptr", rc, "uint", 0x1 | 0x4 | 0x20)
    ; GDI 画字会把 alpha 字节清 0，分层窗口下会看不见 → 整块重设 alpha=255
    rowBytes := w * 4
    p := bits + y1 * rowBytes + x1 * 4
    Loop (y2 - y1) {
        addr := p
        Loop (x2 - x1) {
            NumPut("uchar", 255, addr + 3)
            addr += 4
        }
        p += rowBytes
    }
}

; ============================================================
; 窗口历史切换热键（基于基准历史，区分超时）
; ============================================================

#b:: {
    global history, baseHistory, lastBPressTime, lastBWindow

    if (history.Length < 1) {
        ToolTip("历史为空")
        SetTimer () => ToolTip(), -1000
        return
    }

    currentTime := A_TickCount
    timeDiff := currentTime - lastBPressTime

    ; 判断是否超时或首次
    if (lastBPressTime = 0 || timeDiff > 3000) {
        ; 超时或首次：重置基准历史为当前history的副本
        baseHistory := history.Clone()
        isTimeout := true
    } else {
        ; 未超时，继续使用现有基准历史
        isTimeout := false
    }

    ; 从基准历史构建去重列表（保留每个窗口最后一次出现，顺序为原始顺序中最后出现的位置）
    dedupHistory := []
    seen := Map()
    for hwnd in baseHistory {
        if seen.Has(hwnd) {
            ; 如果已存在，移除旧位置再添加，确保最后出现的位置在末尾
            for i, h in dedupHistory {
                if (h = hwnd) {
                    dedupHistory.RemoveAt(i)
                    break
                }
            }
        }
        seen[hwnd] := true
        dedupHistory.Push(hwnd)
    }
    ; 此时 dedupHistory 按最后出现顺序排列，第一个最早，最后一个最新

    ; 记录日志
    logBase := ""
    for h in baseHistory
        logBase .= Format("0x{:X} ", h)
    logDedup := ""
    for h in dedupHistory
        logDedup .= Format("0x{:X} ", h)

    ; 获取当前活动窗口
    currHwnd := WinExist("A")
    if !currHwnd
        currHwnd := 0

    ; 优先处理最新窗口最小化的情况（基于去重后的最新窗口）
    latestHwnd := dedupHistory[dedupHistory.Length]
    if WinExist("ahk_id " latestHwnd) && (WinGetMinMax("ahk_id " latestHwnd) = -1) {
        ; 最新窗口最小化，激活它
        WinRestore("ahk_id " latestHwnd)
        WinActivate("ahk_id " latestHwnd)
        title := WinGetTitle("ahk_id " latestHwnd)
        if CarefullySetTopMost(latestHwnd, title) {
            lastBPressTime := currentTime
            lastBWindow := latestHwnd
            return
        }
    }

    ; 确定起始索引
    if (isTimeout) {
        ; 超时：从最新窗口的前一个开始
        startIndex := dedupHistory.Length - 1
    } else {
        ; 未超时：从上一次激活的窗口的前一个开始
        lastIndex := 0
        for i, h in dedupHistory {
            if (h = lastBWindow) {
                lastIndex := i
                break
            }
        }
        if (lastIndex = 0) {
            ; 上次窗口不在基准历史中，重置从最新前一个
            startIndex := dedupHistory.Length - 1
        } else {
            startIndex := lastIndex - 1
        }
    }

    ; 向前搜索存在的窗口（跳过当前窗口）
    targetIndex := startIndex
    while (targetIndex >= 1) {
        targetHwnd := dedupHistory[targetIndex]
        if (targetHwnd = currHwnd) {
            targetIndex--
            continue
        }
        if WinExist("ahk_id " targetHwnd) {
            WinRestore("ahk_id " targetHwnd)
            WinActivate("ahk_id " targetHwnd)
            title := WinGetTitle("ahk_id " targetHwnd)
            if CarefullySetTopMost(targetHwnd, title) {
                lastBPressTime := currentTime
                lastBWindow := targetHwnd
                return
            }
        }
        targetIndex--
    }

    ; 如果未找到，则从末尾重新搜索（跳过当前窗口）
    targetIndex := dedupHistory.Length
    while (targetIndex >= 1) {
        targetHwnd := dedupHistory[targetIndex]
        if (targetHwnd = currHwnd) {
            targetIndex--
            continue
        }
        if WinExist("ahk_id " targetHwnd) {
            WinRestore("ahk_id " targetHwnd)
            WinActivate("ahk_id " targetHwnd)
            title := WinGetTitle("ahk_id " targetHwnd)
            if CarefullySetTopMost(targetHwnd, title) {
                lastBPressTime := currentTime
                lastBWindow := targetHwnd
                return
            }
        }
        targetIndex--
    }

    ToolTip("没有可切换的窗口")
    SetTimer () => ToolTip(), -1000
}

; ============================================================
; CapsLock 热键映射,按一下为ESC,与其他键组合时为Ctrl
;
; g_capsHeld  : CapsLock 当前是否按住
; g_mouseUsed : 按住期间是否点过鼠标（CapsLock 与左 Ctrl 共用）
; ============================================================

; 兜底：按住修饰键期间用定时器轮询鼠标按钮状态。
; 不依赖鼠标热键、不依赖钩子，只要按键真的按下过就一定能捕捉到。
WatchMouse() {
    global g_mouseUsed
    if (GetKeyState("LButton", "P") || GetKeyState("RButton", "P")
        || GetKeyState("MButton", "P")
        || GetKeyState("XButton1", "P") || GetKeyState("XButton2", "P"))
        g_mouseUsed := true
}

*CapsLock::{
    global g_capsHeld, g_mouseUsed, g_capsRepeated
    ; 按住不放时键盘会自动重复，这个热键会被反复触发（每 30ms 一次）。
    ; 重复的那几次必须直接忽略，否则会把 g_mouseUsed 清掉、把 A_PriorKey
    ; 重置回 CapsLock，导致「点过鼠标/按过别的键」的判断全部失效。
    if (g_capsHeld) {
        g_capsRepeated := true      ; 出现过重复 = 按住超过系统重复延迟，不可能是轻敲
        return
    }
    g_capsHeld  := true
    g_capsRepeated := false
    g_mouseUsed := false
    SetTimer(WatchMouse, 15)
    SendLevel 1
    Send "{Blind}{LCtrl down}"
}

*CapsLock Up::{
    global g_capsHeld, g_mouseUsed, g_capsRepeated, g_injCtrlUpTick
    g_capsHeld := false
    SetTimer(WatchMouse, 0)
    g_injCtrlUpTick := A_TickCount       ; 记下这次注入 Ctrl up 的时间，供 LCtrl Up 忽略
    SendLevel 1
    Send "{Blind}{LCtrl up}"
    ; 只有「没用过、也没点过鼠标、A_PriorKey 仍是修饰键」的纯轻敲才补发 Esc。
    ; 按过其他键或触发过 Ctrl+J/K 时 repeated 已为 true，不会误发。
    if (!g_capsRepeated && !g_mouseUsed
        && (A_PriorKey = "CapsLock" || A_PriorKey = "LControl")) {
        Send "{Esc}"
    }
}

; 脚本退出/重载时确保 Ctrl 不会被卡住
OnExit(ReleaseCtrl)

ReleaseCtrl(*) {
    SendLevel 1
    Send "{Blind}{LCtrl up}"
}

; 设置CapsLock状态
SetCapsLockState("AlwaysOff")

; #d 像素检测常驻助手：脚本启动时就把 python+cv2 预热好，按 #d 时只走请求文件（~40ms）
ScPxSrvEnsure()

; ============================================================
; 左 Ctrl 双角色：轻敲 = Esc，与其他键组合 = 正常 Ctrl
;
; ~ 前缀表示【不拦截】，物理 Ctrl 原样放行，所以 Ctrl+C / Ctrl+V /
; Ctrl+Tab 这些组合完全走系统原生路径，不需要注入、不涉及 SendLevel。
; 松开时用 A_PriorKey 判断这段按住期间有没有按过别的键：
; 没按过 -> 是一次轻敲 -> 补发 Esc。
;
; 注意：A_PriorKey 对鼠标的跟踪并不可靠。所以 Ctrl / CapsLock 按住期间的
; 鼠标点击统一用 g_mouseUsed 标记，松开时不再转 Esc。
; ============================================================

; 按住期间的鼠标点击 -> 标记为「已使用」，松开时不再转 Esc。
; ~ 前缀不拦截点击，行为完全正常。
; 这里刻意【不加 #HotIf】：条件式热键在某些情况下不触发，改成无条件注册、
; 在函数内部判断，最可靠。
~*LButton::{
    global g_capsHeld, g_mouseUsed, g_scActive
    if (g_scActive)              ; 字母提示点击显示中点了鼠标 → 收起提示
        ScClose()
    if (g_capsHeld || GetKeyState("LCtrl", "P"))
        g_mouseUsed := true
}
~*RButton::{
    global g_capsHeld, g_mouseUsed, g_scActive
    if (g_scActive)
        ScClose()
    if (g_capsHeld || GetKeyState("LCtrl", "P"))
        g_mouseUsed := true
}
~*MButton::{
    global g_capsHeld, g_mouseUsed
    if (g_capsHeld || GetKeyState("LCtrl", "P"))
        g_mouseUsed := true
}

$~*LCtrl::{
    global g_mouseUsed, g_capsHeld, g_ctrlHeld, g_ctrlRepeated, g_injCtrlDownN, g_injCtrlUpN
    global g_ctrlPriorKey, g_ctrlDownTick
    ; SendArrowKey 注入的 Ctrl down：这不是一次新的按下，直接吃掉。
    ; 不拦的话它会把 g_ctrlRepeated 重置成 false、把 g_mouseUsed 清掉，
    ; 于是物理松开 Ctrl 时就被当成「轻敲」而补发 Esc。
    if (g_injCtrlDownN > 0) {
        ; 不能只信计数器（注入事件可能被 UIPI 挡掉而收不到，计数会残留）。
        ; 用物理状态分辨：物理 Ctrl 真的按着 -> 这是真实按下，清零后走正常流程；
        ; 物理 Ctrl 没按 -> 是 CapsLock 那种纯注入事件，吃掉。
        if (GetKeyState("LCtrl", "P")) {
            g_injCtrlDownN := 0
            g_injCtrlUpN := 0
        } else {
            g_injCtrlDownN -= 1
            return
        }
    }
    if (g_capsHeld)
        return
    ; 按住 Ctrl 时键盘会自动重复触发这个热键（每 30ms 一次）。
    ; 重复触发时：绝不能清掉 g_mouseUsed（否则「按住 Ctrl + 点击」的标记被抹掉），
    ; 并置 g_ctrlRepeated = true —— 出现过重复就说明这是「按住」，不可能是轻敲，
    ; 所以 Ctrl+C / Ctrl+V / Ctrl+Tab 等组合键只要按得稍久，松开时就不会误发 Esc。
    if (g_ctrlHeld) {
        g_ctrlRepeated := true
        return
    }
    g_ctrlHeld := true
    g_ctrlRepeated := false
    g_mouseUsed := false
    ; 记下「按下这一刻」的 A_PriorKey 和时刻，供松开时判断是不是纯轻敲。
    ; A_PriorKey 只在这之后按过别的键时才会变，所以「没变」= 期间没按别的键。
    g_ctrlPriorKey := A_PriorKey
    g_ctrlDownTick := A_TickCount
    SetTimer(WatchMouse, 15)
}

$~*LCtrl Up::{
    global g_mouseUsed, g_injCtrlUpTick, g_ctrlHeld, g_ctrlRepeated, g_injCtrlUpN
    global g_ctrlPriorKey, g_ctrlDownTick, g_capsHeld, g_injCtrlDownN, g_scActive
    ; SendArrowKey 注入的 Ctrl up：连 g_ctrlHeld 都不能清！
    ; 清了之后，紧接着注入的那个 Ctrl down 会被当成「一次全新的按下」，
    ; 把 g_ctrlRepeated 重置成 false —— 物理松开 Ctrl 时就误判成轻敲、补发 Esc。
    ; 按住 J 自动重复时，每按一次 J 都会注入一次 up，全部走这条分支。
    if (g_injCtrlUpN > 0) {
        ; 物理 Ctrl 还按着、或者 CapsLock 正按着 -> 这是注入的那次 up，吃掉。
        ; 物理 Ctrl 已经松开 -> 这是真实的松开，绝不能吃（吃了就漏发 Esc），
        ; 把可能残留的计数清零后按正常流程走。
        ; （注入的 up 即使落到这里也不会误发：SendArrowKey 已把 g_ctrlRepeated 置 true。）
        if (GetKeyState("LCtrl", "P") || g_capsHeld) {
            g_injCtrlUpN -= 1
            return
        }
        g_injCtrlUpN := 0
        g_injCtrlDownN := 0
    }
    g_ctrlHeld := false
    ; CapsLock 松开时注入的那次 Ctrl up 会异步触发到这里，靠时间戳忽略掉
    if (A_TickCount - g_injCtrlUpTick < 250)
        return
    SetTimer(WatchMouse, 0)
    ; 纯轻敲的三个条件：
    ;   ① 没用过（没有自动重复、没触发 Ctrl+J/K）
    ;   ② 没点过鼠标
    ;   ③ 这期间没按过别的键 —— 判据是 A_PriorKey 仍是按下那一刻的基线。
    ;      不能再写成 A_PriorKey = "LControl"：修饰键按下时 A_PriorKey 不会更新，
    ;      只有松开之后才变成 "LControl"，那样「上一次按的是普通键」时就永远不发 Esc。
    ; 另外加 500ms 上限：按住 Ctrl 想事情再松不算轻敲（正常轻敲都在 200ms 内）。
    if (!g_ctrlRepeated && !g_mouseUsed
        && (A_TickCount - g_ctrlDownTick <= 500)
        && (A_PriorKey = g_ctrlPriorKey || A_PriorKey = "LControl")) {
        if (g_scActive) {
            ; 字母提示层（Shortcat）显示中：Ctrl 轻敲 = Esc，直接收起（连高亮中的右键菜单一起关掉）。
            ; 不依赖 Send "{Esc}"：在 $~*LCtrl Up 热键线程里注入的 Esc 实测收不到自己的 InputHook（2026-12-30）。
            ScClose(true)
        } else {
            Send "{LCtrl up}{Esc}"
        }
    }
}



; 将窗口从视觉上移动到 x,y 并调整大小为 w,h
; 参数 winTitle 可以是任何 AHK 窗口定位字符串（如 "ahk_id 0x12345"、"ahk_class Notepad"、标题等）
MoveWindowVisually(x, y, w, h, winTitle) {
    ; 1. 获取窗口句柄
    hwnd := WinExist(winTitle)
    if !hwnd
        throw ValueError("找不到窗口: " . winTitle)

    ; 2. 获取当前窗口矩形（不含阴影/扩展边界）
    WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)

    ; 3. 尝试获取 DWM 扩展边界（包含阴影/圆角等），以计算四周的偏移量
    marginLeft := 0, marginTop := 0, marginRight := 0, marginBottom := 0
    rect := Buffer(16)                              ; RECT 结构（left, top, right, bottom）
    if DllCall("dwmapi.dll\DwmGetWindowAttribute"
        , "ptr", hwnd
        , "uint", 9                                ; DWMWA_EXTENDED_FRAME_BOUNDS
        , "ptr", rect
        , "uint", 16                               ; sizeof(RECT)
        , "int") = 0 {                             ; S_OK 成功
        extLeft   := NumGet(rect,  0, "int")
        extTop    := NumGet(rect,  4, "int")
        extRight  := NumGet(rect,  8, "int")
        extBottom := NumGet(rect, 12, "int")
        ; 计算视觉边界相对于窗口矩形的外延量
        marginLeft   := wx - extLeft
        marginTop    := wy - extTop
        marginRight  := extRight - (wx + ww)
        marginBottom := extBottom - (wy + wh)
    }
    ; 如果 DWM 调用失败（例如经典主题或无阴影），margin 保留 0，按窗口矩形直接处理

    ; 4. 计算为了达到目标视觉矩形，窗口矩形应设置的位置与大小
    newX := x + marginLeft
    newY := y + marginTop
    newW := w - marginLeft - marginRight
    newH := h - marginTop - marginBottom

    ; 防止负尺寸
    if (newW < 1)
        newW := 1
    if (newH < 1)
        newH := 1

    ; 5. 执行移动
    WinMove(newX, newY, newW, newH, "ahk_id " hwnd)
}

; ============================================================
; MuMu 模拟器：识别 / 结束整个进程家族
; MuMu(Nx) 主窗口进程为 MuMuNxMain.exe，另有 NxService、RemoteBackend、
; RemoteService、RemoteHealthd、NxDevice、CrashReporter 等。旧版 MuMu/Nemu
; 用 NemuPlayer.exe / Nemu.exe。按进程名统一匹配 MuMu / Nemu。
; ============================================================
IsMuMuProcess(name) {
    if !name
        return false
    lower := StrLower(name)
    return (InStr(lower, "mumu") || InStr(lower, "nemu"))
}

KillMuMuProcesses() {
    ; 1) 先结束用户态进程（主窗口立即消失）
    userNames := ["MuMuNxMain.exe", "MuMuNxDevice.exe", "MuMuNxService.exe"
        , "MuMuNxCrashReporter.exe", "MuMuManager.exe"
        , "NemuPlayer.exe", "Nemu.exe", "NemuService.exe", "NemuWebRender.exe"
        , "MuMuVMMHeadless.exe"]
    for name in userNames {
        try {
            if ProcessExist(name)
                ProcessClose(name)
        } catch {
            ; 进程可能刚好退出，忽略
        }
    }

    ; 2) 后台服务以 SYSTEM 运行、且被 SCM 托管（被杀会自动重启），普通权限碰不了：
    ;    MuMuRemoteService 是 Auto 服务（派生 RemoteBackend/RemoteHealthd/crashpad），
    ;    MuMuVMMSVC 是独立的 VBox 服务进程。必须先停服务再结束进程树。
    cmd := 'net stop MuMuRemoteService >nul 2>&1 & '
        . 'taskkill /F /T /IM MuMuVMMSVC.exe >nul 2>&1 & '
        . 'taskkill /F /T /IM MuMuRemoteService.exe >nul 2>&1 & '
        . 'taskkill /F /T /IM MuMuRemoteBackend.exe >nul 2>&1 & '
        . 'taskkill /F /T /IM MumuRemoteHealthd.exe >nul 2>&1'
    if A_IsAdmin {
        try RunWait(A_ComSpec ' /c ' cmd, , 'Hide')
    } else {
        ; 普通权限：弹一次 UAC 提权执行清理（不会等待，避免卡住热键）
        try Run('*RunAs ' A_ComSpec ' /c ' cmd, , 'Hide')
    }
}

; ============================================================
; WorkBuddy 结束进程
; 进程名是 WorkBuddyAI-app.exe（旧代码写的 WorkBuddyAI.exe 永远匹配不上）。
; Electron 多进程：主进程 + gpu/utility/renderer/crashpad 若干，还会派生
; node.exe / sandbox-cli.exe / sandbox-center.exe / betterleaks.exe / editor_sdk.exe。
; 另外 AHK v2 的 ProcessClose("名字") 一次只结束一个同名进程（实测 3 个 notepad
; 只死 1 个），所以要循环或直接用 taskkill /T 连进程树一起杀。
; ★ 2026-12-19：先走托盘菜单「退出 WorkBuddy」优雅退出（QuitWorkBuddyViaTray），
;   强杀 taskkill 只作兜底 —— 实测 /F 强杀后 WorkBuddy 2~5 秒会被重新拉起，
;   窗口关了托盘图标还在（用户看到「没能完全退出」）。
; ============================================================
KillWorkBuddyProcesses() {
    if QuitWorkBuddyViaTray()
        return
    Loop 3 {
        try RunWait(A_ComSpec ' /c taskkill /F /T /IM WorkBuddyAI-app.exe >nul 2>&1', , 'Hide')
        Sleep(150)
        if !ProcessExist("WorkBuddyAI-app.exe")
            break
    }
    ; ★ 兜底：crashpad-handler（命令行带 --type=crashpad-handler，映像名也是
    ;   WorkBuddyAI-app.exe）是主进程的子进程，但主进程被杀后 /T 有时带不走它，
    ;   会残留一个 crashpad-handler 让托盘图标还在。再按名字扫一遍（不带 /T）。
    if ProcessExist("WorkBuddyAI-app.exe")
        try RunWait(A_ComSpec ' /c taskkill /F /IM WorkBuddyAI-app.exe >nul 2>&1', , 'Hide')
}

; 通过托盘右键菜单「退出 WorkBuddy」让 WorkBuddy 优雅退出。全部退出返回 true。
; 原理（2026-12-19 实测，Electron 37）：
;   - 托盘图标挂在主进程的隐藏窗口 Electron_NotifyIconHostWindow 上；
;   - 回调消息是 WM_APP+1 (0x8001)，图标 id=3（Electron kBaseIconId=2 起，实测 3）；
;   - 向宿主窗口 PostMessage(0x8001, 3, WM_RBUTTONDOWN=0x0204) 等价于右键点了托盘图标
;     → 弹出托盘右键菜单（JS 异步构建，约 0.3~0.8s）；
;   - 菜单最后一项就是「退出 WorkBuddy」：发 End 选中最后一项，再 Enter 触发，
;     走的是 app.quit() 正常退出流程（isQuitting=true），不会再被拉起。
QuitWorkBuddyViaTray() {
    ; ★ 托盘宿主窗口是隐藏窗口：DetectHiddenWindows 必须开着才能 WinExist / PostMessage
    ;   （关了会报 "Target window not found. Specifically: ahk_id xxx"）
    oldDHW := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    host := WinExist("ahk_class Electron_NotifyIconHostWindow ahk_exe WorkBuddyAI-app.exe")
    if !host {
        DetectHiddenWindows(oldDHW)
        write("QuitWorkBuddyViaTray: 未找到 Electron_NotifyIconHostWindow")
        return false
    }
    menuHwnd := 0
    for iconId in [3, 2, 4, 5] {      ; 正常第一次就中；多试几个 id 防图标编号变化
        PostMessage(0x8001, iconId, 0x0204, , "ahk_id " host)
        Loop 15 {
            Sleep(100)
            menuHwnd := FindTrayMenuWindow()
            if menuHwnd
                break
        }
        if menuHwnd
            break
    }
    DetectHiddenWindows(oldDHW)
    if !menuHwnd {
        write("QuitWorkBuddyViaTray: 托盘菜单未弹出")
        return false
    }
    Sleep(100)
    Send("{End}")                     ; 最后一项 = 退出 WorkBuddy
    Sleep(80)
    Send("{Enter}")
    ; 等 WorkBuddy 全部退出（app.quit 清理一般 1~3s，最长 10s）
    Loop 80 {
        Sleep(100)
        if !ProcessExist("WorkBuddyAI-app.exe") {
            write("QuitWorkBuddyViaTray: 托盘退出成功")
            return true
        }
    }
    write("QuitWorkBuddyViaTray: 等了 8s 进程还在，转兜底强杀")
    return false
}

; 托盘菜单 = WorkBuddy 进程的一个可见窗口（class Chrome_WidgetWin_1、标题为空、非主窗口）
FindTrayMenuWindow() {
    try {
        for hwnd in WinGetList("ahk_exe WorkBuddyAI-app.exe") {
            if !DllCall("IsWindowVisible", "ptr", hwnd)
                continue
            if (WinGetClass("ahk_id " hwnd) = "Chrome_WidgetWin_1" && WinGetTitle("ahk_id " hwnd) = "")
                return hwnd
        }
    }
    return 0
}

; ============================================================
; 智能关闭窗口热键
; ============================================================
$^w:: {
    global g_lwinStartOpen, g_lwinHeld
    ; 开始菜单开着、左Win 被吞掉期间：Ctrl+W 顶替 #^w（$^w 已占用不能另挂 ^w）
    if (g_lwinStartOpen && g_lwinHeld) {
        WinCombo("^w")
        return
    }
    SmartClose()
}

; ============================================================
; 应用程序快速切换函数
; ============================================================

; 工具函数
RemoveToolTip() {
    ToolTip()
}

print(str) {
    static nextId := 1          ; 下一个要用的 ToolTip 编号 (1-20)
    static step := 0            ; 当前偏移步数，决定垂直位置

    ; 取一个编号，并循环 1~20
    id := nextId
    nextId := Mod(nextId, 20) + 1

    ; 计算 Y 坐标：从屏幕底部开始，每次向上偏移 30 像素
    x := 10
    y := A_ScreenHeight - 50 - step * 30
    ToolTip(str, x, y, id)      ; 在指定位置用独立编号显示

    ; 步数 +1，最多 20 级（与 20 个 ToolTip 对应），超出后回到底部
    step := Mod(step + 1, 20)

    ; 6 秒后移除这个编号的 ToolTip
    SetTimer(() => ToolTip(,,, id), -6000)
}

print_old(string) {
    ToolTip(string)
    SetTimer RemoveToolTip, -3000
}

write(message) {
    global log_Enabled, log_FilePath

    if !log_Enabled
        return

    ; 确保日志文件存在
    if !FileExist(log_FilePath)
        FileAppend "", log_FilePath, "UTF-8"

    ; 获取文件大小，失败时使用默认值 0
    fileSize := 0
    try {
        FileGetSize(&fileSize, log_FilePath)
    } catch {
        ; 忽略错误，保持 fileSize = 0
    }

    ; 写入新日志
    timestamp := FormatTime(, "yyyy-MM-dd HH:mm:ss.fff")
    fullMessage := "[" timestamp "] " message "`n"
    FileAppend(fullMessage, log_FilePath, "UTF-8")
}

; 检查进程是否存在
CheckProcessExist(exe) {
    return ProcessExist(exe)
}

; 浏览器相关函数
switchToChrome(activate := 1) {
    global ok_x, ok_y, ok_h

    SetTitleMatchMode("RegEx")
    if WinExist("guba_jiucai.*") {
        WinMinimize
    }

    SetTitleMatchMode(2)
    if WinExist("ahk_exe chrome.exe") {
        WinRestore
        chromeTitle := " - Google Chrome"
        WinMove(2652, ok_y, 796, ok_h+1, chromeTitle)
        chrome_hwnd := WinGetID(chromeTitle)
        if (activate) {
            WinActivate("ahk_id " chrome_hwnd)
        }
        WinSetAlwaysOnTop(true, "ahk_id " chrome_hwnd)
    } else {
        Run("chrome.exe")
    }

    if (hwnd := WinExist("实时新闻 ahk_exe python.exe")) {
        Style := WinGetStyle("ahk_id " hwnd)
        if (!(Style & 0x20000000)) {
            WinMove(784, 466, 1033, 499, "实时新闻 ahk_exe python.exe")
        }
    }
    if (activate) {
        ;从#f过来的不要再激活同花顺，否则如果在#f后再快速输入股票代码会导致只能输入部分字符串，例如dfcf只会成功输入cf，因为我输入df后就会被因同花顺主窗口被激活而导致键盘精灵失焦
        SetTitleMatchMode("RegEx")
        ths_hwnd := WinExist("同花顺\(.*\).* ahk_exe hexin.exe")               
        if (ths_hwnd) {
            WinActivate("ahk_id " ths_hwnd)
        }
    }

}

switchToUseChrome() {
    global ok_x, ok_y, ok_w, ok_h

    SetTitleMatchMode("RegEx")
    if WinExist("guba_jiucai.*") {
        WinMinimize
    }
    if WinExist(".*天狼50.*") {
        WinMinimize
    }

    if (hwnd := WinExist("实时新闻 ahk_exe python.exe")) {
        Style := WinGetStyle("ahk_id " hwnd)
        if (!(Style & 0x20000000)) {
            ;如果实时新闻窗口没有最小化则将该窗口移到右边
            moveRealnews()
        }
    }
    
    SetTitleMatchMode(2)
    if WinExist("ahk_exe chrome.exe") {
        WinRestore
        chromeTitle := " - Google Chrome"
        ;WinMove(ok_x, ok_y, ok_w, ok_h, chromeTitle)
        MoveWindowVisually(ok_x, ok_y, ok_w, ok_h, chromeTitle)
        
        chrome_hwnd := WinGetID(chromeTitle)
        WinActivate("ahk_id " chrome_hwnd)
        WinSetAlwaysOnTop(true, "ahk_id " chrome_hwnd)
    } else {
        Run("chrome.exe")
        ;Run('"C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe" --user-data-dir="D:\Program Files\chrome_user_data"')
    }




}

open_tbjl_bat() {
    Run("z:\tbjl.bat")
}

; ============================================================
; 微信主窗口定位与唤醒
; 覆盖三种状态：
;   1) 窗口可见（含被遮挡、最小化）
;   2) 被 Ctrl+W 关掉 / 隐藏到托盘 —— 进程还在，窗口句柄还在，只是 WS_VISIBLE 被去掉了
;   3) 窗口已被真正销毁 —— 再执行一次 Weixin.exe，靠单实例机制让已有实例把主窗口弹出来
; ============================================================

; 窗口是否真的“看得见”
IsHwndVisible(hwnd) {
    if !hwnd
        return false
    return DllCall("IsWindowVisible", "ptr", hwnd) != 0
}

; 是否被 DWM 隐形（IsWindowVisible 仍为真，但屏幕上看不到，常见于其他虚拟桌面）
IsHwndCloaked(hwnd) {
    static DWMWA_CLOAKED := 14
    cloaked := 0
    if (DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "uint", DWMWA_CLOAKED, "uint*", &cloaked, "uint", 4) = 0)
        return (cloaked != 0)
    return false
}

; 连隐藏窗口一起找微信主窗口：返回句柄，找不到返回 0
GetWeChatHiddenWindow() {
    global WeChatMainClass, WeChatTitles, MinWidth, MinHeight
    oldDHW := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    found := 0
    try {
        ; ① 按类名 + 标题（最准）：微信同时有主窗口「微信」和一个 176x199 的「Weixin」小窗口，
        ;    只按类名会抓错，必须用标题锁定
        for h in WinGetList("ahk_class " WeChatMainClass " ahk_exe Weixin.exe") {
            try t := WinGetTitle("ahk_id " h)
            catch
                continue
            for name in WeChatTitles {
                if (t = name) {
                    found := h
                    break 2
                }
            }
        }

        ; ①b 类名只有一个命中时兜底（标题被改过的情况）
        if !found {
            lst := WinGetList("ahk_class " WeChatMainClass " ahk_exe Weixin.exe")
            if (lst.Length = 1)
                found := lst[1]
        }

        ; ② 按标题兜底（类名随版本变化时），同名窗口取面积最大的那个
        ;    注意：微信还有 176x199 的 "Weixin" 小窗口，必须按面积取最大才拿到主窗口
        if !found {
            bestArea := 0
            for h in WinGetList("ahk_exe Weixin.exe") {
                try {
                    t := WinGetTitle("ahk_id " h)
                    WinGetPos(&px, &py, &pw, &ph, "ahk_id " h)
                } catch {
                    continue
                }
                isMatch := false
                for name in WeChatTitles {
                    if (t = name) {
                        isMatch := true
                        break
                    }
                }
                if (isMatch && pw * ph > bestArea) {
                    bestArea := pw * ph
                    found := h
                }
            }
        }

        ; ③ 最后兜底：Weixin.exe 里“当前不可见”的最大窗口（隐藏到托盘的主窗口）
        if !found {
            bestArea := 0
            for h in WinGetList("ahk_exe Weixin.exe") {
                if IsHwndVisible(h)
                    continue
                try {
                    if (WinGetExStyle("ahk_id " h) & 0x80)   ; WS_EX_TOOLWINDOW 的工具窗口跳过
                        continue
                    WinGetPos(&px, &py, &pw, &ph, "ahk_id " h)
                } catch {
                    continue
                }
                if (pw < MinWidth || ph < MinHeight)
                    continue
                if (pw * ph > bestArea) {
                    bestArea := pw * ph
                    found := h
                }
            }
        }
    }
    DetectHiddenWindows(oldDHW)
    return found
}

; ============================================================
; 微信托盘图标唤起（正解）
; 微信 Ctrl+W 后主窗口只是被隐藏，托盘图标仍在。Explorer 点击图标时会向图标窗口
; 发送微信自己 RegisterWindowMessage 注册的回调消息（wParam=uID，lParam=鼠标消息）。
; 我们自己发这条消息 = 让微信自己把窗口显示出来，微信内部状态与窗口状态一致，
; 唤出后再按 Ctrl+W 依然正常（强行 ShowWindow 会导致 Ctrl+W 失效）。
; 实测：lParam 必须是 WM_LBUTTONDBLCLK(0x203)，WM_LBUTTONUP(0x202) 无效。
; ============================================================

; AHK v2 没有内置 SendMessageTimeout，用 DllCall（带超时，避免 Explorer 卡住拖死脚本）
SendMsgTimeout(hwnd, msg, wParam, lParam, timeout := 1200) {
    res := 0
    DllCall("SendMessageTimeoutW", "ptr", hwnd, "uint", msg, "uptr", wParam, "ptr", lParam
          , "uint", 2, "uint", timeout, "uptr*", &res)
    return res
}

; 递归收集任务栏 / 溢出面板里的 ToolbarWindow32
CollectTrayToolbars(parent, arr, depth := 0) {
    if (depth > 8)
        return
    h := 0
    loop {
        h := DllCall("FindWindowExW", "ptr", parent, "ptr", h, "ptr", 0, "ptr", 0, "ptr")
        if !h
            break
        cls := ""
        try cls := WinGetClass("ahk_id " h)
        if (cls = "ToolbarWindow32")
            arr.Push(h)
        CollectTrayToolbars(h, arr, depth + 1)
    }
}

IsWeixinHwnd(h) {
    if !h
        return false
    try nm := WinGetProcessName("ahk_id " h)
    catch
        return false
    return (nm = "Weixin.exe")
}

; 微信的托盘图标消息窗口（类名 Qt51514WxTrayIconMessageWindowClass）
GetWeChatTrayWnd() {
    t := 0
    oldDHW := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try {
        for h in WinGetList("ahk_exe Weixin.exe") {
            try cls := WinGetClass("ahk_id " h)
            catch
                continue
            if InStr(cls, "WxTrayIcon")
                t := h
        }
    } finally {
        DetectHiddenWindows(oldDHW)
    }
    return t
}

; 从通知区域读出微信图标注册的 (hwnd, uID, uCallbackMessage)
; TRAYDATA 布局：hwnd(0) / uID(8) / uCallbackMessage(12)
; 返回 {hwnd, uID, msg}，找不到返回 0
ReadWeChatTrayInfo() {
    static TB_BUTTONCOUNT := 0x0418, TB_GETBUTTON := 0x0417
    roots := []
    for h in WinGetList("ahk_class Shell_TrayWnd")
        roots.Push(h)
    ov := DllCall("FindWindowW", "wstr", "NotifyIconOverflowWindow", "ptr", 0, "ptr")
    if ov
        roots.Push(ov)

    for root in roots {
        toolbars := []
        CollectTrayToolbars(root, toolbars)
        for tb in toolbars {
            pid := 0
            DllCall("GetWindowThreadProcessId", "ptr", tb, "uint*", &pid)
            if !pid
                continue
            cnt := SendMsgTimeout(tb, TB_BUTTONCOUNT, 0, 0)
            if (cnt <= 0)
                continue
            hProc := DllCall("OpenProcess", "uint", 0x1F0FFF, "int", 0, "uint", pid, "ptr")
            if !hProc
                continue
            addr := DllCall("VirtualAllocEx", "ptr", hProc, "ptr", 0, "uptr", 256, "uint", 0x3000, "uint", 0x04, "ptr")
            if !addr {
                DllCall("CloseHandle", "ptr", hProc)
                continue
            }
            result := 0
            try {
                loop cnt {
                    idx := A_Index - 1
                    SendMsgTimeout(tb, TB_GETBUTTON, idx, addr)
                    btn := Buffer(32, 0)
                    rd := 0
                    if !DllCall("ReadProcessMemory", "ptr", hProc, "ptr", addr, "ptr", btn, "uptr", 32, "uptr*", &rd)
                        continue
                    dwData := NumGet(btn, 16, "Ptr")      ; TBBUTTON.dwData -> TRAYDATA
                    if !dwData
                        continue
                    td := Buffer(64, 0)
                    rd2 := 0
                    if !DllCall("ReadProcessMemory", "ptr", hProc, "ptr", dwData, "ptr", td, "uptr", 64, "uptr*", &rd2)
                        continue
                    iconHwnd := NumGet(td, 0, "Ptr")
                    if IsWeixinHwnd(iconHwnd) {
                        result := {hwnd: iconHwnd, uID: NumGet(td, 8, "UInt"), msg: NumGet(td, 12, "UInt")}
                        break
                    }
                }
            } finally {
                DllCall("VirtualFreeEx", "ptr", hProc, "ptr", addr, "uptr", 0, "uint", 0x8000)
                DllCall("CloseHandle", "ptr", hProc)
            }
            if result
                return result
        }
    }
    return 0
}

; 模拟点击微信托盘图标，让微信自己显示主窗口。返回 true 表示已显示
WakeWeChatByTray() {
    global WeChatMainClass
    trayWnd := GetWeChatTrayWnd()
    info := ReadWeChatTrayInfo()
    if !info && !trayWnd
        return false
    if !info
        info := {hwnd: trayWnd, uID: 0, msg: 0x8385}   ; 读不到托盘数据时的兜底

    DllCall("PostMessageW", "ptr", info.hwnd, "uint", info.msg, "uptr", info.uID, "ptr", 0x0203)
    loop 25 {
        Sleep(100)
        hwnd := WinExist("ahk_class " WeChatMainClass " ahk_exe Weixin.exe")
        if (hwnd && IsHwndVisible(hwnd))
            return true
    }
    return false
}

; 把隐藏的微信主窗口“拉”出来（兜底手段，可能导致 Ctrl+W 失效）
; 注意：必须用 DllCall 的 ShowWindow，AHK 的 WinShow 对这类被应用隐藏的窗口不生效（实测无效）
; 返回 true 表示已成功显示并激活
ShowWeChatWindow(hwnd) {
    global ok_x, ok_y, ok_w, ok_h
    if !hwnd || !DllCall("IsWindow", "ptr", hwnd)
        return false

    ; cloaked 的窗口（例如停留在别的虚拟桌面）先 SW_HIDE 再 SW_SHOW 才会重新上屏
    if IsHwndCloaked(hwnd) {
        DllCall("ShowWindow", "ptr", hwnd, "int", 0)      ; SW_HIDE
        Sleep(30)
    }

    DllCall("ShowWindow", "ptr", hwnd, "int", 9)          ; SW_RESTORE（还原并显示）
    DllCall("ShowWindow", "ptr", hwnd, "int", 5)          ; SW_SHOW（确保 WS_VISIBLE 打开）
    ; SWP_NOSIZE(0x1)|SWP_NOMOVE(0x2)|SWP_NOACTIVATE(0x10)|SWP_SHOWWINDOW(0x40)
    DllCall("SetWindowPos", "ptr", hwnd, "ptr", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x53)
    Sleep(60)

    if !IsHwndVisible(hwnd)      ; 还是不可见，说明应用层把窗口又隐藏了
        return false

    oldDHW := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try {
        WinActivate("ahk_id " hwnd)
        WinMove(ok_x, ok_y, ok_w, ok_h, "ahk_id " hwnd)
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
    } finally {
        DetectHiddenWindows(oldDHW)
    }
    return true
}

switchToWechat() {
    global ok_x, ok_y, ok_w, ok_h, WeChatExePath, WeChatMainClass, WeChatRelaunchToRestore

    ; 进程没起来 -> 直接启动
    if (ProcessExist("Weixin.exe") = 0) {
        Run('"' WeChatExePath '"')
        return
    }

    ; ---- ① 正常：主窗口可见 ----
    hwnd := WinExist("ahk_class " WeChatMainClass " ahk_exe Weixin.exe")

    ; ---- ② 主窗口被隐藏（Ctrl+W 关掉 / 隐藏到托盘，进程与句柄都还在）----
    if !hwnd {
        hwnd := GetWeChatHiddenWindow()
        if hwnd {
            write("微信主窗口不可见（句柄 " Format("0x{:X}", hwnd) "），尝试点托盘图标唤出")
            if WakeWeChatByTray() {
                write("已通过托盘图标唤出微信主窗口")
                hwnd := WinExist("ahk_class " WeChatMainClass " ahk_exe Weixin.exe")
                if hwnd {
                    WinActivate("ahk_id " hwnd)
                    WinMove(ok_x, ok_y, ok_w, ok_h, "ahk_id " hwnd)
                    WinSetAlwaysOnTop(true, "ahk_id " hwnd)
                }
                return
            }
            write("托盘唤出失败，回退 ShowWindow（注意：之后 Ctrl+W 可能失效）")
            if ShowWeChatWindow(hwnd) {
                write("已通过 ShowWindow 恢复微信主窗口")
                return
            }
            write("ShowWindow 也无效，窗口可能已被销毁")
            hwnd := 0
        }
    }

    ; ---- ③ 主窗口已被销毁：再跑一次 Weixin.exe，靠单实例机制唤醒已有实例 ----
    if !hwnd {
        if !WeChatRelaunchToRestore {
            write("未找到微信主窗口，且已禁用重新拉起")
            return
        }
        write("未找到微信主窗口，重新拉起 Weixin.exe 唤醒已有实例")
        Run('"' WeChatExePath '"')
        loop 40 {
            Sleep(100)
            if (hwnd := WinExist("ahk_class " WeChatMainClass " ahk_exe Weixin.exe"))
                break
            if (hwnd := GetWeChatHiddenWindow())
                break
        }
        if !hwnd {
            write("重新拉起后仍未找到微信主窗口")
            return
        }
        if !IsHwndVisible(hwnd) {
            ShowWeChatWindow(hwnd)
            return
        }
    }

    ; ---- ④ 窗口可见：恢复最小化 / 被遮挡就提到前面，否则最小化 ----
    if (WinGetMinMax("ahk_id " hwnd) = -1) {
        WinRestore("ahk_id " hwnd)
        WinActivate("ahk_id " hwnd)
        WinMove(ok_x, ok_y, ok_w, ok_h, "ahk_id " hwnd)
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
        return
    }

    if IsWindowCovered("ahk_id " hwnd) {
        WinActivate("ahk_id " hwnd)
        ;WinMove(ok_x+8, ok_y, ok_w-16, ok_h, "ahk_id " hwnd)
        WinMove(ok_x, ok_y, ok_w, ok_h, "ahk_id " hwnd)
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
    } else {
        WinMinimize("ahk_id " hwnd)
    }
}

switchToryij() {
    global cmds_should_show_realnews
    ryij_path := "\\192.168.0.6\news\ryij.txt"
    
    SetTitleMatchMode(2)
    
    if WinExist("ryij.txt - 记事本") {
        targetWindowTitle := "ryij.txt - 记事本"
    } else if WinExist("ryij - 记事本") {
        targetWindowTitle := "ryij - 记事本"
    } else if WinExist("*ryij.txt - 记事本") {
        targetWindowTitle := "*ryij.txt - 记事本"
    } else if WinExist("*ryij - 记事本") {
        targetWindowTitle := "*ryij - 记事本"
    } else {
        Run(ryij_path)
        SetTitleMatchMode("RegEx")
        try {
            WinWait("ryij.*记事本",, 2)
        }
        
        if WinExist("ryij.txt - 记事本") {
            targetWindowTitle := "ryij.txt - 记事本"
        } else if WinExist("ryij - 记事本") {
            targetWindowTitle := "ryij - 记事本"
        }
    }
    
    if targetWindowTitle {
        WinActivate
        WinMove(2653, 0, 796, 478, targetWindowTitle)
        
        realnews_hwnd := WinGetID(targetWindowTitle)
        WinSetAlwaysOnTop(true, "ahk_id " realnews_hwnd)
    }
    
    cmds_should_show_realnews := "1"
}

openRiLi() {
    Run "https://www.baidu.com/s?wd=%E6%97%A5%E5%8E%86"   ; 请将网址替换为实际需要打开的链接
}

FastActivate(hwnd) {
    ; 2026-12-29: AHK 的 WinActivate 实测固定要 ~110ms（内部失败重试/AttachThreadInput 流程），
    ; 直接 SetForegroundWindow 只要 0~16ms。先直调，确认没抢到前台再退回 WinActivate 兜底。
    try DllCall("SetForegroundWindow", "Ptr", hwnd)
    if (DllCall("GetForegroundWindow", "Ptr") = hwnd)
        return
    WinActivate("ahk_id " hwnd)
}

switchToTHS() {
    THS_path := "D:\THS\hexin.exe"
    SetTitleMatchMode("RegEx")
    ; 切到同花顺时把 WorkBuddy 取消置顶，否则 Win+A 刚给它设的 TOPMOST 会让它一直盖在同花顺上面
    wb_hwnd := WinExist("WorkBuddy AI")
    if (wb_hwnd)
        try WinSetAlwaysOnTop(false, "ahk_id " wb_hwnd)
    
    ths_hwnd := WinExist("同花顺\(.*\).* ahk_exe hexin.exe")
    if (ths_hwnd) {
        ;2026-12-18:必须先按当前z序把"压在同花顺上面"的窗口处理掉,再WinActivate(ths_hwnd)。
        ;原来先WinActivate再GetBlockingWindows:WinActivate会把同花顺提到所有非置顶窗口之上,
        ;而GetBlockingWindows只统计"同花顺之上"的窗口(z序在目标窗口之后的直接break),
        ;结果原本压在同花顺上面的非置顶窗口(例如MuMu模拟器)会被漏掉,不会最小化。
        ;先算blockers并最小化,再把同花顺激活到最前,对所有窗口通用,不针对某个窗口写特例。
        if (WinGetMinMax("ahk_id " ths_hwnd) = -1)
            WinRestore("ahk_id " ths_hwnd)
        blockers := GetBlockingWindows(ths_hwnd)
        if (blockers.Length > 0) {
            for hwnd in blockers {
                if WinExist("ahk_id " hwnd) {
                    title := WinGetTitle("ahk_id " hwnd)
                    processName := WinGetProcessName("ahk_id " hwnd)
                    winClass := WinGetClass("ahk_id " hwnd)
                    ;if (processName != "hexin.exe" && (processName != "stockapp.exe" || InStr(title, "guba_jiucai_xueqiu")) && title != "quick_program.ahk") {
                    ;2026-11-17: 跳过 tl50 的键盘精灵(#32770, 标题空)。它是置顶窗口,一定压在同花顺上面,
                    ;以前会被下面 WinMinimize 掉;而最小化会让 tl50 的 DuiLib 布局塌掉(Edit 宽度变 0),
                    ;用户切回 tl50 后精灵只剩一条残条、敲字只出系统"叮",必须按 Esc 才能重建。这里直接不管它。
                    if (processName != "hexin.exe" && !(processName = "tl50v2.exe" && winClass = "#32770" && title = "") && (title != "陈小群" && title != "下单" && title != "排板" && title != "大单异动" && title != "实时新闻" && title != "涨停股" && title != "股票池" && title != "概念" && title != "风向标" && title != "个股新闻") && title != "quick_program.ahk") {
                        if (processName == "chrome.exe") {
                            Style := WinGetStyle("ahk_id " hwnd)
                            if (!(Style & 0x20000000)) {
                                ;switchToChrome之后会导致焦点移动到chrome上，如果再快速切换到hexin.exe后再快速输入股票代码会导致只能输入部分字符串，例如dfcf只会成功输入cf，所以这里不能激活chrome只能把它移个位置
                                switchToChrome(0)
                            }
                        } else {
                            WinMinimize("ahk_id " hwnd)
                        }

                    }
                }
            }
        }
        FastActivate(ths_hwnd)
        ;有时下面这行执行的时候同花顺会挂，所以加个try
        ;2026-12-29: 矩形已经是目标值就跳过 WinMove。WinMove 每次约 110ms(同花顺会重排/重绘),
        ;而脚本每次都把它摆到同一矩形,绝大多数时候是无用功,还偶尔拖慢切换。
        try {
            WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " ths_hwnd)
            if (wx != -7 || wy != 1 || ww != 1968 || wh != 1446)
                WinMove(-7, 1, 1968, 1446, "ahk_id " ths_hwnd)
        }
    } else {
        Run(THS_path)
    }

    SetTitleMatchMode(2)
    if WinExist("实时新闻") {
        hwnd := WinGetID("实时新闻")
        if (hwnd) {
            Style := WinGetStyle("ahk_id " hwnd)
            if (!(Style & 0x20000000)) {
                Style2 := WinGetStyle("涨停股")
                if (!(Style2 & 0x20000000)) {
                    WinMove(784, 466, 1033, 499, "ahk_id " hwnd)
                } else {
                    WinMinimize("ahk_id " hwnd)
                }
            }
        }
    }
}

tide() {
    dir := "Z:\"
    script := dir . "\tide.py"
    SetWorkingDir(dir)
    ; ★ 必须写死装了 pywin32/exp10it 的 C:\Python314\python.exe：PATH 里的 python 是 WorkBuddy 自带的 3.13，
    ;   没有 win32gui → tide.py 第 7 行 import 就报错退出，cmd 停在 traceback，看起来就像「没运行」。
    ;   ★ 且 python 路径不能加引号：cmd /k 的命令串以引号开头时会把首尾引号剥掉 → 命令解析失败
    ;   （要用带引号的路径得写成 cmd /k ""C:\...\python.exe" "script" && exit"）；这里路径无空格，直接不引。
    cmd := A_ComSpec " /k C:\Python314\python.exe " Chr(34) script Chr(34) " && exit"
    Run(cmd)
}

switchToZNZ() {
    znz_path := "C:\Compass\WavMain\WavMain.exe"

    SetTitleMatchMode("RegEx")

    if CheckProcessExist("WavMain.exe") = 0
        Run(znz_path)
    else {
        SetTitleMatchMode("RegEx")
        if WinExist("指南针全赢决策系统") {
            znz_hwnd := WinGetID("指南针全赢决策系统")
            WinActivate("ahk_id " znz_hwnd)
            WinSetAlwaysOnTop(true, "ahk_id " znz_hwnd)
        }
    }
}

; 通用：进程没跑就启动 path；在跑就切到它可见、有标题且面积最大的主窗口
SwitchOrRunApp(exe, path) {
    if !ProcessExist(exe) {
        Run(Chr(34) path Chr(34))
        return
    }
    best := 0, bestArea := -1
    for hwnd in WinGetList("ahk_exe " exe) {
        if !DllCall("IsWindowVisible", "Ptr", hwnd)
            continue
        try {
            if (WinGetTitle("ahk_id " hwnd) = "")
                continue
            WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
            area := ww * wh
            if (area > bestArea) {
                bestArea := area
                best := hwnd
            }
        }
    }
    if (!best) {
        Run(Chr(34) path Chr(34))
        return
    }
    if (WinGetMinMax("ahk_id " best) = -1)
        WinRestore("ahk_id " best)
    FastActivate(best)
}

switchToShortDrama() {
    SwitchOrRunApp("短剧播放器.exe", "D:\Program Files\guo-v1.2.27-windows-amd64\短剧播放器.exe")
}

switchToThunder() {
    SwitchOrRunApp("Thunder.exe", "D:\Program Files\Thunder Network\Thunder\Program\Thunder.exe")
}

; Win+E：打开资源管理器。
; 左Win 被吞掉期间（开始菜单开着 / #d 字母提示层显示中）物理 Win 没发给系统，原生 Win+E 不会触发，
; 由临时裸键 e → WinCombo("e") → 这里补上（正常状态下 Win+E 仍走系统原生，不经过这里）。
openExplorer() {
    Run("explorer.exe")
}

switchToTL50() {
    tl50_path := "D:\Program Files\tl50\tl50v2.exe"
    
    SetTitleMatchMode("RegEx")

    if CheckProcessExist("tl50v2.exe") = 0
        Run(tl50_path)
    else {
        SetTitleMatchMode("RegEx")
        if WinExist(".*天狼50.*") {
            WinActivate
            WinSetAlwaysOnTop(true, ".*天狼50.*")
        }
    }

    ; 切回 tl50 时顺带把 guba/xueqiu/jiucai 三个股吧窗口最小化,
    ; 避免它们被单独置顶后遮挡 tl50 (2026-12-26)
    SetTitleMatchMode(1)  ; 前缀匹配, 比 RegEx 快; 后面仍会切回 RegEx
    for title in ["guba", "xueqiu", "jiucai"] {
        try {
            if (hwnd := WinExist(title " ahk_exe python.exe"))
                WinMinimize("ahk_id " hwnd)
        }
    }
}

switchTorealnews() {
    global cmds_should_show_realnews

    SetTitleMatchMode(2)
    if WinExist("实时新闻") {
        hwnd := WinGetID("实时新闻")
        if (hwnd) {
            Style := WinGetStyle("ahk_id " hwnd)
            if (Style & 0x20000000) {
                cmds_should_show_realnews := "1"
            }

            if (cmds_should_show_realnews == "0") {
                WinMinimize("实时新闻 ahk_exe python.exe")
                WinMinimize("涨停股 ahk_exe python.exe")
                WinMinimize("股票池 ahk_exe python.exe")
                SetTitleMatchMode("RegEx")
                WinMinimize("大单.* ahk_exe python.exe")
                cmds_should_show_realnews := "1"
            } else if (cmds_should_show_realnews == "1") {
                WinRestore("实时新闻 ahk_exe python.exe")
                WinMove(784, 466, 1033, 499, "实时新闻 ahk_exe python.exe")
                WinRestore("涨停股 ahk_exe python.exe")
                WinRestore("股票池 ahk_exe python.exe")
                SetTitleMatchMode("RegEx")
                WinRestore("大单.* ahk_exe python.exe")
                cmds_should_show_realnews := "0"
            }
        }
    } else {
        HttpGetPump("http://192.168.1.7:3333/show_realtime_news_window")
    }
}

moveRealnews() {
    global ok_x, ok_y, ok_w, ok_h
    SetTitleMatchMode(2)
    if WinExist("实时新闻") {
        hwnd := WinGetID("实时新闻")
        if (hwnd) {
            Style := WinGetStyle("ahk_id " hwnd)
            if (Style & 0x20000000) {
                WinRestore("实时新闻")
            }

            realnewsTitle := "实时新闻"
            WinMove(2660, ok_y, 789, ok_h-2, realnewsTitle)
            realnews_hwnd := WinGetID(realnewsTitle)
            WinSetAlwaysOnTop(false, "ahk_id " realnews_hwnd)
            WinActivate("实时新闻")
            WinSetAlwaysOnTop(true, "ahk_id " realnews_hwnd)
        }
    }
}



switchToGBJC_old() {
    static guba_hwnd := 0, jiucai_hwnd := 0, xueqiu_hwnd := 0

    ; 更新句柄（仅在无效时重新查找）
    if !guba_hwnd || !WinExist("ahk_id " guba_hwnd)
        guba_hwnd := WinExist("guba ahk_exe python.exe")
    if !jiucai_hwnd || !WinExist("ahk_id " jiucai_hwnd)
        jiucai_hwnd := WinExist("jiucai ahk_exe python.exe")
    if !xueqiu_hwnd || !WinExist("ahk_id " xueqiu_hwnd)
        xueqiu_hwnd := WinExist("xueqiu ahk_exe python.exe")

    if jiucai_hwnd
        WinActivate("ahk_id " jiucai_hwnd)
    if xueqiu_hwnd
        WinActivate("ahk_id " xueqiu_hwnd)
    if guba_hwnd
        WinActivate("ahk_id " guba_hwnd)

    if guba_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " guba_hwnd)
    if jiucai_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " jiucai_hwnd)
    if xueqiu_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " xueqiu_hwnd)

    moveRealnews()
}

; 从 Z:\config.json 读取某个 stockapp 窗口保存的位置/大小（形如 "xueqiuWindow": [0, 7, 886, 1433]）
ReadStockappWindowPos(key) {
    try {
        txt := FileRead("Z:\config.json", "UTF-8")
        if RegExMatch(txt, '"' key '"\s*:\s*\[\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\]', &m)
            return [Integer(m[1]), Integer(m[2]), Integer(m[3]), Integer(m[4])]
    }
    return 0
}

; 恢复 guba/xueqiu/jiucai 中的一个窗口：
;   1) WinRestore 恢复最小化
;   2) 若窗口被缩成极小（实测开机后 xueqiu/jiucai 偶发变成 120x2 的退化状态：
;      pywebview 无边框窗口启动时 minimize 后 normal rect 变成 0,0,120,2，
;      这时 WinRestore 是空操作），就按 config.json 里保存的位置重新摆回去
;   返回窗口句柄（找不到为 0）
RestoreStockappWindow(title, cfgKey, oldHwnd := 0) {
    oldMode := A_TitleMatchMode
    SetTitleMatchMode(1)
    hwnd := (oldHwnd && WinExist("ahk_id " oldHwnd)) ? oldHwnd : WinExist(title " ahk_exe python.exe")
    SetTitleMatchMode(oldMode)
    if !hwnd
        return 0
    WinRestore("ahk_id " hwnd)
    WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
    if (ww < 300 || wh < 200) {
        if (pos := ReadStockappWindowPos(cfgKey))
            WinMove(pos[1], pos[2], pos[3], pos[4], "ahk_id " hwnd)
    }
    return hwnd
}

switchToGBJC() {
    static guba_hwnd := 0, jiucai_hwnd := 0, xueqiu_hwnd := 0

    jiucai_hwnd := RestoreStockappWindow("jiucai", "jiucaiWindow", jiucai_hwnd)
    xueqiu_hwnd := RestoreStockappWindow("xueqiu", "xueqiuWindow", xueqiu_hwnd)
    guba_hwnd   := RestoreStockappWindow("guba",   "gubaWindow",   guba_hwnd)

    if jiucai_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " jiucai_hwnd)
    if xueqiu_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " xueqiu_hwnd)
    if guba_hwnd
        WinSetAlwaysOnTop(1, "ahk_id " guba_hwnd)

    moveRealnews()
}

; 用法：IsWindowCoveredFast("记事本") 或 IsWindowCoveredFast("ahk_id " hWnd)
; 返回：true = 被遮挡，false = 完全可见
IsWindowCovered(WinTitle) {
    hWnd := WinExist(WinTitle)
    if !hWnd
        return true   ; 不存在视为遮挡

    ; 不可见或最小化 -> 遮挡
    if !DllCall("IsWindowVisible", "Ptr", hWnd) || (WinGetMinMax(hWnd) = -1)
        return true

    ; --- 获取目标窗口的屏幕矩形（使用原生 API 更快）---
    tRect := Buffer(16)   ; RECT: left, top, right, bottom (各 4 字节 Int)
    if !DllCall("GetWindowRect", "Ptr", hWnd, "Ptr", tRect, "Int")
        return true
    tLeft   := NumGet(tRect,  0, "Int")
    tTop    := NumGet(tRect,  4, "Int")
    tRight  := NumGet(tRect,  8, "Int")
    tBottom := NumGet(tRect, 12, "Int")
    ; 无效面积
    if (tRight <= tLeft || tBottom <= tTop)
        return true

    ; --- 从 Z 序向上遍历，检查所有可见的前置窗口 ---
    aRect := Buffer(16)   ; 复用缓冲区，每次覆盖即可
    hAbove := DllCall("GetWindow", "Ptr", hWnd, "UInt", 3, "Ptr")  ; GW_HWNDPREV = 3
    while hAbove {
        ; 只检查可见的窗口
        if DllCall("IsWindowVisible", "Ptr", hAbove) {
            DllCall("GetWindowRect", "Ptr", hAbove, "Ptr", aRect)
            aLeft   := NumGet(aRect,  0, "Int")
            aTop    := NumGet(aRect,  4, "Int")
            aRight  := NumGet(aRect,  8, "Int")
            aBottom := NumGet(aRect, 12, "Int")

            ; 如果有任何重叠，立即判定为被遮挡
            if (tLeft < aRight && tRight > aLeft && tTop < aBottom && tBottom > aTop)
                return true
        }
        ; 继续向上一级
        hAbove := DllCall("GetWindow", "Ptr", hAbove, "UInt", 3, "Ptr")
    }

    return false  ; 检查完所有上方窗口，没有遮挡
}

switchToXIADAN() {
    global ok_x, ok_y, ok_w, ok_h

    SetTitleMatchMode(2)
    if WinExist("网上股票交易系统5.0") {
        xiadan_hwnd := WinGetID("网上股票交易系统5.0")
        if (xiadan_hwnd) {
            Style := WinGetStyle("ahk_id " xiadan_hwnd)
            ;if ((Style & 0x20000000) or (!WinActive("ahk_id " xiadan_hwnd))) {
            if IsWindowCovered("ahk_id " xiadan_hwnd) {
                WinActivate("ahk_id " xiadan_hwnd)
                ;WinMove(ok_x, ok_y, ok_w, ok_h, "ahk_id " xiadan_hwnd)
                MoveWindowVisually(ok_x, ok_y, ok_w, ok_h, "ahk_id " xiadan_hwnd)
                WinSetAlwaysOnTop(true, "ahk_id " xiadan_hwnd)
            } else {
                WinMinimize("ahk_id " xiadan_hwnd)
            }
        }
    }
}

minimize_current_window() {
    try WinMinimize("A")
}



set_current_window_to_top() {
    global WindowPositionDict, ok_x, ok_y, ok_w, ok_h

    ; "A" 是"当前活动窗口"，每次引用都现场问系统要；窗口正在销毁/切换的那几毫秒
    ; GetForegroundWindow() 会返回 0，WinGetID("A") 就抛 Target window not found。
    ; 所以只解析一次：WinExist 拿不到返回 0（不抛异常）＋ 短暂重试几次。
    hwnd := 0
    loop 5 {
        hwnd := WinExist("A")
        if hwnd
            break
        Sleep(20)
    }
    if !hwnd
        return                      ; 真的没有前台窗口，安静退出，不弹错误框

    ; 后面一律用 hwnd，不再出现 "A"：中途活动窗口变了也不会作用到别的窗口
    if !WinExist("ahk_id " hwnd)
        return

    title := WinGetTitle("ahk_id " hwnd)
    if (SubStr(title, 1, 4)=="同花顺(") {
        TM_Record("#q 跳过同花顺主窗口: " TM_Describe(hwnd))
        return
    }

    curX := 0, curY := 0, curW := 0, curH := 0
    WinGetPos(&curX, &curY, &curW, &curH, "ahk_id " hwnd)
    isAtFixedPos := (curX == ok_x && curY == ok_y && curW == ok_w && curH == ok_h)
    ExStyle := WinGetExStyle("ahk_id " hwnd)

    if (isAtFixedPos && (ExStyle & 0x8)) {
        TM_Record("#q 还原位置分支(注意:不取消置顶): " TM_Describe(hwnd))
        if (WindowPositionDict.Has(hwnd)) {
            orig := WindowPositionDict[hwnd]
            WinMove(orig.x, orig.y, orig.w, orig.h, "ahk_id " hwnd)
            WindowPositionDict.Delete(hwnd)
        }
    } else {
        origX := 0, origY := 0, origW := 0, origH := 0
        WinGetPos(&origX, &origY, &origW, &origH, "ahk_id " hwnd)
        WindowPositionDict[hwnd] := {x: origX, y: origY, w: origW, h: origH}
        WinRestore("ahk_id " hwnd)
        MoveWindowVisually(ok_x, ok_y, ok_w, ok_h, "ahk_id " hwnd)
        TM_MarkSelf(hwnd, "#q set_current_window_to_top")
        WinSetAlwaysOnTop(true, "ahk_id " hwnd)
    }
}


set_fenxi_top() {
    hwnds := WinGetList("ahk_class #32770 ahk_exe hexin.exe")
    targetHwnd := 0
    for hwnd in hwnds {
        try {
            title := WinGetTitle("ahk_id " hwnd)
            if (title = "") {
                WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwnd)
                if (winW == 314 && winH == 116) {
                    targetHwnd := hwnd
                    break
                }
            }
        } catch {
            continue
        }
    }
    if (targetHwnd) {
        WinActivate("ahk_id " targetHwnd)
        WinSetAlwaysOnTop(1, "ahk_id " targetHwnd)
    }
}

ths_fenxi() {
    global win_ctrl_w_should_close_ths_fenxi_window
    if (win_ctrl_w_should_close_ths_fenxi_window == "0") {
        WinActivate("同花顺(")
        CoordMode("Mouse", "Window")
        Click(151, 14, 1)
        Click(197, 303, 1)
        CoordMode("Mouse", "Screen")
        Click(1023, 692, 1)
        win_ctrl_w_should_close_ths_fenxi_window := "1"

        ; 延迟50ms后置顶弹出的对话框（类名 #32770，进程 hexin.exe）
        SetTimer(set_fenxi_top, -50)

    } else {
        CoordMode("Mouse", "Screen")
        Click(1120, 668, 1)
        win_ctrl_w_should_close_ths_fenxi_window := "0"
    }
}

; 注意：Win+Ctrl+S 的「添加预警」已经不再用这个函数了 —— 那个对话框是零子窗口的
; 全自绘窗口，根本没有 EditWnd，这里必然返回 false。保留着是给别的地方备用。
GetControlUnderMousePos(&CtrlX?, &CtrlY?, &CtrlW?, &CtrlH?) {
    MouseGetPos(,, &WinID, &ControlClassNN)
    if (ControlClassNN = "EditWnd1" || ControlClassNN = "EditWnd") {
        ControlGetPos(&cX, &cY, &cW, &cH, ControlClassNN, "ahk_id " WinID)
        CtrlX := cX, CtrlY := cY, CtrlW := cW, CtrlH := cH
        return {x: cX, y: cY, width: cW, height: cH, control: ControlClassNN, winID: WinID}
    }
    return false
}

open_moniqi(retryCount := 0) {
    global ok_y, ok_h
    windowTitle := "MuMu安卓设备"
    noxPath := "D:\\Program Files\\Netease\\MuMu\\nx_main\\MuMuManager.exe"

    if WinExist(windowTitle) {
        WinActivate(windowTitle)
        WinMove(2656, ok_y, 786, ok_h + 1, windowTitle)
    } else {
        ; 启动模拟器
        Run(Format('"{}" control -v 0 launch', noxPath))
        Sleep(5000)
        Run(Format('"{}" control -v 0 app launch -pkg com.yzj.kaipanh', noxPath))

        ; 等待窗口出现
        if !WinWait(windowTitle,, 30) {
            ;MsgBox("等待窗口超时，请检查模拟器是否正常启动")
            return
        }
        WinActivate(windowTitle)

        Sleep(25000)

        ; 检查崩溃（窗口可能消失，且崩溃报告器出现）
        if !WinExist(windowTitle) && WinExist("MuMuNxCrashReporter ahk_exe MuMuNxCrashReporter.exe") {
            WinClose("MuMuNxCrashReporter ahk_exe MuMuNxCrashReporter.exe")
            Sleep(1000)
            if (retryCount < 3)
                return open_moniqi(retryCount + 1)
            else {
                MsgBox("模拟器多次崩溃，请手动检查")
                return
            }
        }

        if WinExist(windowTitle) {
            WinSetAlwaysOnTop(true, windowTitle)
            ;“行情”需要点2次，因为有时候会有弹窗，点第一次相当于关闭弹窗，点第二次才是真的点到了行情
            CoordMode("Mouse", "Window")
            ControlClick("x236 y1365", windowTitle)
            Sleep(1000)
            CoordMode("Mouse", "Window")
            ControlClick("x236 y1365", windowTitle)
            Sleep(1000)
            ControlClick("x349 y132", windowTitle)
            WinActivate(windowTitle)
            WinMove(2656, ok_y, 786, ok_h+1, windowTitle)
        }

    }
}

switch_ths_to_paiban() {
    HttpGetPump("http://192.168.1.7:7777/set_stock_code_to_ths?stock_code=.10&callback=lala")
    CreateOverlays()
}

switch_ths_to_fupan() {
    HttpGetPump("http://192.168.1.7:7777/set_stock_code_to_ths?stock_code=.11&callback=lala")
    DestroyOverlays()
    if WinExist("股票池") {
        Style := WinGetStyle("股票池")
        if (!(Style & 0x20000000)) {
            switchTorealnews()
        }
    }
}

; ============================================================================
;  Win+Ctrl+S「添加预警」：第 1 次打开对话框，第 2 次按一次就「勾选 + 确定」
; ============================================================================
; 对话框本身是**全自绘**的（UIA 没有 provider，pywinauto 直接 ElementNotFoundError），
; 但它里面的 8 个数值输入框是**真窗口**：class=EditWnd，parent 就是这个对话框。
; ⚠ 这些 EditWnd 是**懒创建**的 —— 没被点过就不存在，所以一开始 EnumChildWindows
;   返回 0，让人误判成"零子窗口"。点进任意一个输入框之后才会出现。
;   而且同一个时刻只存在被点中的那一个（y 和该行勾选框的上边框 y 完全重合，
;   实测 row2：EditWnd 相对 y=134，勾选框 top 也是 134）。
;
; 下面的坐标是在 470x466 的对话框上实测的（该窗口无边框，客户区 == 窗口区，
; ClientToScreen 偏移为 0，所以客户区坐标 == 窗口相对坐标）：
;   8 个勾选框：x 31..44（中心 37.5），每行高 14，行距 38
;               第 1 行 y 96..109，top 依次 96 134 172 210 248 286 324 362
;   确定按钮：  x 141..204，y 431..456（中心 172,443）
;
; 逻辑：取**当前有键盘焦点的那个输入框**（也就是闪烁光标所在的行）→ 点该行勾选框
;       → 点确定。找不到焦点输入框时，退回"按鼠标 y 找最近一行"。
;
; 为什么不读像素判断"有没有勾上"：这个屏是 3440x1440，实测 PixelGetColor 单次
; 要 38ms，读 80 个点就是 3 秒 —— 整个快捷键的"慢"全在这儿。改成记内存状态
; （g_alertRowDone），0 开销。

; 把「添加预警」激活并等它真的激活（这个窗口偶尔 WinActivate 一次不生效）
AlertDlgActivate() {
    hwnd := WinExist("添加预警")
    if !hwnd
        return 0
    if WinActive("ahk_id " hwnd)
        return hwnd
    try WinActivate("ahk_id " hwnd)
    if WinWaitActive("ahk_id " hwnd,, 1)
        return hwnd
    try WinActivate("ahk_id " hwnd)
    if WinWaitActive("ahk_id " hwnd,, 1)
        return hwnd
    return 0
}

; 按窗口相对坐标点一下（一律换算成屏幕坐标，不依赖 CoordMode("Mouse","Window")）
AlertDlgClick(relX, relY) {
    hwnd := WinExist("添加预警")
    if !hwnd
        return false
    WinGetPos(&wx, &wy, , , "ahk_id " hwnd)
    ; 默认的 SetDefaultMouseSpeed 是 2，光标会"滑"过去，肉眼看得见的慢；临时改成 0 瞬移
    oldSpeed := A_DefaultMouseSpeed
    SetDefaultMouseSpeed(0)
    Click(wx + relX, wy + relY, 1)
    SetDefaultMouseSpeed(oldSpeed)
    return true
}

; 把对话框内的 y 换算成行号 1..8（第 1 行勾选框 top=96，行距精确 38）
AlertDlgRowIdx(y, sy) {
    i := Round((y / sy - 96) / 38) + 1
    if (i < 1)
        i := 1
    if (i > 8)
        i := 8
    return i
}

; 行号 -> 该行勾选框上边框的 y（基准坐标，调用方再乘 sy）
AlertDlgRowTop(idx) {
    return 96 + 38 * (idx - 1)
}

; 取"光标所在的那个输入框"的行号；拿不到返回 0。
; 这些 EditWnd 是懒创建的真窗口，同一时刻只存在被点中的那一个，而且一失焦就销毁。
AlertDlgCaretRow(hwnd, wy, sy) {
    cn := ""
    try cn := ControlGetFocus("ahk_id " hwnd)
    if (cn = "")
        return 0
    ; ControlGetFocus 有时返回 ClassNN（"EditWnd1"），有时直接返回 HWND（纯数字），两种都认
    h := 0
    if IsInteger(cn)
        h := Integer(cn)
    else
        try h := ControlGetHwnd(cn, "ahk_id " hwnd)
    ; 只认 EditWnd；焦点在别的控件上就不算
    if (!h || WinGetClass("ahk_id " h) != "EditWnd")
        return 0
    WinGetPos(&cx, &cy, , , "ahk_id " h)
    return AlertDlgRowIdx(cy - wy, sy)
}

ths_xiadie_yujin_confirm() {
    global g_alertRowDone, g_alertRowTick
    ; 关键步骤：在系统看到按键组合前，先发送 Win 和 Ctrl 的抬起事件，避免触发系统自带的win+ctrl的快捷键（对应音频识别）。后来发现是微信的快捷键，在微信中设置取消这个快捷键即可。
    ;Send "{Blind}{LWin up}{RWin up}{LCtrl up}{RCtrl up}"

    CoordMode("Mouse", "Screen")

    ; ---------- 1) 还没有「添加预警」窗口：打开它 ----------
    if !WinExist("添加预警") {
        g_alertRowDone := 0          ; 新开的对话框，所有勾选框都是空的
        switchToTHS()
        Click(922, 65, "Right")
        Send("+t")
        WinWait("添加预警",, 2)
        if !WinExist("添加预警") {
            ToolTip("不存在添加预警窗口@111")
            SetTimer RemoveToolTip, -1000
            return false
        }
        if !AlertDlgActivate() {
            ToolTip("添加预警窗口激活失败@111")
            SetTimer RemoveToolTip, -1000
            return false
        }
        ; 顺手点一下第 2 行输入框，让窗口拿到焦点（沿用原来的默认落点）
        AlertDlgClick(182, 141)
        return true
    }

    ; ---------- 2) 窗口已经开着：勾选光标所在那一行，然后确定 ----------
    hwnd := WinExist("添加预警")
    if !hwnd
        return false
    if !AlertDlgActivate() {
        switchToTHS()
        if !AlertDlgActivate() {
            ToolTip("添加预警窗口激活失败@222")
            SetTimer RemoveToolTip, -1000
            return false
        }
    }

    WinGetPos(&wx, &wy, &ww, &wh, "添加预警")
    MouseGetPos(&msx, &msy)
    relX := msx - wx
    relY := msy - wy

    ; 窗口尺寸和量的时候不一样（换 DPI / 换版本）就等比缩放
    sx := ww / 470
    sy := wh / 466

    ; ---- 定位要勾哪一行 ----
    ; 优先看"光标所在的输入框"（正在编辑的那行）；找不到就用鼠标位置最近的一行。
    idx := AlertDlgCaretRow(hwnd, wy, sy)
    if (idx = 0) {
        if (relX < 0 || relY < 0 || relX > ww || relY > wh) {
            ToolTip("先点一下要设的那行输入框（让光标停在那行），再按 Win+Ctrl+S")
            SetTimer RemoveToolTip, -1500
            return false
        }
        idx := AlertDlgRowIdx(relY, sy)
    }
    cbTop := AlertDlgRowTop(idx)

    ; 上一次按的时候已经帮用户勾过同一行、而且窗口到现在还开着（说明"确定"没把窗口关掉）——
    ; 这种情况就不要再点勾选框了，否则会把勾取消掉。15 秒之外或行号不同都当作新的一次。
    alreadyDone := (g_alertRowDone = idx) && (A_TickCount - g_alertRowTick < 15000)

    if !alreadyDone {
        AlertDlgClick(Round(37.5 * sx), Round((cbTop + 6.5) * sy))
        g_alertRowDone := idx
        g_alertRowTick := A_TickCount
        Sleep(40)
    }
    AlertDlgClick(Round(172 * sx), Round(443 * sy))
    return true
}



SmartClose() {
    if !WinExist("A")      ; 检查是否有活动窗口
        return             ; 没有则直接退出，避免错误
    hwnd := WinGetID("A")
    processName := WinGetProcessName("A")
    winClass := WinGetClass("A")
    currentTitle := WinGetTitle("A")
    write("SmartClose: proc=" processName " class=" winClass " title=" currentTitle)

    browserProcesses := ["chrome.exe", "msedge.exe", "firefox.exe", "opera.exe", "vivaldi.exe"]
    for browser in browserProcesses {
        if (processName = browser) {
            Send("^w")
            return
        }
    }

    ; WorkBuddy：Ctrl+W 关不掉它的窗口，走托盘菜单「退出 WorkBuddy」优雅退出，
    ; 走不通再强杀（见 KillWorkBuddyProcesses / QuitWorkBuddyViaTray）
    ; 注意进程名是 WorkBuddyAI-app.exe，不是 WorkBuddyAI.exe
    if (processName = "WorkBuddyAI-app.exe") {
        KillWorkBuddyProcesses()
        return
    }

    ; MuMu 模拟器：Ctrl+W 直接结束整个 MuMu 进程家族（不再走 WinClose）
    if IsMuMuProcess(processName) {
        KillMuMuProcesses()
        return
    }

    if (winClass = "CabinetWClass") {
        ; 不能用 Send("!{F4}")：CapsLock 充当 Ctrl 时 Ctrl 仍被按住，
        ; 发出去的会变成 Ctrl+Alt+F4，资源管理器不响应。
        ; 改用窗口消息，绕开键盘状态。
        WinClose("ahk_id " hwnd)
    } else if (winClass = "ApplicationFrameWindow") {
        PostMessage(0x112, 0xF060, , , "A")
    } else if (processName = "hexin.exe" && currentTitle = "添加预警") {
        ControlClick("x450 y16", "ahk_id " hwnd)
    } else if (processName = "hexin.exe" && currentTitle = "预警结果") {
        ControlClick("x659 y16", "ahk_id " hwnd)
    } else {
        WinClose("ahk_id " hwnd)
        Sleep(300)
        if WinExist("ahk_id " hwnd) {
            WinKill("ahk_id " hwnd)
        }
    }
}

GetBlockingWindows(targetHwnd) {
    if !WinExist("ahk_id " targetHwnd)
        return ["目标窗口不存在"]

    WinGetPos(&tX, &tY, &tW, &tH, "ahk_id " targetHwnd)
    tState := WinGetMinMax("ahk_id " targetHwnd)
    if (tState = -1) || (tW = 0) || (tH = 0)
        return ["目标窗口已最小化或不可见"]

    blockingWindows := []
    winList := WinGetList()
    for currentHwnd in winList {
        if (currentHwnd = targetHwnd)
            break

        if !WinExist("ahk_id " currentHwnd)
            continue

        style := WinGetStyle("ahk_id " currentHwnd)
        exStyle := WinGetExStyle("ahk_id " currentHwnd)
        minMax := WinGetMinMax("ahk_id " currentHwnd)

        if (minMax = -1) || !(style & 0x10000000) || (exStyle & 0x80)
            continue

        WinGetPos(&cX, &cY, &cW, &cH, "ahk_id " currentHwnd)
        if (cW = 0) || (cH = 0)
            continue

        left   := Max(tX, cX)
        right  := Min(tX + tW, cX + cW)
        top    := Max(tY, cY)
        bottom := Min(tY + tH, cY + cH)

        if (left < right) && (top < bottom) {
            overlapArea := (right - left) * (bottom - top)
            if (overlapArea > 100)
                blockingWindows.Push(currentHwnd)
        }
    }

    return blockingWindows
}

CreateOverlays() {
    global overlays
    DestroyOverlays()          ; 先销毁旧的
    overlays := []
    
    ; 定义静态遮罩（无论排板窗口状态都创建的）
    staticDefs := [
        [0, 8, 128, 21, 255],       ; 顶部白条遮罩句柄@left
        [166, 8, 1598, 21, 255],    ; 顶部白条遮罩句柄@right
        [233, 778, 392, 23, 255],   ; 上翻 下翻 顶部 底部
        [234, 703, 390, 25, 255],   ; 查看完整报价
        [567, 803, 58, 190, 255],   ; 千档盘口红绿点
        [612, 681, 13, 20, 150],    ; 预警铃铛
        [459, 102, 165, 368, 90],   ; 逐笔成交明细买单卖单
        [1793, 402, 108, 21, 225],  ; 成交量下拉框背景
        [120, 1246, 110, 18, 225],  ; 涨速排名下拉框背景
        [1, 508, 44, 20, 225],      ; 自选股表单设置背景
        [1814, 57, 87, 19, 250]     ; 叠 窗 区 信息 的白字
    ]
    
    ; 条件遮罩 overlay1（根据排板窗口状态选择位置）
    hwnd := WinExist("排板 ahk_exe python.exe")
    if (hwnd && !DllCall("IsIconic", "ptr", hwnd)) {
        overlay1_def := [386, 995, 239, 31, 255]   ;短版短线精灵护罩
    } else {
        overlay1_def := [234, 995, 391, 31, 255]   ;长版短线精灵护罩
    }
    
    ; 合并所有遮罩定义（先加条件遮罩，再加静态遮罩）
    allDefs := [overlay1_def]
    allDefs.Push(staticDefs*)
    
    for def in allDefs {
        overlays.Push(CreateOverlay(def[1], def[2], def[3], def[4], def[5]))
    }
}

DestroyOverlays() {
    global overlays
    for gui in overlays {
        try gui.Destroy()
    }
    overlays := []
}

CreateOverlay(x, y, w, h, transparency) {
    myGui := Gui("+ToolWindow -Caption +AlwaysOnTop +E0x20")
    myGui.BackColor := "e8e3ce"
    myGui.Show("x" x " y" y " w" w " h" h " NA")
    hwnd := myGui.Hwnd
    WinSetTransparent(transparency, "ahk_id " hwnd)
    return myGui
}

minimize_some_windows() {
    DestroyOverlays()
    if WinExist("下单") {
        WinMinimize
    }
    if WinExist("排板") {
        WinMinimize
    }
    if WinExist("短线精灵") {
        WinMinimize
    }
    if WinExist("大单") {
        WinMinimize
    }
    if WinExist("实时新闻") {
        WinMinimize
    }
    if WinExist("陈小群") {
        WinMinimize
    }
    if WinExist("涨停股") {
        WinMinimize
    }
    if WinExist("股票池") {
        WinMinimize
    }
}

restore_current_window() {
    CurrentWindow := "A"
    WindowTitle := WinGetTitle(CurrentWindow)
    if (InStr(WindowTitle, "VLC media player") > 0) {
        WindowProcess := WinGetProcessName(CurrentWindow)
        if (WindowProcess = "vlc.exe") {
            SendInput("{Esc}")
            Sleep(100)
        }
    } else {
        WinRestore(CurrentWindow)
    }
}

current_window_is_fullscreen() {
    ScreenWidth := SysGet(0)
    ScreenHeight := SysGet(1)
    WinGetPos(&WinX, &WinY, &WinW, &WinH, "A")
    WinState := WinGetMinMax("A")

    Tolerance := 18
    XMatch := (Abs(WinX) <= Tolerance)
    YMatch := (Abs(WinY) <= Tolerance)
    WidthMatch := (Abs(WinW - ScreenWidth) <= Tolerance)
    HeightMatch := (Abs(WinH - ScreenHeight) <= Tolerance)
    IsFullScreen := XMatch && YMatch && WidthMatch && HeightMatch && (WinState != -1)
    return IsFullScreen
}

fullscreen_current_window_forcall() {
    WindowProcess := WinGetProcessName("A")
    if (WindowProcess = "vlc.exe") {
        WinActivate("A")
        Sleep(100)
        SendInput("!v")
        Sleep(100)
        SendInput("f")
    } else {
        WinMaximize("A")
    }
}

move_current_window_to_left() {
    restore_current_window()
    ;WinMove(-7, 1, 1968, 1446, "A")
    MoveWindowVisually(0, 8, 1954, 1446, "A")
}

move_current_window_to_right() {
    global ok_y, ok_h
    restore_current_window()
    WinMove(right_ok_x, ok_y, 795, ok_h+1, "A")
}

fullscreen_current_window() {
    if (current_window_is_fullscreen()) {
        restore_current_window()
    } else {
        fullscreen_current_window_forcall()
    }
}

check_to_kill_thunder() {
    ;需要在迅雷中设置悬浮球仅在下载时显示
    if !WinExist("悬浮球 ahk_exe Thunder.exe") {
        print("迅雷下载结束，现在结束迅雷相关进程")
        Run("z:\xthunder.py")
    }
}

; ============================================================
; 窗口事件监视器函数
; ============================================================

SetWinEventHook(eventMin, eventMax, hmod, lpfn, idProcess, idThread, dwFlags) {
    return DllCall("SetWinEventHook", "uint", eventMin, "uint", eventMax, "ptr", hmod
        , "ptr", lpfn, "uint", idProcess, "uint", idThread, "uint", dwFlags, "ptr")
}

UnhookWinEvent(hHook) {
    return DllCall("UnhookWinEvent", "ptr", hHook)
}

IsUsableWindowStrict(hwnd) {
    global MinWidth, MinHeight
    style := DllCall("GetWindowLongPtr", "ptr", hwnd, "int", -16, "ptr")
    if !(style & WS_VISIBLE) || (style & WS_CHILD)
        return false

    local rect := Buffer(16)
    if !DllCall("GetWindowRect", "ptr", hwnd, "ptr", rect.Ptr)
        return false
    width := NumGet(rect, 8, "int") - NumGet(rect, 0, "int")
    height := NumGet(rect, 12, "int") - NumGet(rect, 4, "int")
    return (width >= MinWidth && height >= MinHeight)
}

IsUsableWindowModerate(hwnd) {
    style := DllCall("GetWindowLongPtr", "ptr", hwnd, "int", -16, "ptr")
    if !(style & WS_VISIBLE) || (style & WS_CHILD)
        return false

    if DllCall("GetParent", "ptr", hwnd) != 0
        return false

    return true
}

CarefullySetTopMost(hwnd, title, retry := 0) {
    global HexinTopAllowed

    ; 注意，当前函数是不激活目标进程，只是对目标窗口设置置顶
    if !WinExist("ahk_id " hwnd)
        return false

    ; ★ 同花顺一律不置顶：按进程名一刀切，不再靠标题判断。
    ;   以前是按标题排除（空标题 / "同花顺(" 开头），必然漏 —— 窗口刚 SHOW 时应用还没
    ;   SetWindowText，标题可能是空串；标题也可能是别的样子。实测同花顺的 Menu(#32770)
    ;   窗口出现 15 毫秒就被置顶了，就是因为它的标题既不是空、也不以 "同花顺" 开头。
    ;   而标题判断一旦漏掉，全文没有任何地方会取消置顶 —— 一旦置顶就永久置顶。
    ;   例外看文件顶部的 HexinTopAllowed 白名单。
    ;   判据换成进程名后不需要再重读标题、也不需要 retry 延时重判了，窗口一出现就能定性。
    if (title = "")
        try title := WinGetTitle("ahk_id " hwnd)

    if (title = "短线精灵")
        return false
    ; 本脚本自绘的托盘菜单窗口：保持它原来的 z 序（覆盖层在它上面画字母，别把它重新置顶盖住覆盖层）
    if (title = "WmTrayMenu")
        return false

    procName := "", winClass := ""
    try {
        procName := WinGetProcessName("ahk_id " hwnd)
        winClass := WinGetClass("ahk_id " hwnd)
    }
    ; ★ 桌面/任务栏窗口一律不置顶（2026-12-22 10:47 日志抓到）：
    ;   Win+D 显示桌面时 WorkerW 会触发 SHOW 事件，被放行置顶后，再按 Win+D 恢复窗口时
    ;   系统会把恢复的窗口（同花顺主窗口、短线精灵等）也设成 topmost 来压过置顶的桌面。
    ; 系统菜单 #32768（尤其托盘图标右键菜单）本就在正确的系统 Z band，
    ; 强行 WinSetAlwaysOnTop 会在它弹出时卡住 WinEvent 回调所在的主线程
    if (winClass = "WorkerW" || winClass = "Progman" || winClass = "Shell_TrayWnd"
        || winClass = "#32768" || winClass = "SysShadow") {
        TM_Record("CarefullySetTopMost 跳过桌面/系统菜单/阴影窗口 [" winClass "] " procName)
        return false
    }

    if (procName = "hexin.exe" && !HexinTopAllowed.Has(winClass)) {
        TM_Record("CarefullySetTopMost 跳过 hexin.exe [" winClass "] " title)
        return false
    }

    try {
        TM_MarkSelf(hwnd, "CarefullySetTopMost")
        WinSetAlwaysOnTop(1, "ahk_id " hwnd)
        return true
    } catch Error as e {
        try {
            className := WinGetClass("ahk_id " hwnd)
        } catch {
            className := "获取失败"
        }
        try {
            procName := WinGetProcessName("ahk_id " hwnd)
        } catch {
            procName := "获取失败"
        }
        try {
            procId := WinGetPID("ahk_id " hwnd)
        } catch {
            procId := 0
        }
        write("无法设置置顶 - 句柄: " Format("0x{:X}", hwnd) 
            . ", 标题: " title 
            . ", 类名: " className 
            . ", 进程: " procName 
            . ", PID: " procId 
            . ", 错误: " e.Message)
        return false
    }
}

; 处理自动切换输入法：先判断要不要自动切换，如果需要则切换
HandleAutoIme_old(hwnd, procName) {
    if !WinExist("ahk_id " hwnd)
        return
    currentMode := GetImeModeEx(hwnd).mode
    targetMode := PorcessIMEDICT[procName]
    print(procName " 此前的输入法是： " currentMode)
    if (currentMode != targetMode) {
        print(procName " 切换输入法到 " targetMode)
        switchState()
    }
}
; 主切换函数（重试入口）
HandleAutoIme(hwnd, procName, retryCount := 3) {
    if !WinExist("ahk_id " hwnd)
        return
    currentMode := GetImeModeEx(hwnd).mode
    targetMode := PorcessIMEDICT[procName]
    if (currentMode = targetMode)
        return  ; 已处于目标模式，无需切换

    ; 执行切换
    ;print(procName " 切换输入法到 " targetMode)
    switchState()

    ; 若还有重试机会，则延迟 150ms 进行检查
    if (retryCount > 0)
        SetTimer(CheckAndRetryIme.Bind(hwnd, procName, retryCount - 1), -150)
}

; 延迟检查函数：若仍未成功，则进行下一次重试
CheckAndRetryIme(hwnd, procName, retriesLeft) {
    if !WinExist("ahk_id " hwnd)
        return
    currentMode := GetImeModeEx(hwnd).mode
    targetMode := PorcessIMEDICT[procName]
    if (currentMode = targetMode)
        return  ; 切换成功，不再重试

    ; 仍然不匹配，消耗一次重试机会
    ;print(procName " 输入法仍未切换，重试剩余 " retriesLeft " 次")
    HandleAutoIme(hwnd, procName, retriesLeft)
}

; ============================================================
; 同花顺主窗口置顶溯源（TopWatch）
;
; 为什么要有这个：hexin.exe 主窗口会被置顶，但脚本自己的置顶入口
; （CarefullySetTopMost / #q）都明确排除了它。要查清到底是谁置顶的，靠这里的监视：
;   · TM_Tick 每 100ms 读一次主窗口的 WS_EX_TOPMOST，0→1 / 1→0 的瞬间把现场写进日志：
;     当时前台窗口、鼠标下窗口、最近 20 条窗口事件、脚本自己最近一次置顶调用是否冲着它来。
;   · 脚本自己的两个通用置顶入口会先调 TM_MarkSelf，归因时直接区分「脚本自己」/「外部」。
;   · 日志在 d://WinHistory.log（每次启动/重载会被清空）。
; ============================================================
TM_Record(ev) {
    global TM_EVENTS, TM_EVENTS_MAX
    try {
        TM_EVENTS.Push({t: A_TickCount, ts: FormatTime(, "HH:mm:ss.fff"), ev: ev})
        if (TM_EVENTS.Length > TM_EVENTS_MAX)
            TM_EVENTS.RemoveAt(1)
    }
}

TM_MarkSelf(hwnd, src) {
    global TM_SELF_TICK, TM_SELF_HWND, TM_SELF_SRC
    TM_SELF_TICK := A_TickCount
    TM_SELF_HWND := hwnd
    TM_SELF_SRC := src
    TM_Record("脚本置顶调用[" src "] -> " TM_Describe(hwnd))
}

TM_Describe(hwnd) {
    if !hwnd
        return "(空句柄)"
    if !DllCall("IsWindow", "ptr", hwnd)
        return Format("0x{:X}(窗口已销毁)", hwnd)
    procName := "", winClass := "", winTitle := ""
    try procName := WinGetProcessName("ahk_id " hwnd)
    try winClass := WinGetClass("ahk_id " hwnd)
    try winTitle := WinGetTitle("ahk_id " hwnd)
    return Format("0x{:X}", hwnd) " " procName " [" winClass "] " winTitle
}

TM_FindMain() {
    ; 同花顺主窗口：进程 hexin.exe、可见、标题以「同花顺(」开头
    for h in WinGetList("ahk_exe hexin.exe") {
        try {
            if (SubStr(WinGetTitle("ahk_id " h), 1, 4) != "同花顺(")
                continue
            style := DllCall("GetWindowLongPtr", "ptr", h, "int", -16, "ptr")
            if (style & WS_VISIBLE)
                return h
        }
    }
    return 0
}

TM_TopState(hwnd) {
    exStyle := DllCall("GetWindowLongPtr", "ptr", hwnd, "int", -20, "ptr")
    return (exStyle & 0x8) ? 1 : 0
}

TM_Start() {
    global TM_WATCH_MS
    TM_Tick()
    SetTimer(TM_Tick, TM_WATCH_MS)
}

TM_Tick() {
    global TM_HWND, TM_LAST_TOP, TM_SELF_TICK, TM_SELF_HWND, TM_SELF_SRC, TM_EVENTS

    ; ---- 1) 定位/校验主窗口（缓存句柄，失效或标题不对就重找）----
    hwnd := TM_HWND
    if (hwnd && !DllCall("IsWindow", "ptr", hwnd))
        hwnd := 0
    if (hwnd) {
        try {
            if (SubStr(WinGetTitle("ahk_id " hwnd), 1, 4) != "同花顺(")
                hwnd := 0
        } catch {
            hwnd := 0
        }
    }
    if !hwnd {
        hwnd := TM_FindMain()
        if !hwnd
            return
        TM_HWND := hwnd
        TM_LAST_TOP := ""
        TM_Record("TopWatch 开始盯主窗口 " TM_Describe(hwnd))
    }

    ; ---- 2) 读 WS_EX_TOPMOST ----
    top := TM_TopState(hwnd)

    ; ---- 3) 第一次采样只记基线 ----
    if (TM_LAST_TOP = "") {
        TM_LAST_TOP := top
        TM_Record("TopWatch 基线: 主窗口 " Format("0x{:X}", hwnd) " WS_EX_TOPMOST=" top)
        write("[TopWatch] 开始监视同花顺主窗口 " Format("0x{:X}", hwnd)
            . " (" hwnd ") 当前 WS_EX_TOPMOST=" top "（" (top ? "已置顶" : "未置顶") "）")
        return
    }
    if (top = TM_LAST_TOP)
        return

    ; ---- 4) 状态变化：把现场整段写进日志 ----
    TM_LAST_TOP := top
    ts := FormatTime(, "yyyy-MM-dd HH:mm:ss.fff")

    if (top) {
        write("★★★★★ [TopWatch] " ts "  同花顺主窗口被置顶了（非置顶→置顶）  hwnd=" Format("0x{:X}", hwnd) " (" hwnd ")")
    } else {
        write("---- [TopWatch] " ts "  同花顺主窗口被取消置顶（置顶→非置顶）  hwnd=" Format("0x{:X}", hwnd) " (" hwnd ")")
    }

    ; 归因：是不是脚本自己 WinSetAlwaysOnTop 置顶的
    selfAge := A_TickCount - TM_SELF_TICK
    if (TM_SELF_TICK && selfAge <= 1500 && TM_SELF_HWND = hwnd) {
        write("  [归因] ★脚本自己置顶的：来源=" TM_SELF_SRC "，距今 " selfAge "ms")
    } else if (TM_SELF_TICK && selfAge <= 1500) {
        write("  [归因] 不是脚本直接对本窗口置顶：脚本最近一次置顶调用在 " selfAge "ms 前，来源=" TM_SELF_SRC
            . "，目标=" Format("0x{:X}", TM_SELF_HWND) "（不是主窗口）")
    } else {
        write("  [归因] 不是脚本 WinSetAlwaysOnTop 直接调的（脚本最近一次置顶调用："
            . (TM_SELF_TICK ? ("距今 " selfAge "ms，来源=" TM_SELF_SRC) : "本次运行还没有过") "）"
            . " → 外部程序（大概率同花顺自己）或脚本未知路径")
    }

    ; 当时的前台窗口 / 鼠标下窗口
    fg := DllCall("GetForegroundWindow", "ptr")
    write("  [现场] 前台窗口: " TM_Describe(fg))
    MouseGetPos(, , &mhwnd)
    if (mhwnd) {
        mroot := DllCall("GetAncestor", "ptr", mhwnd, "uint", 2, "ptr")
        write("  [现场] 鼠标下窗口: " TM_Describe(mroot ? mroot : mhwnd))
    }

    ; 最近窗口事件（倒序，最多 20 条）
    n := TM_EVENTS.Length
    write("  [现场] 最近窗口事件(共 " n " 条，倒序取最近 20 条):")
    i := n
    cnt := 0
    while (i >= 1 && cnt < 20) {
        e := TM_EVENTS[i]
        write("  [事件] [" e.ts "] " e.ev)
        i -= 1
        cnt += 1
    }
    write("  [现场] ── 置顶变化瞬间现场结束 ──")
    ; 注意：这里只记录日志，不做任何自动纠正（用户要求保留问题现场，便于排查是谁置顶的）
}

WinEventProc(hWinEventHook, event, hwnd, idObject, idChild, dwEventThread, dwmsEventTime) {
    global msgWindow, WM_USER_EVENT
    ;if (hwnd = 0 || idObject != 0)
    if (hwnd==0)
        return
    if (event == EVENT_OBJECT_SHOW) {
        if !IsUsableWindowStrict(hwnd)
            return
    } else {
        return
    }

    DllCall("PostMessage", "ptr", msgWindow, "uint", WM_USER_EVENT, "ptr", event, "ptr", hwnd)
}



ShellMessageHandler(wParam, lParam, msg, hwnd) {
    if (wParam = HSHELL_RUDEAPPACTIVATED) {
        if !IsUsableWindowModerate(lParam)
            return
        EventMessageHandler(HSHELL_RUDEAPPACTIVATED, lParam, msg, hwnd)
    }
}

EventMessageHandler(wParam, lParam, msg, hwnd) {
    global listview, history, ActivateProcesses
    event := wParam
    hwndTarget := lParam

    class := "", title := ""
    try class := WinGetClass("ahk_id " hwndTarget)
    try title := WinGetTitle("ahk_id " hwndTarget)

    if (event == HSHELL_RUDEAPPACTIVATED) {
        if (ignoreActivateTitles.Has(title)) {
            return
        }
        eventName := "ACTIVATED"

        try {
            procName := WinGetProcessName("ahk_id " hwndTarget)
        } catch {
            procName := ""
        }
        TM_Record("ACTIVATED " Format("0x{:X}", hwndTarget) " " procName " [" class "] " title)

        ; 如果窗口信息为空，可能还在初始化，延迟置顶
        if (title=="" && class=="" && procName=="") {
            SetTimer(() => CarefullySetTopMost(hwndTarget, title), -500)
        } else {
            CarefullySetTopMost(hwndTarget, title)
        }
        ScExplorerAutoHlSchedule(hwndTarget)

        if (history.Length >= 20)
            history.RemoveAt(1)
        history.Push(hwndTarget)

        ; 同花顺子窗口自动置顶
        if (procName=="hexin.exe" && SubStr(title, 1, 4)=="同花顺(") {
            try WinSetAlwaysOnTop(1, "所属板块 ahk_exe hexin.exe")
            try WinSetAlwaysOnTop(1, "添加预警 ahk_exe hexin.exe")
            try WinSetAlwaysOnTop(1, "大单棱镜 ahk_exe hexin.exe")
            try WinSetAlwaysOnTop(1, "预警结果 ahk_exe hexin.exe")
        }


        if PorcessIMEDICT.Has(procName) {
            ;这里要延时50ms后再进行HandleAutoIme处理，因为HandleAutoIme中的获取目标句柄当前输入法需要延时50ms才能准确获取，否则在窗口初始化的时候可能会获取到错误的值,例如win+r可复现
            SetTimer(HandleAutoIme.Bind(hwndTarget, procName), -50)
            ;HandleAutoIme(hwndTarget, procName)
        }

    } else if (event == EVENT_OBJECT_SHOW) {
        if (class == "SysShadow" || class = "WorkerW" || class = "Progman" || class = "Shell_TrayWnd" || ignoreShowTitles.Has(title)) {
            return
        }
    
        eventName := "SHOW"

        try {
            procName := WinGetProcessName("ahk_id " hwndTarget)
        } catch {
            procName := ""
        }

        ; TopWatch：只记 hexin 自己的窗口和有标题的窗口，跳过 tooltip/IME 之类的高频噪声
        if ((procName = "hexin.exe" || title != "")
            && class != "tooltips_class32" && class != "IME"
            && class != "MSCTFIME UI" && class != "CPPToolTip") {
            TM_Record("SHOW " Format("0x{:X}", hwndTarget) " " procName " [" class "] " title)
        }

        if ActivateProcesses.Has(procName) {
            WinActivate("ahk_id " hwndTarget)
        }
        CarefullySetTopMost(hwndTarget, title)
        ScExplorerAutoHlSchedule(hwndTarget)

        ; 迅雷下载完成检测
        if (title=="提示框" && procName=="Thunder.exe") {
            SetTimer(check_to_kill_thunder, -1000)
        } else if (procName=="hexin.exe" && class=="#32770") {
            try {
                WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwndTarget)
                if (winW==480 && winH==360) {
                    WinClose("ahk_id " hwndTarget)
                } else if (winW==280 && winH==180) {
                    ; 右下角弹窗新闻
                } else {
                    WinActivate("ahk_id " hwndTarget)
                    CarefullySetTopMost(hwndTarget, title)
                }
            } catch as err {
                write("错误消息：" err.Message "`n"
                . "所在函数/命令：" err.What "`n"
                . "额外信息：" (err.Extra ? err.Extra : "无") "`n"
                . "行号：" err.Line)
            }
        }


        if PorcessIMEDICT.Has(procName) {
            ;这里要延时50ms后再进行HandleAutoIme处理，因为HandleAutoIme中的获取目标句柄当前输入法需要延时50ms才能准确获取，否则在窗口初始化的时候可能会获取到错误的值,例如win+r可复现
            SetTimer(HandleAutoIme.Bind(hwndTarget, procName), -50)
            ;HandleAutoIme(hwndTarget, procName)
        }

    } else {
        eventName := "UNKNOWN"
    }

    if (listview)
        listview.Insert(1, , eventName, Format("0x{:X}", hwndTarget), class, title)
}



; ============================================================
; 蓝牙守护：锁屏防误触飞行模式（WTS 会话事件驱动，解锁零开销）
;
; 原理：
;   WTSRegisterSessionNotification 监听会话锁定/解锁事件。
;   锁屏 -> 启动 2 秒定时器，读 SystemRadioState；一旦飞行模式被打开
;          (值为 1)，调用内嵌的 PowerShell(WinRT) 把蓝牙开回来。
;   解锁 -> 停掉定时器，恢复零开销。
;
; 开蓝牙动作走 WinRT SetStateAsync(On) —— 实测锁屏会话下有效。
; PowerShell 源码以 UTF-16LE Base64 内嵌，运行时解码执行，无独立脚本文件。
; ============================================================


; 开蓝牙的 PowerShell 源码（UTF-16LE Base64）

BTSessionInit() {
    global BT_WTS_WND, BT_WM_WTSSESSION_CHANGE
    ; 用脚本主窗口接收 WTS 会话通知（NOTIFY_FOR_THIS_SESSION = 0）
    BT_WTS_WND := A_ScriptHwnd
    ok := DllCall("wtsapi32\WTSRegisterSessionNotification", "ptr", BT_WTS_WND, "uint", 0, "int")
    if (!ok) {
        write("BTGuard: WTSRegisterSessionNotification 失败")
        return
    }
    OnMessage(BT_WM_WTSSESSION_CHANGE, BTWtsMsg)
    write("BTGuard: WTS 会话通知已注册，等待锁屏事件")
}

BTSessionCleanup() {
    global BT_WTS_WND
    if (BT_WTS_WND)
        DllCall("wtsapi32\WTSUnRegisterSessionNotification", "ptr", BT_WTS_WND)
    SetTimer(BTGuardTick, 0)
}

BTWtsMsg(wParam, lParam, msg, hwnd) {
    global BT_WTS_SESSION_LOCK, BT_WTS_SESSION_UNLOCK
    if (wParam = BT_WTS_SESSION_LOCK) {
        ; 锁屏：启动检查定时器，并立即查一次
        SetTimer(BTGuardTick, 2000)
        BTGuardTick()
        write("BTGuard: 检测到锁屏，启动蓝牙守护")
    } else if (wParam = BT_WTS_SESSION_UNLOCK) {
        ; 解锁：停掉定时器，恢复零开销
        SetTimer(BTGuardTick, 0)
        write("BTGuard: 检测到解锁，守护停止")
    }
}

BTGuardTick() {
    global BT_REG_PATH, BT_FIX_PS_B64
    ; 读飞行模式状态：1 = 飞行模式开（AHK v2 的 RegRead 直接返回值）
    state := 0
    try {
        state := RegRead(BT_REG_PATH)
    } catch {
        write("BTGuard: RegRead 失败")
        return
    }
    if (state != 1)
        return
    ; 飞行模式被打开 -> 用 WinRT 把蓝牙开回来（隐藏窗口执行）
    psCmd := "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -EncodedCommand " BT_FIX_PS_B64
    try {
        Run(psCmd, , "Hide")
        write("BTGuard: 飞行模式开，已执行蓝牙恢复命令")
    } catch {
        write("BTGuard: Run 失败")
    }
    ; 停掉定时器：蓝牙已开回来，直到下次锁屏再启用
    SetTimer(BTGuardTick, 0)
}



; ============================================================
; 自绘托盘图标 + 右键菜单（2027-01-01，单脚本方案，不新增任何 AHK 文件）
;
; 为什么不用 AHK 默认托盘菜单：
;   脚本自己托盘图标的右键菜单是在本脚本主线程里「模态」弹出的（TrackPopupMenu），
;   菜单开着期间本脚本所有定时器 / InputHook / 热键派发全部停摆 → Sc 字母高亮引擎
;   根本没机会画标签。其它程序的托盘菜单由别的进程弹出，所以能正常高亮。
;
; 做法：
;   1) A_IconHidden 隐藏 AHK 自带的托盘图标；用 Shell_NotifyIconW 自己注册一个托盘
;      图标，回调消息发到脚本主窗口（OnMessage 接收，不阻塞主线程）；
;   2) 左键 / 右键（含 Sc 模拟的右键）图标 → 弹出自绘 Gui 菜单（非模态，脚本照常运转，
;      和系统右键菜单一样：Esc / 点别处 / 选中一项都会收起）；
;   3) 菜单窗口作为普通弹出菜单交给 Sc 引擎高亮：ScStartOneWindow 对 g_wmMenuHwnd 直接
;      按行几何构造 ScItem（gm = 命令名），不走 UIA（同进程对自己的 Gui 调 UIA 有卡死
;      风险）；输入字母 → ScInvokeElem 命中 gm → WmMenuPick 执行命令；
;      菜单弹出后由 WmMenuAutoHl 调 ScAutoHighlight 自动出字母（和系统菜单一致）。
; ============================================================

WmTrayInit() {
    global g_wmTrayMsg, g_wmTrayIcon, g_wmMenuOpenAt, g_wmMenuGui, g_wmMenuHwnd, g_wmMenuRows
    g_wmMenuOpenAt := 0
    g_wmMenuGui := ""
    g_wmMenuHwnd := 0
    g_wmMenuRows := []
    ; 隐藏 AHK 自带的托盘图标（它的右键菜单是模态的，弹出时本脚本停摆，字母高亮没法画）
    A_IconHidden := true
    g_wmTrayMsg := DllCall("RegisterWindowMessageW", "wstr", "WindowManagerTrayIconCallback", "uint")
    OnMessage(g_wmTrayMsg, WmTrayMsgHandler)
    OnMessage(0x0006, WmMenuActivateMsg)                 ; WM_ACTIVATE：菜单失焦自动收起
    OnMessage(DllCall("RegisterWindowMessageW", "wstr", "TaskbarCreated", "uint"), WmTrayTaskbarCreated)
    ; 图标用 AutoHotkey 自己的图标（和原来 AHK 托盘图标一致）
    g_wmTrayIcon := DllCall("shell32\ExtractIconW", "ptr", 0, "wstr", A_AhkPath, "int", 0, "ptr")
    if (g_wmTrayIcon = 0 || g_wmTrayIcon = 1)
        g_wmTrayIcon := DllCall("LoadIconW", "ptr", 0, "ptr", 32512, "ptr")   ; IDI_APPLICATION 兜底
    WmTrayAdd()
}

; NOTIFYICONDATAW（x64，976 字节）：cbSize@0 hWnd@8 uID@16 uFlags@20 uCallbackMessage@24 hIcon@32 szTip@40
WmTrayAdd() {
    global g_wmTrayAdded, g_wmTrayMsg, g_wmTrayIcon
    nid := Buffer(976, 0)
    NumPut("uint", 976, nid, 0)                ; cbSize
    NumPut("ptr", A_ScriptHwnd, nid, 8)        ; hWnd：回调消息发到脚本主窗口
    NumPut("uint", 1, nid, 16)                 ; uID
    NumPut("uint", 7, nid, 20)                 ; uFlags = NIF_MESSAGE(1) | NIF_ICON(2) | NIF_TIP(4)
    NumPut("uint", g_wmTrayMsg, nid, 24)       ; uCallbackMessage
    NumPut("ptr", g_wmTrayIcon, nid, 32)       ; hIcon
    StrPut("WindowManager.ahk", nid.Ptr + 40, 128, "UTF-16")   ; szTip（Sc 标签/测试按这个名字找图标）
    ok := DllCall("shell32\Shell_NotifyIconW", "uint", 0, "ptr", nid, "int")      ; NIM_ADD
    if !ok
        ok := DllCall("shell32\Shell_NotifyIconW", "uint", 1, "ptr", nid, "int")  ; NIM_MODIFY（已存在）
    g_wmTrayAdded := ok ? 1 : 0
    return ok
}

WmTrayRemove() {
    global g_wmTrayAdded
    if !g_wmTrayAdded
        return
    nid := Buffer(976, 0)
    NumPut("uint", 976, nid, 0)
    NumPut("ptr", A_ScriptHwnd, nid, 8)
    NumPut("uint", 1, nid, 16)
    DllCall("shell32\Shell_NotifyIconW", "uint", 2, "ptr", nid, "int")            ; NIM_DELETE
    g_wmTrayAdded := 0
}

; 资源管理器（任务栏）重启后 TaskbarCreated 广播 → 重新注册托盘图标
WmTrayTaskbarCreated(wParam, lParam, msg, hwnd) {
    global g_wmTrayAdded
    g_wmTrayAdded := 0
    WmTrayAdd()
}

; 托盘图标回调：lParam 是鼠标消息
WmTrayMsgHandler(wParam, lParam, msg, hwnd) {
    global g_wmMenuOpenAt
    ; 左键抬起 / 左键双击 / 右键抬起 / 键盘菜单键(WM_CONTEXTMENU)
    if (lParam = 0x0202 || lParam = 0x0203 || lParam = 0x0205 || lParam = 0x007B) {
        if (A_TickCount - g_wmMenuOpenAt < 300)    ; 一次点击常连发两条（RBUTTONUP + CONTEXTMENU）
            return
        WmMenuOpen()
    }
}

; 自己托盘图标的屏幕矩形（Shell_NotifyIconGetRect）；不在通知区域/不可见时返回 0
WmTrayIconRect() {
    global g_wmTrayAdded
    if !g_wmTrayAdded
        return 0
    ; NOTIFYICONIDENTIFIER（x64，40 字节）：cbSize@0 hWnd@8 uID@16 guidItem@20
    nid := Buffer(40, 0)
    NumPut("uint", 40, nid, 0)
    NumPut("ptr", A_ScriptHwnd, nid, 8)
    NumPut("uint", 1, nid, 16)
    rc := Buffer(16, 0)
    hr := DllCall("shell32\Shell_NotifyIconGetRect", "ptr", nid, "ptr", rc, "int")
    if (hr != 0)
        return 0
    return [NumGet(rc, 0, "int"), NumGet(rc, 4, "int"), NumGet(rc, 8, "int"), NumGet(rc, 12, "int")]
}

; 弹出菜单（左键/右键托盘图标都走这里）
WmMenuOpen() {
    global g_wmMenuGui, g_wmMenuHwnd, g_wmMenuRows, g_wmMenuOpenAt
    g_wmMenuOpenAt := A_TickCount
    if (g_wmMenuGui) {                     ; 已经开着 → 置前即可
        try WinActivate("ahk_id " g_wmMenuHwnd)
        return
    }
    g := Gui("+AlwaysOnTop -Caption +Border", "WmTrayMenu")
    g_wmMenuGui := g
    g_wmMenuHwnd := g.Hwnd
    g.BackColor := "FFFFFF"
    g.SetFont("s9", "Segoe UI")
    rows := []
    ; 项用 Text 控件画（白底、左对齐、无边框，像系统菜单；不像 Button 那样会被 Enter/空格 触发，
    ; 也不加 & 加速键，避免和 Sc 的字母输入打架）；点击事件照样触发 Click
    items := [["open", "Open"], ["help", "Help"], ["-", ""], ["spy", "Window Spy"]
        , ["reload", "Reload Script"], ["edit", "Edit Script"], ["-", ""]
        , ["suspend", (A_IsSuspended ? "✓ Suspend Hotkeys" : "Suspend Hotkeys")], ["exit", "Exit"]]
    y := 4
    for sp in items {
        cmd := sp[1], text := sp[2]
        if (cmd = "-") {
            g.Add("Text", "x0 y" y " w240 h1 BackgroundGray", "")
            y += 9
        } else {
            ; +0x200 = SS_CENTERIMAGE（文字垂直居中），+0x100 = SS_NOTIFY（可点、触发 Click 事件）
            ctrl := g.Add("Text", "x14 y" y " w226 h28 +0x200 +0x100", text)
            ctrl.OnEvent("Click", WmMenuClick.Bind(cmd))
            rows.Push({cmd: cmd, ctrl: ctrl, sx: 0, sy: 0, sw: 0, sh: 0})
            y += 28
        }
    }
    mh := y + 4
    g.OnEvent("Escape", WmMenuCancel)
    g.OnEvent("Close", WmMenuCancel)
    ; 位置：像系统托盘菜单一样贴着光标弹出（右下角托盘区 → 往左上方展开）
    pt := Buffer(8, 0)
    DllCall("GetCursorPos", "ptr", pt)
    cx := NumGet(pt, 0, "int"), cy := NumGet(pt, 4, "int")
    vx := SysGet(76), vy := SysGet(77), vw := SysGet(78), vh := SysGet(79)
    mx := cx - 240 - 6
    if (mx < vx + 4)
        mx := cx + 6
    if (mx + 240 > vx + vw - 4)
        mx := vx + vw - 240 - 4
    my := cy - mh + 10
    if (my < vy + 4)
        my := vy + 4
    if (my + mh > vy + vh - 4)
        my := vy + vh - mh - 4
    g.Show("x" mx " y" my " w240 h" mh)
    ; 记录每行在屏幕上的矩形（Sc 高亮用）：控件坐标相对 Gui 客户区，加上客户区屏幕原点
    gx := 0, gy := 0, gw := 0, gh := 0
    try WinGetClientPos(&gx, &gy, &gw, &gh, "ahk_id " g_wmMenuHwnd)
    for r in rows {
        px := 0, py := 0, pw := 0, ph := 0
        try r.ctrl.GetPos(&px, &py, &pw, &ph)
        r.sx := gx + px, r.sy := gy + py, r.sw := pw, r.sh := ph
    }
    g_wmMenuRows := rows
    g_wmMenuOpenAt := A_TickCount
    ; 自动字母高亮（和系统菜单一样：弹出来就标）
    SetTimer(WmMenuAutoHl, -160)
}

; 菜单弹出后自动字母高亮（ScAutoHighlight 自带去重：ScPick 路径的 ScRehighlightTick 同时发现也不会重复触发）
WmMenuAutoHl() {
    global g_wmMenuHwnd
    if (!g_wmMenuHwnd || !DllCall("IsWindowVisible", "ptr", g_wmMenuHwnd, "int"))
        return
    ScAutoHighlight(g_wmMenuHwnd)
}

; 菜单项点击（鼠标点）→ 同 Sc 输入字母选中
WmMenuClick(cmd, params*) {
    WmMenuPick(cmd)
}

; Esc / 关闭（菜单自己按 Esc，或 Alt+F4）
WmMenuCancel(params*) {
    global g_scActive, g_scTarget, g_scMenuHwnd, g_wmMenuHwnd
    if (g_wmMenuHwnd && g_scActive && (g_scTarget = g_wmMenuHwnd || g_scMenuHwnd = g_wmMenuHwnd))
        ScClose()                          ; ScClose 里会调 WmMenuClose 把菜单也收掉
    else
        WmMenuClose()
}

; WM_ACTIVATE：菜单失焦（点了别处）→ 收起菜单（连带收起正标着它的覆盖层）
WmMenuActivateMsg(wParam, lParam, msg, hwnd) {
    global g_wmMenuHwnd, g_wmMenuOpenAt
    if (!g_wmMenuHwnd || hwnd != g_wmMenuHwnd)
        return
    if ((wParam & 0xFFFF) = 0 && A_TickCount - g_wmMenuOpenAt >= 300)
        WmMenuCancel()
}

; 选中一项：先收覆盖层/菜单，再延后执行命令（不在 ScPick / Gui 事件回调里直接 Reload/ExitApp）
WmMenuPick(cmd) {
    global g_scActive, g_scTarget, g_scMenuHwnd, g_wmMenuHwnd
    if (g_wmMenuHwnd && g_scActive && (g_scTarget = g_wmMenuHwnd || g_scMenuHwnd = g_wmMenuHwnd))
        ScClose()
    else
        WmMenuClose()
    SetTimer(WmMenuDo.Bind(cmd), -60)
}

WmMenuClose() {
    global g_wmMenuGui, g_wmMenuHwnd, g_wmMenuRows
    g_wmMenuHwnd := 0
    g_wmMenuRows := []
    if (g_wmMenuGui) {
        g := g_wmMenuGui
        g_wmMenuGui := ""
        try g.Hide()
        SetTimer(WmMenuDestroy.Bind(g), -80)   ; 延后销毁：避免在菜单自己的事件回调里销毁自身
    }
}

WmMenuDestroy(g) {
    try g.Destroy()
}

WmMenuDo(cmd) {
    ahkDir := ""
    SplitPath(A_AhkPath, , &ahkDir)
    ahkRoot := RegExReplace(ahkDir, "\\[^\\]+$")      ; 解释器目录的上一级（AutoHotkey 安装根目录）
    switch cmd {
        case "open":
            try WinShow("ahk_id " A_ScriptHwnd)
            try WinActivate("ahk_id " A_ScriptHwnd)
        case "help":
            chm := ahkDir "\AutoHotkey.chm"
            if FileExist(chm)
                Run('"' chm '"')
            else
                Run("https://www.autohotkey.com/docs/v2/")
        case "spy":
            ; 真正的 Window Spy 脚本在安装根目录的 UX 子目录里（根目录的 WindowSpy.ahk 只是个启动器）
            spy := ahkRoot "\UX\WindowSpy.ahk"
            if !FileExist(spy)
                spy := ahkRoot "\WindowSpy.ahk"
            if FileExist(spy)
                Run('"' A_AhkPath '" "' spy '"')
        case "reload":
            Reload()
        case "edit":
            Run('notepad.exe "' A_ScriptFullPath '"')
        case "suspend":
            Suspend(-1)
        case "exit":
            ExitApp()
    }
}

; 自绘菜单的 ScItem 列表（顺序 = 菜单从上到下；gm = 命令名）
WmMenuItems() {
    global g_wmMenuRows
    out := []
    for r in g_wmMenuRows {
        if (r.sw <= 0 || r.sh <= 0)
            continue
        out.Push({elem: 0, ct: 0, l: r.sx, t: r.sy, r: r.sx + r.sw, b: r.sy + r.sh
            , cx: r.sx + r.sw // 2, cy: r.sy + r.sh // 2, label: "", nm: "", win: 0
            , tb: 0, thumb: 0, px: 0, mc: 0, gm: r.cmd})
    }
    return out
}

GuiClose(*) {
    ExitApp
}

ExitFunc(*) {
    global hookShow, WinEventProcCallback
    if (hookShow)
        UnhookWinEvent(hookShow)
    if (WinEventProcCallback)
        CallbackFree(WinEventProcCallback)
    WmTrayRemove()
    BTSessionCleanup()
}
