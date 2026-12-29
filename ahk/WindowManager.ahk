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

MarkWinCombo(fn) {
    global g_lwinCombo, g_lwinLongOpened, g_lwinStartOpen
    g_lwinCombo := true
    ; 左Win 按住超过 130ms 时定时器已经弹出了开始菜单/搜索面板；
    ; 若用户其实是慢按组合键（如按住 Win 稍久再按空格），先关掉面板并清标志，
    ; 否则目标窗口会被面板挡住、松手时还会再弹一次。
    if (g_lwinLongOpened || g_lwinStartOpen || IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))) {
        g_lwinLongOpened := false
        g_lwinStartOpen := false
        Loop 3 {
            if !IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
                break
            SendInput "{Esc}"
            Sleep 40
        }
    }
    fn.Call()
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
#g::MarkWinCombo(() => switchToChrome())
#^g::MarkWinCombo(() => switchToUseChrome())
#^e::MarkWinCombo(() => open_tbjl_bat())
#^d::MarkWinCombo(() => switchToShortDrama()) ; Win+Ctrl+D = 切到/打开 短剧播放器
#^x::MarkWinCombo(() => switchToThunder()) ; Win+Ctrl+X = 切到/打开 迅雷
#w::MarkWinCombo(() => switchToWechat())
#^b::MarkWinCombo(() => switchToryij())
#f::MarkWinCombo(() => RunAsync(switchToTHS, "ths")) ; 异步派发：热键线程立刻返回，不长时间占住钩子
#^r::MarkWinCombo(() => openRiLi())
#^f::MarkWinCombo(() => tide())
#a::MarkWinCombo(() => RunAsync(ActivateWorkBuddy)) ; Win+A = 切回 WorkBuddy（原 Win+Esc，2026-12-29 改）
#c::MarkWinCombo(() => switchToTL50())
#s::MarkWinCombo(() => switchTorealnews())
#^t::MarkWinCombo(() => moveRealnews())
#t::MarkWinCombo(() => switchToGBJC())
#x::MarkWinCombo(() => switchToXIADAN())
#z::MarkWinCombo(() => minimize_current_window())
#q::MarkWinCombo(() => set_current_window_to_top())
#^w::MarkWinCombo(() => ths_fenxi())
#Space::MarkWinCombo(() => switchToZNZ()) ; Win+空格 = 切到指南针（原 Win+A，2026-12-29 改）
#3::MarkWinCombo(() => open_moniqi())
#1::MarkWinCombo(() => RunAsync(switch_ths_to_paiban, "paiban"))
#2::MarkWinCombo(() => RunAsync(switch_ths_to_fupan, "fupan"))
#^s::MarkWinCombo(() => ths_xiadie_yujin_confirm())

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
    global g_winFPending, g_winFWindowMs, g_bareFTick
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
;     · 长按（按住到 130ms，期间没按别的键） = 自动弹出系统开始菜单（不切输入法）
;     · 开始菜单开着时单按       = 原生关闭开始菜单（不切输入法）
;     · 左Win + 其他键           = 普通 Win 组合键照常
;     · 左Win + D                = 弹 Listary 搜索框（吞掉 D，发 ^!j；不显示桌面）
;     · 左Win + F                = 切回同花顺 switchToTHS
;                                  （裸 f 后 60ms 内再按左 Win 也补救触发，仅左 Win）
;   右Win（物理 RWin）：
;     · 单按                     = 发 Esc（F13 抑制菜单 → RWin up → Esc）；长按无功能
;     · 右Win + 其他键           = 原生 Win 组合键照常
;     · 右Win + D                = 原生 显示桌面/恢复（#d 只在 g_lwinHeld 时生效，不拦截）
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
;     · 左Win + D                       = 弹 Listary（#d 里注入 LWin up 后发 ^!j）
;     · 左Win + F                       = 切回同花顺 switchToTHS
;     · 开始菜单开着时按左 Win          = 原生关闭开始菜单，不切输入法
;   另：Ctrl+Esc 原生也能打开开始菜单（不再用双击左 Win）。
;   ★ 注意：f→Win 补救的 $*LWin（#HotIf g_winFPending）吞掉按下时置 g_lwinSwallowed，
;     松开时直接放空。
; ============================================================

LWIN_TAP_MAX_MS := 130     ; 左Win 轻点（切输入法）最长按住时长；超过按「长按」处理：打开开始菜单
g_lwinDownTick := 0
g_lwinHeld := false        ; 物理左Win是否正按着（Win+D 热键条件用）
g_lwinListaryFired := false ; 本次左 Win 按住是否已通过 Win+D 弹出 Listary
g_lwinSwallowed := false   ; 本次左 Win 按下被 #HotIf g_winFPending 的 $*LWin 吞掉，松开放空
g_lwinStartOpen := false   ; 按下左Win时开始菜单是否已经开着
g_lwinLongOpened := false  ; 本次长按是否已经由 130ms 定时器自动弹出了开始菜单
g_lwinInjecting := false   ; 正在补发 LWin up 等按键：忽略自己注入触发的 $*LWin Up
g_lwinPriorAtDown := ""    ; 按下左Win前的 A_PriorKey（用于判断按住期间是否又按过别的键）
g_lwinCombo := false       ; 本次左Win按住期间触发过 Win 组合热键（长按定时器不弹菜单）

IsStartLikeWindow(h) {
    buf := Buffer(512, 0)
    DllCall("GetClassNameW", "Ptr", h, "Ptr", buf, "Int", 256)
    if (StrGet(buf, "UTF-16") != "Windows.UI.Core.CoreWindow")
        return false
    buf2 := Buffer(1024, 0)
    DllCall("GetWindowTextW", "Ptr", h, "Ptr", buf2, "Int", 512)
    ttl := StrGet(buf2, "UTF-16")
    return (ttl = "开始" || ttl = "搜索" || ttl = "Start" || ttl = "Search")
}

~*LWin:: {
    global g_lwinHeld, g_lwinDownTick, g_lwinSwallowed, g_lwinStartOpen, g_lwinLongOpened, g_lwinInjecting, g_lwinPriorAtDown, g_lwinCombo, LWIN_TAP_MAX_MS
    if (g_lwinSwallowed || g_lwinHeld || g_lwinInjecting)   ; 长按自动重复/自己注入：忽略
        return
    g_lwinHeld := true
    g_lwinDownTick := A_TickCount
    g_lwinPriorAtDown := A_PriorKey
    g_lwinLongOpened := false
    g_lwinCombo := false
    g_lwinStartOpen := IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
    if (g_lwinStartOpen)
        return                       ; 开始菜单开着：不注入 F13，原生 Win 点击会关闭菜单
    ; F13 是无绑定功能键：让系统认为按住 Win 期间按过别的键，松手不弹开始菜单
    SendInput "{Blind}{F13}"
    ; 按住到 130ms 还没松开（且期间没按别的键）就自动弹开始菜单，不用等松开
    SetTimer(OnLWinLongHold, -LWIN_TAP_MAX_MS)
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
    global g_lwinHeld, g_lwinLongOpened, g_lwinStartOpen, g_lwinListaryFired, g_lwinSwallowed, g_lwinPriorAtDown, g_lwinCombo
    if (!g_lwinHeld || g_lwinLongOpened || g_lwinStartOpen || g_lwinListaryFired || g_lwinSwallowed || g_lwinCombo)
        return
    ; 期间按过别的键 = 组合键，不弹开始菜单（按住中看 AsyncKeyState；已松开的看 A_PriorKey 是否变化）
    pk := A_PriorKey
    if (pk != "" && pk != "LWin" && pk != g_lwinPriorAtDown)
        return
    if AnyOtherKeyDown()
        return
    g_lwinLongOpened := true
    ; 用 UIA 直接 Invoke 任务栏「开始」按钮：全程不碰键盘状态，Win 逻辑按下状态不断，
    ; 慢按组合键时不存在「Win 被临时释放」的空窗期。
    uiaOk := OpenStartMenuViaUIA()
    if uiaOk {
        ; UIA Invoke 是跨进程调用，菜单异步弹出：等它真正到前台再返回，
        ; 这样期间按下的组合键热键（排队等主线程）之后能看到菜单已开并关掉它；
        ; 若组合键已经抢在前面执行完（g_lwinCombo），这里把刚弹出的菜单关掉，别盖住目标窗口。
        Loop 12 {
            if IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
                break
            Sleep 15
        }
        if (g_lwinCombo) {
            if IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
                SendInput "{Esc}"
        }
        return
    }
    ; 兜底（UIA 失败时）：物理 Win 还按着，先补 LWin up 释放，再发 Ctrl+Esc 打开开始菜单（否则是 Win+Ctrl+Esc 无效）
    g_lwinInjecting := true
    SendInput "{Blind}{LWin up}{Ctrl down}{Esc down}{Esc up}{Ctrl up}"
    g_lwinInjecting := false
    ; 菜单弹出后恢复 AHK 逻辑 Win 按下状态：否则慢按 Win+空格 时 #Space 热键不触发，空格会被输入到搜索框。
    ; 用定时器而不是 Sleep：避免这期间物理松手被 g_lwinInjecting 吞掉导致状态卡住。
    SetTimer(OnLWinLongHoldRestore, -30)
}

; 通过 UIA 调用任务栏「开始」按钮的 Invoke 打开开始菜单/搜索面板。
; ★ 不注入任何键盘事件：系统和 AHK 的 Win 状态全程保持按下，不会出现临时释放 Win 的空窗期
;   （空窗期里按组合键：字母会被输入到搜索框，或 Win+F 掉成系统原生反馈中心）。
OpenStartMenuViaUIA() {
    pTray := 0, pCond := 0, pElem := 0, pPat := 0, bstr := 0
    try {
        pUIA := SkUIACreate()
        if !pUIA
            return false
        trayHwnd := DllCall("FindWindowW", "wstr", "Shell_TrayWnd", "ptr", 0, "ptr")
        if !trayHwnd
            return false
        ; IUIAutomation::ElementFromHandle（vtable 6）
        hr6 := DllCall(SkVtbl(pUIA, 6), "ptr", pUIA, "ptr", trayHwnd, "ptr*", &pTray, "int")
        if (hr6 != 0 || !pTray)
            return false
        bstr := DllCall("oleaut32\SysAllocString", "wstr", "Start", "ptr")
        v := Buffer(24, 0)
        NumPut("ushort", 8, v, 0)        ; VT_BSTR
        NumPut("ptr", bstr, v, 8)
        ; IUIAutomation::CreatePropertyCondition（vtable 23），UIA_ClassNamePropertyId = 30012
        hrCond := DllCall(SkVtbl(pUIA, 23), "ptr", pUIA, "int", 30012, "ptr", v, "ptr*", &pCond, "int")
        if (hrCond != 0 || !pCond)
            return false
        ; IUIAutomationElement::FindFirst（vtable 5），TreeScope_Descendants = 4
        hr5 := DllCall(SkVtbl(pTray, 5), "ptr", pTray, "int", 4, "ptr", pCond, "ptr*", &pElem, "int")
        if (hr5 != 0 || !pElem)
            return false
        ; IUIAutomationElement::GetCurrentPattern（vtable 16），UIA_InvokePatternId = 10000
        hr16 := DllCall(SkVtbl(pElem, 16), "ptr", pElem, "int", 10000, "ptr*", &pPat, "int")
        if (hr16 != 0 || !pPat)
            return false
        ; IUIAutomationInvokePattern::Invoke（vtable 3）
        hr := DllCall(SkVtbl(pPat, 3), "ptr", pPat, "int")
        return (hr = 0)
    } catch {
        return false
    } finally {
        if pPat
            DllCall(SkVtbl(pPat, 2), "ptr", pPat, "int")
        if pElem
            DllCall(SkVtbl(pElem, 2), "ptr", pElem, "int")
        if pCond
            DllCall(SkVtbl(pCond, 2), "ptr", pCond, "int")
        if pTray
            DllCall(SkVtbl(pTray, 2), "ptr", pTray, "int")
        if bstr
            DllCall("oleaut32\SysFreeString", "ptr", bstr)
    }
}

OnLWinLongHoldRestore() {
    global g_lwinHeld, g_lwinLongOpened
    if (!g_lwinHeld || !g_lwinLongOpened)
        return          ; 期间已经松手或触发了组合键
    ; 末尾补 F13：让系统认为这轮 Win 按下期间按过别的键，松手时不会把已弹出的开始菜单当成 Win 点击切掉。
    SendInput "{Blind}{LWin down}{F13}"
}

$*LWin Up:: {
    global g_lwinDownTick, g_lwinHeld, g_lwinListaryFired, g_lwinSwallowed, g_lwinStartOpen, g_lwinLongOpened, g_lwinInjecting, LWIN_TAP_MAX_MS
    if (g_lwinInjecting)
        return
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
        ; 长按自动重复的 Win 按下可能让系统在松手时把菜单又切回去；稍等确认菜单还在，不在就补开
        Sleep 60
        if !IsStartLikeWindow(DllCall("GetForegroundWindow", "Ptr"))
            SendInput "{Ctrl down}{Esc down}{Esc up}{Ctrl up}"
        return
    }
    g_lwinHeld := false
    startOpen := g_lwinStartOpen
    g_lwinStartOpen := false
    if (startOpen)
        return
    dur := A_TickCount - g_lwinDownTick
    if (dur < 0 || dur > 3000)
        dur := 0
    ; 期间没按过别的键且是轻点：补发 LShift 轻敲切换中英文输入法
    if (A_PriorKey = "LWin" && dur <= LWIN_TAP_MAX_MS) {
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
;   · 2026-12-22：删掉「长按 >150ms 弹 Listary」——Listary 改由「左 Win+D」呼出（见下方）。
;     右 Win+D 不拦截，交给系统原生「显示桌面」。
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
    global g_rwinStartOpenAtDown, g_rwinHeld, g_rwinInjecting, g_rwinPriorKey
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
    SendInput "{Esc}"
    g_rwinInjecting := false
}


; ============================================================
; 左Alt：2026-12-23 起本脚本不再拦截，恢复系统原生行为（Alt+Tab / Alt+F4 / Alt+1/2/3 等组合键照常）。
;   · 原「单按左 Alt 弹开始菜单」已删除（含 tl50 系统菜单模式取消 LAltCancelTl50Menu 和兜底重试 LAltRetryStartMenu）：
;     无菜单栏窗口(tl50 / xiadan 等)按 Alt 会进入系统菜单模式吃掉注入的 Win 点击，要逐个程序特殊处理太麻烦。
;   · 开始菜单用系统原生 Ctrl+Esc。
; ============================================================


; ============================================================
; 左Win+D = 弹 Listary 搜索框（2026-12-22，替代原「右Win 长按弹 Listary」）
;   · 用 #HotIf GetKeyState("LWin","P") 限定：只有【左 Win 物理按着】时 #d 热键才生效。
;     ★ 必须用 #d（Win+D 组合热键），不能用裸 d：脚本注入了 {Blind}{LWin down}，
;       AHK 逻辑上 Win 是按着的，裸 d 要求无修饰键、根本不触发（2026-12-22 踩过）。
;     #d 触发时吞掉 D（不传给系统），原生 Win+D「显示桌面」在左 Win 期间不会触发。
;   · 右 Win 按着时 #HotIf 条件为假 -> #d 不生效，D 正常传给系统 -> 右 Win+D 保持原生「显示桌面」。
;   · 流程：注入 LWin up（松开 Win，让 Listary 能收到 ^!j）-> 发 ^!j 弹出
;     -> 置 g_lwinListaryFired，$*LWin Up 里直接返回不补发 LShift。
;   · ★ 不要加「前台是 Listary 就先 Esc」的预处理：实测手动 Ctrl+Alt+J 每次都能弹，
;     那段多余 Esc 反而导致「按 Esc 关掉后 Win+D 不弹」（关掉后 Listary 隐藏窗口仍在前台，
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
#d:: {
    global g_lwinHeld, g_lwinListaryFired, g_lwinCombo
    ; 必须是左 Win 按住（右 Win+D 不拦截，交给系统原生显示桌面）
    if (!g_lwinHeld)
        return
    g_lwinCombo := true
    g_lwinListaryFired := true
    ; 松开 Win（让 Listary 收到 ^!j）；按下时已补过 F13，松手不会弹开始菜单
    SendInput "{Blind}{LWin up}"
    Sleep 50
    SendInput LISTARY_HOTKEY
    Sleep 200
    ; 主动复位，避免依赖物理松手事件（物理松手时 $*LWin Up 会因 g_lwinListaryFired 直接返回）
    g_lwinHeld := false
}
#HotIf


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
    global SkEnabled, SkLastG, SkTimeoutMs, SkGWin, SkLastGoodWin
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
    global g_capsHeld, g_mouseUsed
    if (g_capsHeld || GetKeyState("LCtrl", "P"))
        g_mouseUsed := true
}
~*RButton::{
    global g_capsHeld, g_mouseUsed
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
    global g_ctrlPriorKey, g_ctrlDownTick, g_capsHeld, g_injCtrlDownN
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
        Send "{LCtrl up}{Esc}"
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
$^w::SmartClose()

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
    Run(A_ComSpec " /k python " Chr(34) script Chr(34) " && exit")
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

    procName := "", winClass := ""
    try {
        procName := WinGetProcessName("ahk_id " hwnd)
        winClass := WinGetClass("ahk_id " hwnd)
    }
    ; ★ 桌面/任务栏窗口一律不置顶（2026-12-22 10:47 日志抓到）：
    ;   Win+D 显示桌面时 WorkerW 会触发 SHOW 事件，被放行置顶后，再按 Win+D 恢复窗口时
    ;   系统会把恢复的窗口（同花顺主窗口、短线精灵等）也设成 topmost 来压过置顶的桌面。
    if (winClass = "WorkerW" || winClass = "Progman" || winClass = "Shell_TrayWnd") {
        TM_Record("CarefullySetTopMost 跳过桌面窗口 [" winClass "] " procName)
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



GuiClose(*) {
    ExitApp
}

ExitFunc(*) {
    global hookShow, WinEventProcCallback
    if (hookShow)
        UnhookWinEvent(hookShow)
    if (WinEventProcCallback)
        CallbackFree(WinEventProcCallback)
    BTSessionCleanup()
}
