-- ============================================================================
--  机构3_梭车（对应 3D 图纸分组 g00 · SHUTTLE）
--  绑定：前梭车X轴 / 后梭车X轴（前后各一个料座，共一条导轨）
--
--  动作（与 3D 图纸同一套点位）：
--      前梭车  交接位 300 ⇄ 测试位 500
--      后梭车  交接位 900 ⇄ 测试位 700
--  前后两个料座可以同时在压头下方 —— 上料 / 测试 / 下料因此可以并行。
-- ============================================================================

local OWNER  = 43
local PERIOD = 40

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
    pause(30)
    local t = 0
    while running() and t < (ms or 3000) do
        if inpos(axis) then return true end
        pause(20)
        t = t + 20
    end
    return inpos(axis)
end

local FRONT_HAND = 300
local FRONT_TEST = 500
local BACK_HAND  = 900
local BACK_TEST  = 700

local function run_cycle()
    step("前梭车 → 测试位 500")
    go("前梭车X轴", pt("前梭车.测试位", FRONT_TEST))
    if not running() then return end

    step("后梭车 → 测试位 700")
    go("后梭车X轴", pt("后梭车.测试位", BACK_TEST))
    if not running() then return end

    step("前梭车 → 交接位 300")
    go("前梭车X轴", pt("前梭车.交接位", FRONT_HAND))
    if not running() then return end

    step("后梭车 → 交接位 900")
    go("后梭车X轴", pt("后梭车.交接位", BACK_HAND))
end

while running() do
    if boxget("SafeOk") == 1 or boxget("仿真.演示") == 1 then
        run_cycle()
        boxinc("循环计数.机构3_梭车", 1)
        pause(PERIOD)
    else
        step("等待：未安全（等演示节拍或安全扫描）")
        pause(PERIOD)
    end
end
