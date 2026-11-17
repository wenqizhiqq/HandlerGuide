-- ============================================================================
--  机构5_对接板（对应 3D 图纸分组 g02 · DOCKIN PLATE）
--  绑定：前压头Z轴 / 后压头Z轴 / 前压头吸真空·破真空 / 加热盘通断
--
--  动作（与 3D 图纸同一套点位）：
--      料座到位 → 压头下压（建立接触）→ 加热压测 → 压头抬起 → 等下一批
--  温控互锁在 C# 里：加热盘.温度 到温才允许开测（设定页可关）。
-- ============================================================================

local OWNER  = 45
local PERIOD = 50

local function pt(name, def)
    local v = point(name)
    if v == 0 then return def end
    return v
end

local function go(axis, v, ms)
    if ax(axis) < 0 then return false end
    if not moveabs(axis, v) then
        alarm(axis .. " 被安全层拒绝：" .. lasterr())
        return false
    end
    pause(40)
    local t = 0
    while running() and t < (ms or 4000) do
        if inpos(axis) then return true end
        pause(20)
        t = t + 20
    end
    return inpos(axis)
end

local Z_PRESS = 5       -- 压头下压到位（接触料座）
local Z_UP    = 30      -- 压头抬起

local function press(axis, vacuum)
    step("对接板下压：" .. axis)
    go(axis, pt("压头.下压Z", Z_PRESS))
    writeout(vacuum, 1)
    pause(1500)                      -- 测试时间（资料口径 test time = 1.5s）

    step("对接板抬起：" .. axis)
    writeout(vacuum, 0)
    go(axis, pt("压头.抬起Z", Z_UP))
end

local function run_cycle()
    press("前压头Z轴", "前压头吸真空")
    if not running() then return end
    press("后压头Z轴", "后压头吸真空")
end

while running() do
    if boxget("SafeOk") == 1 or boxget("仿真.演示") == 1 then
        run_cycle()
        boxinc("循环计数.机构5_对接板", 1)
    else
        step("等待：未安全（等演示节拍或安全扫描）")
        pause(PERIOD)
    end
end
