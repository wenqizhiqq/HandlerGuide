-- ============================================================================
--  机构4_料盘塔（对应 3D 图纸分组 g01 · MANUAL STACKER）
--  绑定：进料仓Z轴 / 进料仓Y轴 + 搬运X轴（料盘搬运臂只走 X）
--
--  动作（与 3D 图纸同一套点位）：
--      进料仓 Z 升到取盘面 500 → 搬运臂走到盘位 → 取一张空盘 → 放回料盘塔
--      → 进料仓降到换盘位 475
-- ============================================================================

local OWNER  = 44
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
    while running() and t < (ms or 5000) do
        if inpos(axis) then return true end
        pause(20)
        t = t + 20
    end
    return inpos(axis)
end

local Z_WORK = 500      -- 取盘面（顶层 Tray 在取料高度）
local Z_CHG  = 475      -- 换盘高度
local ARM_FEED = 120    -- 搬运臂在料盘塔下方的 X
local ARM_OUT  = 874    -- 搬运臂在出空盘位的 X

local function run_cycle()
    step("料盘塔 → 升到取盘面 500")
    go("进料仓Z轴", pt("进料仓.取盘Z", Z_WORK))

    step("搬运臂 → 料盘塔取盘")
    go("搬运X轴", pt("搬运.料盘塔X", ARM_FEED))
    pause(150)

    step("搬运臂 → 出空盘位")
    go("搬运X轴", pt("搬运.出空盘X", ARM_OUT))
    pause(150)

    step("料盘塔 → 降到换盘位 475")
    go("进料仓Z轴", pt("进料仓.换盘Z", Z_CHG))
    go("搬运X轴", pt("搬运.停放X", ARM_FEED))
end

while running() do
    if boxget("SafeOk") == 1 or boxget("仿真.演示") == 1 then
        run_cycle()
        boxinc("循环计数.机构4_料盘塔", 1)
        pause(PERIOD)
    else
        step("等待：未安全（等演示节拍或安全扫描）")
        pause(PERIOD)
    end
end
