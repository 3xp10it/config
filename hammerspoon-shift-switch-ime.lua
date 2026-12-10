
-- ==============================================================
-- 放在 Mac 上：~/.hammerspoon/init.lua
--
-- 单按 Shift → 切换 macOS 输入法。
-- 物理键盘和 Synergy 转发的按键都由本脚本处理
-- （Karabiner 里原来那条 left_command → ctrl+shift+z 已经删掉，
--   现在只有一个地方管这件事，不再有双触发和配置分散的问题）。
--
-- 为什么判定要比 Command 严：
--   Shift 是打字时最忙的修饰键，除了「按下别的键」之外，还有两类
--   不产生 keyDown 的用法会误触发：
--     · Shift + 鼠标点击（框选、Shift+点链接、Shift+拖拽）
--     · Shift + 滚轮（横向滚动）
--   所以 eventtap 里额外监听了鼠标事件，见 handle()。
--
-- 中文输入源怎么来的：
--   Hammerspoon 1.0+ 是 Lua 5.4，没有 LuaJIT 的 ffi，枚举不了 TIS；
--   defaults 那张 plist 又只登记 Apple 自家的输入法，看不到第三方输入法。
--   所以：发 Ctrl+Shift+Z 让系统轮转输入源，转到中文就记下它的 ID，
--   然后恢复原状。全程自动，不做缓存（删掉的输入法 ID 依然"长得合法"，
--   缓存下来只会指着一个已经不存在的东西）。
--
-- 为什么要补焦点抖动：
--   iTerm2 / Chrome 这类自己实现输入栈的 App，不会在输入源变更时
--   重建输入上下文，只在窗口重新成为 key window 时才重读。
--   表现：菜单栏显示中文，打出来还是英文。
--   办法：借 Hammerspoon（无窗口的后台程序）顶一下焦点，再切回来。
--
-- 「切到某些 App 自动回英文」也在本脚本里做（AUTO_EN_APPS），
-- 不用 Keyboard Maestro——这样抖动期间可以临时屏蔽，两者不会打架。
-- ==============================================================

local T = hs.eventtap.event.types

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

-- 开机时先从系统已启用的输入源列表里直接确定中文输入源。
-- 不能只靠 discoverZH 的异步轮转：开机初期 System Events 响应慢，
-- 轮转可能卡住（discovering 永远为 true），ZH 就一直是 nil，
-- 而 fire() 遇到 nil 会放弃切换 —— 表现就是按 Shift 完全没反应。
local function detectZHFromPlist()
  local out = hs.execute("defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null")
  if not out then return nil end
  for id in out:gmatch('"Input Mode" = "([^"]+)"') do
    if isChinese(id) then return id end
  end
  for id in out:gmatch('"Bundle ID" = "([^"]+)"') do
    if isChinese(id) then return id end
  end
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
  if not app then return end

  local bid = app:bundleID()
  if not bid or not NEED_REFRESH[bid] then return end

  local pivot = hs.application.get(REFRESH_VIA)
  if not pivot or pivot:bundleID() == bid then return end

  dancing = true                  -- 先屏蔽自动切英文，再动焦点

  pivot:activate()

  hs.imeRefreshTimer = hs.timer.doAfter(REFRESH_DELAY, function()
    local back = hs.application.get(bid)
    if back then back:activate() end

    -- 抖动结束后再解除屏蔽，避免自己的激活触发自动切英文。
    -- 只要覆盖住 watcher 收到 activated 的那几毫秒就够，不必留长。
    hs.imeRefreshTimer2 = hs.timer.doAfter(0.05, function()
      dancing = false
    end)
  end)
end

-- ---------- 单按 Shift 判定 ----------
-- 触发键只有 Shift（左右都算）。不再区分「Mac 键盘的 Shift」还是
-- 「Synergy 转发过来的 Shift」——同一个键、同一个语义，没有区分的必要。
--
-- 唯一保留的是 `or kc == 0`：Synergy 转发修饰键时 keycode 是 0
-- （当初用 Command 实测出来的）。那只是兼容「到达形式」，不是在判断来源。
--
-- 为什么不再有「Synergy Win 键」那条：
--   物理键盘按 Command 会跟着来一个 kc=0 的余波，而「kc=0 + cmd flag」
--   正是 Synergy Win 键的特征。留着那条的话，按左 Command 依然会切输入法，
--   与「改用 Shift」矛盾；要靠 physicalUntil 时间窗才能挡住，而那个时间窗
--   又必须监听 kc=55 去维护——绕一圈就回到了「区分来源」。
--   删掉之后两个问题一起消失。
--
-- 「单按」的三道拦截：
--   1. 按下任何真正的键（字母 / 数字 / 符号 / 方向键）→ solo = false
--   2. 按着 Shift 又按了别的修饰键（Cmd / Opt / Ctrl）→ solo = false
--   3. Shift + 鼠标点击 / 滚轮 → solo = false（这类操作不产生 keyDown，必须单独拦）
--
-- ★ 坑：keycode 0 在 keyDown / keyUp 里是字母 A（kVK_ANSI_A = 0），
--   不是「Synergy 的修饰键」。所以 kc==0 的兼容**只能**写在 flagsChanged 分支里，
--   绝不能进这张键盘事件判定表——否则 Shift+A（打大写 A）会被当成
--   「按着 Shift 又按了个特殊键」，solo 清不掉，松开就切了输入法。
local SHIFT_KC = { [56] = true, [60] = true }   -- 左 / 右 Shift

local pressed = false
local solo    = false          -- 按下期间有没有夹带其它键 / 鼠标动作

-- 切换延迟。0 = 收到按键立刻切。
-- 之前为了绕开「切太快 App 漏通知」用过 0.2，但那样手感明显变钝；
-- 现在改用焦点抖动来刷新上下文，延迟可以回到 0。
local SWITCH_DELAY = 0

local function armPress()
  pressed, solo = true, true
  -- 兜底：万一收不到「松开」事件，3 秒后自动复位。
  -- 顺带的好处：按住 Shift 超过 3 秒（显然不是在「点一下」）不会触发切换。
  hs.timer.doAfter(3, function()
    if pressed then pressed, solo = false, false end
  end)
end

local function fire()
  hs.timer.doAfter(SWITCH_DELAY, function()
    if not ZH then
      -- 中文输入源还没识别出来：退回系统快捷键轮转，不让 Shift 失效
      pressSwitch()
      return
    end

    local cur    = hs.keycodes.currentSourceID()
    local target = (cur == ZH) and EN or ZH

    if hs.keycodes.currentSourceID(target) == false then
      -- 这个 ID 已经不可用了（换了输入法、或者卸载了）。重新识别，
      -- 识别完会自动切到新的中文输入法，用户不用管。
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

    refreshFrontApp()
  end)
end

local function release()
  local wasSolo = solo
  pressed, solo = false, false

  if wasSolo then fire() end        -- fire() 末尾会自己调 refreshFrontApp()
end

-- REASONLOG: 记录 tap 被掐的原因
local RLOG = os.getenv("HOME") .. "/.hammerspoon/tap-reason.log"
local function rlog(msg)
  local f = io.open(RLOG, "a")
  if f then f:write(os.date("%Y-%m-%d %H:%M:%S") .. " " .. msg .. "\n"); f:close() end
end
-- CGEventTap 禁用事件：0xFFFFFFFE = 超时被系统掐；0xFFFFFFFF = 用户输入禁用
local TAP_DISABLED_TIMEOUT = 0xFFFFFFFE
local TAP_DISABLED_INPUT   = 0xFFFFFFFF

local function handle(e)
  local t  = e:getType()

  if t == TAP_DISABLED_TIMEOUT or t == TAP_DISABLED_INPUT then
    local why = (t == TAP_DISABLED_TIMEOUT) and "TIMEOUT-系统掐断" or "USERINPUT"
    rlog("DISABLED-EVENT " .. why .. " flags=" .. tostring(e:getFlags()) .. " kc=" .. tostring(e:getKeyCode()))
    return false
  end
  local kc = e:getKeyCode()
  local f  = e:getFlags()

  -- Shift + 鼠标：框选、Shift+点链接、Shift+拖拽、横向滚动，都不是单按
  if t == T.leftMouseDown or t == T.rightMouseDown
     or t == T.otherMouseDown or t == T.scrollWheel then
    if pressed then solo = false end
    return false
  end

  if t == T.flagsChanged then
    if f.shift then
      -- kc=0 也认：Synergy 转发修饰键时用的是 keycode 0
      if (SHIFT_KC[kc] or kc == 0) and not (f.cmd or f.alt or f.ctrl) then
        if not pressed then armPress() end
      else
        -- 按着 Shift 又按了别的修饰键 → 组合键，不是单按
        if pressed then solo = false end
      end
    else
      if pressed then
        -- 松开时还按着别的修饰键 → 组合键，不是单按
        if f.cmd or f.alt or f.ctrl then solo = false end
        release()
      end
    end
    return false
  end

  if t == T.keyUp then
    -- kc=0 只有在「Shift 已经不在了」的情况下才是 Synergy 的修饰键松开；
    -- 否则它是字母 A 的 keyUp（A 的 keycode 就是 0），绝不能当成松开。
    if pressed and (SHIFT_KC[kc] or (kc == 0 and not f.shift)) then release() end
    return false
  end

  if t == T.keyDown then
    -- Magic Keyboard 没有独立 forward delete：把 Deskflow 转发的
    -- Shift+Backspace（kc=51 带 shift）改发 forward delete（kc=117）。
    -- 必须在这里 return true 吃掉原事件，否则 MacVim 会先向左删一格。
    if kc == 51 and f.shift then
      hs.eventtap.event.newKeyEvent(117, true):post()
      hs.eventtap.event.newKeyEvent(117, false):post()
      return true
    end
    -- 按下任何「真正的」按键，说明不是单按。
    -- 注意这里用 SHIFT_KC 而不是任何含 0 的表：kc=0 是字母 A。
    if not SHIFT_KC[kc] and pressed then
      solo = false
    end
    return false
  end

  return false
end

-- 挂到全局，避免被 Lua 垃圾回收（写成 local 会在几秒后失效）
hs.imeTap = hs.eventtap.new({
  T.flagsChanged, T.keyDown, T.keyUp,
  T.leftMouseDown, T.rightMouseDown, T.otherMouseDown, T.scrollWheel,
  TAP_DISABLED_TIMEOUT, TAP_DISABLED_INPUT,
}, handle)
hs.imeTap:start()
hs.tapStartTime = os.time()
rlog("TAP-START init")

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


-- ---------- eventtap 启动兜底 ----------
-- 开机 / 登录初期 Hammerspoon 自启时，TCC 辅助功能授权有时还没就绪，
-- 第一次 hs.eventtap:start() 会失败（"Unable to create eventtap"），
-- 之后键监听就一直不存在，Shift 切换输入法没反应。
-- 对同一个 tap 重复 start 是安全的（已启用时不会重复注册），
-- 授权到位后就能自动恢复，不用手动重启 Hammerspoon。
hs.imeStartRetries = {}
for _, d in ipairs({2, 5, 10, 20}) do
  table.insert(hs.imeStartRetries, hs.timer.doAfter(d, function()
    hs.imeTap:start()
  end))
end

-- ---------- WATCHDOG: eventtap 存活自检 + 自愈 ----------
-- 每 10 秒检查 eventtap 是否还在监听；若被系统静默停掉，自动重建。
-- 状态写入 ~/.hammerspoon/tap-watchdog.log 便于事后排查。
hs.tapWatchDog = hs.timer.doEvery(10, function()
  local alive = false
  local ok, enabled = pcall(function() return hs.imeTap and hs.imeTap:isEnabled() end)
  if ok then alive = enabled end
  local f = io.open(os.getenv("HOME") .. "/.hammerspoon/tap-watchdog.log", "a")
  if f then
    f:write(os.date("%Y-%m-%d %H:%M:%S") .. " tap=" .. tostring(alive) .. " ok=" .. tostring(ok) .. "\n")
    f:close()
  end
  if not alive then
    -- tap 死了：重建并重新启动，同时记下诊断信息
    rlog("WATCHDOG tap=false ok=" .. tostring(ok) .. " enabled=" .. tostring(enabled) .. " uptime=" .. tostring(os.time() - (hs.tapStartTime or os.time())) .. "s")
    if hs.imeTap then hs.imeTap:stop() end
    hs.imeTap = hs.eventtap.new({
      hs.eventtap.event.types.flagsChanged, hs.eventtap.event.types.keyDown,
      hs.eventtap.event.types.keyUp,
      hs.eventtap.event.types.leftMouseDown, hs.eventtap.event.types.rightMouseDown,
      hs.eventtap.event.types.otherMouseDown, hs.eventtap.event.types.scrollWheel,
      TAP_DISABLED_TIMEOUT, TAP_DISABLED_INPUT,
    }, handle)
    hs.imeTap:start()
    hs.tapStartTime = os.time()
    local f2 = io.open(os.getenv("HOME") .. "/.hammerspoon/tap-watchdog.log", "a")
    if f2 then f2:write(os.date("%Y-%m-%d %H:%M:%S") .. " REBUILD tap restarted\n"); f2:close() end
  end
end)
