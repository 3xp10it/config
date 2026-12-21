
-- ==============================================================
-- 放在 Mac 上：~/.hammerspoon/init.lua
-- 仓库副本：config/init.lua
--
-- Hammerspoon 主配置。目前管五件事：
--   1. 单按左 Command → 切换 macOS 输入法（中 / 英）
--   2. 单按右 Command → 发 Esc（物理直连；Karabiner 的 f18 改由右 Option 触发）
--   3. 单按 Ctrl      → 发 Esc
--   4. 切到指定 App   → 自动回英文输入法（见 AUTO_EN_APPS）
--   5. 切完补焦点抖动 → 让 iTerm2 / Chrome 重新读输入上下文
-- 自愈机制：启动时识别中文输入源（discoverZH + 重试）；eventtap 启动兜底（重复 start）。
-- fail-fast：任何地方发现 ZH 为 nil（启动重试后 / 运行中切换时），屏幕持续警告并停用整个脚本；
-- 绝不静默假切换（已移除 fallback pressSwitch），要么真切换，要么显式报错。
--
-- 物理键盘和 Deskflow / Synergy 转发的按键都由本脚本处理
-- （Karabiner 里原来那条 left_command → ctrl+shift+z 已经删掉，
--   现在只有一个地方管这件事，不再有双触发和配置分散的问题）。
--
-- ---- 为什么左 Command 的判定要严 ----
--   Command 是 macOS 最常用的修饰键（Cmd+C/V/X/Z/Tab/Space…），
--   只要按住期间夹带任何按键或鼠标动作，就绝不能切输入法，
--   否则每次复制粘贴都会误切。
--   两种到达形式都要认：
--     · 键盘直连 Mac 蓝牙：物理左 Command，keycode=55
--     · 键盘连 Win10 经 Deskflow 转发：映射成 Command，keycode=0
--   物理键按下时常跟一个 kc=0 的余波，用 physicalUntil 时间窗挡掉，
--   否则会被误当成第二次按下。鼠标事件（Cmd+点击）也单独拦。
--
-- ---- 单按 Ctrl → Esc 为什么要延迟 30ms ----
--   Windows 那边 WindowManager.ahk 也实现了同一个功能（本机键盘要用）。
--   Deskflow 把 Ctrl 转发到 Mac 时两边都可能发 Esc，就会打两次。
--   所以 Mac 侧延后 30ms 再发，发之前检查这期间有没有外部 Esc 进来
--   （escPending 标志），有就认输不发 —— 谁先到算谁的。
--
-- ---- 中文输入源怎么来的 ----
--   Hammerspoon 1.0+ 是 Lua 5.4，没有 LuaJIT 的 ffi，枚举不了 TIS；
--   defaults 那张 plist 又只登记 Apple 自家的输入法，看不到第三方输入法。
--   所以：发 Ctrl+Shift+Z 让系统轮转输入源，转到中文就记下它的 ID，
--   然后恢复原状。全程自动，不做缓存（删掉的输入法 ID 依然「长得合法」，
--   缓存下来只会指着一个已经不存在的东西）。
--
-- ---- 为什么要补焦点抖动 ----
--   iTerm2 / Chrome 这类自己实现输入栈的 App，不会在输入源变更时
--   重建输入上下文，只在窗口重新成为 key window 时才重读。
--   表现：菜单栏显示中文，打出来还是英文。
--   办法：借 Hammerspoon（无窗口的后台程序）顶一下焦点，再切回来。
--
-- 「切到某些 App 自动回英文」也在这里做（AUTO_EN_APPS），
-- 不用 Keyboard Maestro —— 这样抖动期间可以临时屏蔽，两者不会打架。
-- ==============================================================

local T = hs.eventtap.event.types
hs.alert.closeAll()  -- reload 恢复时清掉上次 fail-fast 的持久警告
-- ===== 常驻诊断：统一日志（按键链路 + ZH=nil 现场，只写这一个文件）=====
local IMELOG = os.getenv("HOME") .. "/.hammerspoon/hs.log"
local function klog(msg)
  local f = io.open(IMELOG, "a")
  if f then f:write(os.date("%Y-%m-%d %H:%M:%S") .. " " .. msg .. "\n"); f:close() end
end

local EN = "com.apple.keylayout.US"

-- ---------- 中文输入源：自动识别 ----------
-- 只用来判断「轮转到的这个是不是中文输入法」，
-- 免得把越南语、日文之类误认成中文。
local CN_PATTERNS = {
  "^com%.apple%.inputmethod%.SCIM",   -- 简体：拼音 / 五笔 / 手写
  "^com%.apple%.inputmethod%.TCIM",   -- 繁体：仓颉 / 速成 / 五笔 / 拼音
  "^com%.baidu%.inputmethod",         -- 百度
  "^com%.sogou%.inputmethod",         -- 搜狗
  "^com%.tencent%.inputmethod",       -- 腾讯
  "^com%.iflytek%.inputmethod",       -- 讯飞
}

local function isChinese(id)
  if not id or id == EN then return false end
  if id:find("Handwriting", 1, true) then return false end
  for _, p in ipairs(CN_PATTERNS) do
    if id:match(p) then return true end
  end
  return false
end

local ZH             -- 当前认定的中文输入源，识别完成后才有值
local discovering = false

-- ===== ZH=nil 现场诊断（只在异常时写，抓"为什么 nil"）=====
-- 关键：必须在失败那一刻记下系统输入源列表，否则事后系统就绪现场就没了。
local luaBootAt = os.time()
local function zhdiag(where, extra)
  local plist = hs.execute("defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null") or "(read failed)"
  klog(string.format("[%s] ZH=nil uptime=%ds discovering=%s cur=%s%s",
    where, os.time() - luaBootAt, tostring(discovering),
    tostring(hs.keycodes.currentSourceID()), extra and (" " .. extra) or ""))
  klog("  AppleEnabledInputSources:")
  for line in plist:gmatch("[^\n]+") do klog("    " .. line) end
  klog("  ---")
end

-- 开机时先从系统已启用的输入源列表里直接确定中文输入源。
-- 不能只靠 discoverZH 的异步轮转：开机初期 System Events 响应慢，
-- 轮转可能卡住（discovering 永远为 true），ZH 就一直是 nil，
-- 而 fire() 遇到 nil 会直接 fail-fast —— 表现就是按左 Command 会弹警告并停用。
local function detectZHFromPlist()
  local out = hs.execute("defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null")
  if not out then zhdiag("detect-plist-read-fail"); return nil end
  for id in out:gmatch('"Input Mode" = "([^"]+)"') do
    if isChinese(id) then return id end
  end
  for id in out:gmatch('"Bundle ID" = "([^"]+)"') do
    if isChinese(id) then return id end
  end
  zhdiag("detect-plist-no-chinese")  -- 列表里没匹配到中文(开机未就绪 / 输入法非 Apple 自家)
  return nil
end
ZH = detectZHFromPlist()

-- 发一次「选择上一个输入源」。必须走 System Events：
-- hs.eventtap.keyStroke 用的是私有事件源，系统符号快捷键不认。
local function pressSwitch()
  hs.osascript.applescript(
    [[tell application "System Events" to key code 6 using {control down, shift down}]])
end

-- 异步轮转输入源，转到中文就记下来并恢复原状。
-- 必须异步：applescript 是同步阻塞的，阻塞期间事件循环不动，
-- 输入源不会真的切过去。
local function discoverZH(done)
  if discovering then return end
  discovering = true

  local start = hs.keycodes.currentSourceID()

  if isChinese(start) then
    discovering = false
    print("[IME] 中文输入源 = " .. start)
    done(start)
    return
  end

  local seen  = { [start] = true }
  local tries = 0

  local function finish(id)
    discovering = false
    if id then
      print("[IME] 中文输入源 = " .. id .. "（轮转识别）")
    else
      zhdiag("discover-rotated-fail", "tries=" .. tostring(tries))
      print("[IME] 自动识别失败：轮转完所有输入源都没找到中文输入法")
    end
    done(id)
  end

  local function step()
    tries = tries + 1
    if tries > 8 then
      hs.keycodes.currentSourceID(start)
      finish(nil)
      return
    end

    pressSwitch()

    -- 存到全局，避免定时器被 GC 掉导致回调不执行
    hs.imeDiscoverTimer = hs.timer.doAfter(0.12, function()
      local id = hs.keycodes.currentSourceID()

      if isChinese(id) then
        if id ~= start then hs.keycodes.currentSourceID(start) end
        finish(id)
        return
      end

      if seen[id] then                 -- 转回起点了，说明确实没有
        hs.keycodes.currentSourceID(start)
        finish(nil)
        return
      end

      seen[id] = true
      step()
    end)
  end

  step()
end

-- ---------- 切到某些 App 时自动回英文 ----------
-- 原来这条规则在 Keyboard Maestro 里（「iTerm2 激活 → 切英文」）。
-- 搬过来的原因：焦点抖动会让 iTerm2 重新激活，KM 那条规则会跟着触发，
-- 把刚切好的中文又顶回英文。放在同一个进程里才能协调。
local AUTO_EN_APPS = {
  ["com.googlecode.iterm2"] = true,
}

-- 抖动进行中，屏蔽上面的自动切英文
local dancing = false

-- ---------- 切完之后补一次焦点抖动 ----------
-- 借道的 App 必须是无窗口的后台程序（agent）：它激活时只产生
-- 「目标 App 失去 / 重获 active」的通知对，画面上什么都不变。
-- 换成 Finder 这种正常 App 会真的抢焦点，画面会闪。
local NEED_REFRESH = {
  ["com.googlecode.iterm2"]      = true,   -- iTerm2
  -- ["com.google.Chrome"]         = true,   -- Chrome
  -- ["com.microsoft.VSCode"]      = true,   -- VS Code
  -- ["com.tinyspeck.slackmacgap"] = true,   -- Slack
  -- ["com.hnc.Discord"]           = true,   -- Discord
}

-- 2026-12-10 临时测试：改回 Hammerspoon 顶焦点，验证焦点抖动是否恢复
local REFRESH_VIA   = "Hammerspoon"
local REFRESH_DELAY = 0.02      -- 顶出去多久再让回来（只要够 Hammerspoon 真的拿到前台）

local function refreshFrontApp()
  local app = hs.application.frontmostApplication()
  klog("REFRESH-IN bid=" .. tostring(app and app:bundleID()))
  if not app then return end

  local bid = app:bundleID()
  klog("REFRESH-BID need=" .. tostring(NEED_REFRESH[bid]) .. " pivot=" .. REFRESH_VIA)
  if not bid or not NEED_REFRESH[bid] then return end

  local pivot = hs.application.get(REFRESH_VIA)
  if not pivot or pivot:bundleID() == bid then return end

  dancing = true                  -- 先屏蔽自动切英文，再动焦点

  klog("ACT before=" .. tostring(app:bundleID()) .. " pivot=" .. REFRESH_VIA)
  pivot:activate()

  hs.imeRefreshTimer = hs.timer.doAfter(REFRESH_DELAY, function()
    local fm = hs.application.frontmostApplication()
    klog("POST-PIVOT frontmost=" .. tostring(fm and fm:bundleID()))
    local back = hs.application.get(bid)
    if back then back:activate() end

    -- 抖动结束后再解除屏蔽，避免自己的激活触发自动切英文。
    -- 只要覆盖住 watcher 收到 activated 的那几毫秒就够，不必留长。
    hs.imeRefreshTimer2 = hs.timer.doAfter(0.05, function()
      dancing = false
    end)
  end)
end

-- ---------- 单按左 Command 判定 ----------
-- 两种到达形式都要认（都是「左 Command」这一个语义）：
--   · 键盘直连 Mac 蓝牙：物理左 Command，keycode=55
--   · 键盘连 Win10 经 Deskflow 转发：映射成 Command，keycode=0
-- 右 Command（kc=54）单按发 Esc，归本脚本管（Karabiner 的 f18 改由右 Option 触发）。
--
-- 「单按」的三道拦截：
--   1. 按下任何真正的键（字母 / 数字 / 符号 / 方向键）→ solo = false
--   2. 按着 Command 又按了别的修饰键（Shift / Opt / Ctrl）→ solo = false
--   3. Command + 鼠标点击 / 滚轮 → solo = false（这类操作不产生 keyDown，必须单独拦）
--
-- ★ 坑 1：keycode 0 在 keyDown / keyUp 里是字母 A（kVK_ANSI_A = 0），
--   所以 kc==0 的兼容**只能**写在 flagsChanged 分支里，绝不能进 keyDown 判定表
--   ——否则 Cmd+A（全选）会把 kc=0 当成「Command 自己」，solo 清不掉，松开就误切。
-- ★ 坑 2：物理左 Command 按下时会跟一个 kc=0 的余波，
--   用 physicalUntil 时间窗挡掉，否则会被当成 Deskflow 的第二次按下。
local LEFT_CMD_KC   = 55                 -- 物理左 Command
local RIGHT_CMD_KC  = 54                 -- 物理右 Command（单按 → Esc；Karabiner f18 改由右 Option 触发）
local CMD_SELF_KC   = { [55] = true }    -- keyDown/keyUp 里 Command 自己（不含 0！）
local physicalUntil = 0                  -- 物理键余波屏蔽截止时间

-- ---------- 单按 Ctrl → Esc ----------
-- 语义与 Windows 上 WindowManager.ahk 里的一致：单按补 Esc；期间按过任何键、
-- 点过鼠标、滚过滚轮、或者还按着别的修饰键，都不补。
--
-- 左 Ctrl 59 / 右 Ctrl 62。Deskflow 转发修饰键时 keycode 是 0，
-- 所以「是不是 Ctrl」主要靠 flags 里的 ctrl 位判断，kc 只用来排除
-- 「Ctrl 自己算不算夹带按键」。
local CTRL_KC      = { [59] = true, [62] = true }
local CTRL_TAP_MAX = 0.5          -- 按住超过这个时长（秒）就不算轻敲
local ctrlPressed  = false
local ctrlSolo     = false
local ctrlDownAt   = 0
local escPending   = false        -- 有一次 Esc 正在等待发送（用来和 Windows 侧去重）

local function ctrlArm()
  ctrlPressed, ctrlSolo = true, true
  ctrlDownAt = hs.timer.secondsSinceEpoch()
  -- 兜底：万一收不到松开事件，3 秒后自动复位
  hs.timer.doAfter(3, function()
    if ctrlPressed then ctrlPressed, ctrlSolo = false, false end
  end)
end

local function ctrlRelease()
  local wasSolo = ctrlSolo
  klog("CTRL-RELEASE solo=" .. tostring(wasSolo) .. " dt=" .. tostring(hs.timer.secondsSinceEpoch() - ctrlDownAt))
  local dt = hs.timer.secondsSinceEpoch() - ctrlDownAt
  ctrlPressed, ctrlSolo = false, false
  if wasSolo and dt <= CTRL_TAP_MAX then
    -- 延迟 30ms 再发。原因：Windows 上的 WindowManager.ahk 也会补一个 Esc，
    -- 经 Deskflow 转发过来通常只要几毫秒。先等一等，这期间如果收到了外部 Esc
    -- （见 handle 的 keyDown 分支），就把自己这次取消掉，避免 vim 响铃。
    -- AHK 那边没发（它的钩子被 Deskflow 抢在后面、收不到按键）时，这里照常发。
    -- 30ms 是为了手感：局域网转发实测 <10ms，留三倍余量就够，肉眼基本无感。
    escPending = true
    hs.timer.doAfter(0.03, function()
      if escPending then
        escPending = false
        klog("ESC-SEND")
        -- 53 = escape。此时 Ctrl 已经松开，显式给空修饰表，发出去是纯 Esc。
        hs.eventtap.event.newKeyEvent({}, 53, true):post()
        hs.eventtap.event.newKeyEvent({}, 53, false):post()
      end
    end)
  end
end

-- ---------- 单按右 Command → Esc（物理直连） ----------
-- Karabiner 的 f18 已从 right_command 换成 right_option 触发，物理右 Command 现在是 kc=54 的 flagsChanged。
-- 语义与 Ctrl→Esc 一致：单按补 Esc；期间按过任何键、点过鼠标、滚过滚轮、或还按着别的修饰键，都不补。
-- 和 Ctrl→Esc 共用 escPending 去重：Deskflow 场景 Windows AHK 也会发 Esc，谁先到算谁的。
local RCMD_TAP_MAX = 0.5
local rcmdPressed  = false
local rcmdSolo     = false
local rcmdDownAt   = 0

local function rcmdArm()
  rcmdPressed, rcmdSolo = true, true
  rcmdDownAt = hs.timer.secondsSinceEpoch()
  hs.timer.doAfter(3, function()
    if rcmdPressed then rcmdPressed, rcmdSolo = false, false end
  end)
end

local function rcmdRelease()
  local wasSolo = rcmdSolo
  local dt = hs.timer.secondsSinceEpoch() - rcmdDownAt
  klog("RCMD-RELEASE solo=" .. tostring(wasSolo) .. " dt=" .. tostring(dt))
  rcmdPressed, rcmdSolo = false, false
  if wasSolo and dt <= RCMD_TAP_MAX then
    escPending = true
    hs.timer.doAfter(0.03, function()
      if escPending then
        escPending = false
        klog("ESC-SEND (rcmd)")
        hs.eventtap.event.newKeyEvent({}, 53, true):post()
        hs.eventtap.event.newKeyEvent({}, 53, false):post()
      end
    end)
  end
end

local pressed = false
local solo    = false          -- 按下期间有没有夹带其它键 / 鼠标动作

-- 切换延迟。0 = 收到按键立刻切。
-- 之前为了绕开「切太快 App 漏通知」用过 0.2，但那样手感明显变钝；
-- 现在改用焦点抖动来刷新上下文，延迟可以回到 0。
local SWITCH_DELAY = 0

local function armPress()
  pressed, solo = true, true
  -- 兜底：万一收不到「松开」事件，3 秒后自动复位。
  -- 顺带的好处：按住 Command 超过 3 秒（显然不是在「点一下」）不会触发切换。
  hs.timer.doAfter(3, function()
    if pressed then pressed, solo = false, false end
  end)
end

local function fire()
  hs.timer.doAfter(SWITCH_DELAY, function()
    klog("FIRE ZH=" .. tostring(ZH) .. " cur=" .. tostring(hs.keycodes.currentSourceID()))
    if not ZH then
      -- 中文输入源不可用：绝不静默假切换，直接 fail-fast（警告 + 全停用）
      klog("FIRE-NOZH fail-fast")
      hs.zhFailFast("按左 Command 时中文输入法识别失败(ZH=nil)")
      return
    end

    local cur    = hs.keycodes.currentSourceID()
    local target = (cur == ZH) and EN or ZH
    klog("TARGET=" .. tostring(target))

    if hs.keycodes.currentSourceID(target) == false then
      klog("SET-FAIL target unavailable")
      -- 这个 ID 已经不可用了（换了输入法、或者卸载了）。重新识别，
      -- 识别完会自动切到新的中文输入法，用户不用管。
      zhdiag("set-fail", "target=" .. tostring(target))
      print("[IME] 输入源已失效，正在重新识别…")
      ZH = nil
      discovering = false
      discoverZH(function(id)
        ZH = id
        if id and hs.keycodes.currentSourceID() ~= id then
          hs.keycodes.currentSourceID(id)
        end
      end)
      return
    end

    klog("PRE-REFRESH cur=" .. tostring(hs.keycodes.currentSourceID()))
    refreshFrontApp()
  end)
end

local function release()
  local wasSolo = solo
  klog("RELEASE solo=" .. tostring(wasSolo))
  pressed, solo = false, false

  if wasSolo then fire() end        -- fire() 末尾会自己调 refreshFrontApp()
end

local function handle(e)
  local t  = e:getType()
  local kc = e:getKeyCode()
  local f  = e:getFlags()

  -- Command + 鼠标点击 / 滚轮：都不是单按（Cmd+点链接等）
  if t == T.leftMouseDown or t == T.rightMouseDown
     or t == T.otherMouseDown or t == T.scrollWheel then
    if pressed then solo = false end
    if ctrlPressed then ctrlSolo = false end
    if rcmdPressed then rcmdSolo = false end
    return false
  end

  if t == T.flagsChanged then
    -- ★ Ctrl 单按 = Esc。和下面 Command 的逻辑各用一套状态，互不干扰。
    if f.ctrl and not ctrlPressed then
      klog("CTRL-DOWN kc=" .. tostring(kc))
      -- Ctrl 刚按下；同时按着别的修饰键就是组合键，不算轻敲
      if not (f.cmd or f.alt or f.shift) then ctrlArm() end
    elseif f.ctrl and ctrlPressed then
      -- Ctrl 已经按着，这次是别的修饰键变化 -> 组合键
      if f.cmd or f.alt or f.shift then ctrlSolo = false end
    elseif ctrlPressed then
      -- Ctrl 松开
      ctrlRelease()
    end

    if f.cmd then
      -- f.cmd 为真：可能是左/右 Command 按下，或组合键里的 cmd 位
      if kc == LEFT_CMD_KC then
        -- 物理左 Command：接管；记时间窗挡随后可能的 kc=0 余波
        klog("CMD-DOWN physical kc=" .. tostring(kc))
        physicalUntil = hs.timer.secondsSinceEpoch() + 0.3
        if not pressed then armPress() end
      elseif kc == RIGHT_CMD_KC then
        -- 物理右 Command：单按 → Esc。记时间窗挡 kc=0 余波。
        klog("RCMD-DOWN kc=" .. tostring(kc))
        physicalUntil = hs.timer.secondsSinceEpoch() + 0.3
        if not (f.shift or f.alt or f.ctrl) then
          if not rcmdPressed then rcmdArm() end
        else
          if rcmdPressed then rcmdSolo = false end
        end
        if pressed then solo = false end
      elseif kc == 0 then
        -- Deskflow 转发的 Command（Win 键映射而来）
        if hs.timer.secondsSinceEpoch() < physicalUntil then
          klog("CMD-DOWN kc=0 ignored (physical echo)")
        elseif not pressed then
          klog("CMD-DOWN forwarded kc=" .. tostring(kc))
          armPress()
        else
          if pressed then solo = false end
        end
      else
        -- ★ Deskflow 转发的左 Win（→ Mac 左 Command）轻敲时，Windows AHK 会补发
        --   一个 LShift 轻敲（给 Windows 本机切输入法用），经 Deskflow 到 Mac 后是
        --   kc=56/60 的 Shift flagsChanged。它不是用户主动按的组合键，不能清掉
        --   左 Command 的单按判定。真正的组合键（Cmd+Shift+字母）会在 keyDown
        --   分支清 solo，这里放过纯 Shift 变化不影响它们。
        local shiftOnly = (kc == 56 or kc == 60) and not f.alt and not f.ctrl
        if pressed and not shiftOnly then solo = false end
      end
    else
      if pressed then
        klog("CMD-UP kc=" .. tostring(kc))
        -- 松开时还按着别的修饰键 → 组合键，不是单按
        if f.shift or f.alt or f.ctrl then solo = false end
        release()
      end
      if rcmdPressed then
        klog("RCMD-UP kc=" .. tostring(kc))
        if f.shift or f.alt or f.ctrl then rcmdSolo = false end
        rcmdRelease()
      end
    end
    return false
  end

  if t == T.keyUp then
    -- 物理 Command 的 keyUp 兜底（kc=55）；kc=0 是字母 A 的 keyUp，绝不当成松开。
    if pressed and CMD_SELF_KC[kc] then release() end
    return false
  end

  if t == T.keyDown then
    -- 外部（AHK 经 Deskflow 转发）已经发过 Esc：取消自己那次待发的，避免双发响铃
    if kc == 53 and escPending then
      escPending = false
      klog("ESC-SKIP external")
      return false
    end
    -- Magic Keyboard 没有独立 forward delete：把 Deskflow 转发的
    -- Shift+Backspace（kc=51 带 shift）改发 forward delete（kc=117）。
    -- 必须在这里 return true 吃掉原事件，否则 MacVim 会先向左删一格。
    if kc == 51 and f.shift then
      hs.eventtap.event.newKeyEvent(117, true):post()
      hs.eventtap.event.newKeyEvent(117, false):post()
      return true
    end
    -- Deskflow 从 Windows 转发 F10/F11/F12 (kc=109/103/111) 过来时是「标准功能键」，
    -- macOS 不把它们当音量键（音量走的是媒体键事件）。这里改发对应系统媒体键。
    -- 只转单按（不带 cmd/alt/ctrl），避免误伤组合键。
    if kc >= 100 and kc <= 150 then
      klog("FKEY kc=" .. tostring(kc) .. " cmd=" .. tostring(f.cmd) .. " alt=" .. tostring(f.alt) .. " ctrl=" .. tostring(f.ctrl) .. " shift=" .. tostring(f.shift))
    end
    -- ★★ 大坑：按右 Win / 右 Command 时，isHUD(/Applications/isHUD.app) 会注入一个
    --   Cmd+Option+空格(kc=49, cmd=true alt=true)。isHUD v0.7 默认设「用右侧 Command 键
    --   选择输入源」，它监听到右 Command 就自己发 Option+Command+空格切输入法并显示 HUD。
    --   但 Option+Command+空格 恰好也是 Spotlight 快捷键 → 聚焦搜索弹出 → 随后到达的
    --   Esc 被 Spotlight 消费、送不到 vim（表现为「右 Win 当 Esc 退不出 insert」）。
    --   排查方式：用 eventSourceUnixProcessID 读该空格的注入进程，锁定是 isHUD 而非
    --   Deskflow/AHK/输入法快捷键/KM/Karabiner。根治：isHUD 偏好设置里把选择输入源的键
    --   从「右 Command」改成「右 Option」（用户已改）。此处拦截作为保险保留——
    --   右 Command 按下后 0.5s 内收到带 cmd 的空格即吃掉，防 Spotlight 误触发。
    --   注意：左 Command 不 arm rcmdPressed，正常 Cmd+Space 开 Spotlight 不受影响。
    if kc == 49 and f.cmd and rcmdPressed and (hs.timer.secondsSinceEpoch() - rcmdDownAt) < 0.5 then
      return true
    end
    -- ★ Deskflow 转发的 F13(kc=105, cmd=true) 来自 Windows AHK 右 Win 轻敲，
    --   只用于抑制 Windows 开始菜单；到 Mac 后多余，吃掉，避免终端里翻译成
    --   ESC 开头的序列干扰 vim。同时清 rcmdSolo 防止 Mac 侧再补 Esc 双发。
    --   （注：右 Win 的真凶是上面的 isHUD 空格，不是 F13；F13 这处只是顺带兜底。）
    if kc == 105 then
      if rcmdPressed then rcmdSolo = false end
      return true
    end
    local VOLKEY = { [109] = "MUTE", [103] = "SOUND_DOWN", [111] = "SOUND_UP" }
    local volkey = VOLKEY[kc]
    if volkey and not (f.cmd or f.alt or f.ctrl) then
      klog("FKEY kc=" .. tostring(kc) .. " -> " .. volkey)
      hs.eventtap.event.newSystemKeyEvent(volkey, true):post()
      hs.eventtap.event.newSystemKeyEvent(volkey, false):post()
      return true
    end
    -- 按下任何「真正的」按键，说明不是单按。
    -- 注意这里用 CMD_SELF_KC（不含 0）：kc=0 是字母 A，不能当成 Command 自己。
    if not CMD_SELF_KC[kc] and pressed then
      solo = false
    end
    if not CTRL_KC[kc] and ctrlPressed then
      ctrlSolo = false
    end
    if kc ~= RIGHT_CMD_KC and rcmdPressed then
      rcmdSolo = false
    end
    return false
  end

  return false
end

-- 挂到全局，避免被 Lua 垃圾回收（写成 local 会在几秒后失效）
hs.imeTap = hs.eventtap.new({
  T.flagsChanged, T.keyDown, T.keyUp,
  T.leftMouseDown, T.rightMouseDown, T.otherMouseDown, T.scrollWheel,
}, handle)
hs.imeTap:start()

-- 切到 AUTO_EN_APPS 里的 App 时自动回英文
hs.imeAppWatcher = hs.application.watcher.new(function(_, event, app)
  if event ~= hs.application.watcher.activated then return end
  if dancing then return end

  local bid = app and app:bundleID()
  if bid and AUTO_EN_APPS[bid] then
    hs.keycodes.currentSourceID(EN)
  end
end)
hs.imeAppWatcher:start()

-- ---------- 启动时识别中文输入源 ----------
hs.imeDiscoverRetries = {}
local function retryDiscover(n)
  if ZH then return end
  if n <= 0 then return end
  table.insert(hs.imeDiscoverRetries, hs.timer.doAfter(3, function()
    if not ZH then
      discovering = false   -- 清掉可能卡死的轮转标志，否则 discoverZH 会直接 return
      discoverZH(function(id) ZH = id end)
    end
    retryDiscover(n - 1)
  end))
end
discoverZH(function(id) ZH = id end)
retryDiscover(6)

-- ---------- ZH 识别失败 fail-fast ----------
-- 统一 fail-fast：任何地方发现 ZH 不可用（启动重试后 / 运行中切换时）都走这里——
-- 屏幕持续警告 + 停用整个脚本，幂等只触发一次。绝不静默假切换。
function hs.zhFailFast(reason)
  if hs.zhBroken then return end
  hs.zhBroken = true
  klog("FATAL " .. tostring(reason) .. " - fail fast, disabling all")
  zhdiag("failfast", reason)
  hs.alert.show("[Hammerspoon 错误] " .. tostring(reason) .. "\n左 Command 切换已停用,请 reload 或重启 Hammerspoon",
    hs.alert.defaultStyle, hs.screen.mainScreen(), 99999)
  if hs.imeTap then hs.imeTap:stop() end
  if hs.imeAppWatcher then hs.imeAppWatcher:stop() end
end

local ZH_FAIL_GRACE = 25  -- 秒;晚于所有重试(最晚 20s),留 5s 余量
hs.zhFailTimer = hs.timer.doAfter(ZH_FAIL_GRACE, function()
  if ZH then return end
  hs.zhFailFast("启动后中文输入法识别失败(ZH=nil)")
end)


-- ---------- eventtap 启动兜底 ----------
-- 开机 / 登录初期 Hammerspoon 自启时，TCC 辅助功能授权有时还没就绪，
-- 第一次 hs.eventtap:start() 会失败（"Unable to create eventtap"），
-- 之后键监听就一直不存在，左 Command 切换输入法没反应。
-- 对同一个 tap 重复 start 是安全的（已启用时不会重复注册），
-- 授权到位后就能自动恢复，不用手动重启 Hammerspoon。
hs.imeStartRetries = {}
for _, d in ipairs({2, 5, 10, 20}) do
  table.insert(hs.imeStartRetries, hs.timer.doAfter(d, function()
    hs.imeTap:start()
  end))
end
