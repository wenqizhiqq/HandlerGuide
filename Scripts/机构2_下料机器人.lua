-- ============================================================================
--  机构2_下料机器人（对应 3D 图纸分组 g04 · UNLOADER ROBOT）
--  绑定：下料X轴 / 下料Y轴 / 下料吸嘴1..8Z轴 / 右下料吸真空·破真空·真空开关
--  一条流程 = 一条线程 = 一个独立 Lua 状态；循环条件必须写 running()。
--
--  动作（与 3D 图纸同一套点位）：
--      取料位 X620 → 吸嘴下压 → 抽真空 → 抬起 → 出料位 X880 → 下压 → 破真空
--      → 抬起 → 回停放位 X900
-- ============================================================================

local OWNER  = 42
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

local function nozzles(z)
    for i = 1, 8 do go("下料吸嘴" .. i .. "Z轴", z) end
end

local function run_cycle()
    if not take("ARM_U", OWNER) then
        step("让行：ARM_U 被占用")
        pause(PERIOD)
        return
    end

    -- ① 走到取料位（梭车交接到测试位后停在这里）
    step("下料机器人 → 取料位 620")
    go("下料X轴", pt("下料.取料X", 620))
    go("下料Y轴", pt("下料.取料Y", 0))

    -- ② 2×4 吸嘴组下压取料
    step("下料吸嘴下压取料")
    nozzles(pt("下料.取料Z", 5))
    writeout("右下料吸真空", 1)
    pause(120)

    -- ③ 抬起 → 搬到出料位（出料盘 / Auto 塔）
    step("下料机器人 → 出料位 880")
    nozzles(pt("下料.抬起Z", 30))
    go("下料X轴", pt("下料.放料X", 880))
    nozzles(pt("下料.放料Z", 5))

    -- ④ 破真空放料 → 抬起 → 回停放位
    step("破真空放料")
    writeout("右下料吸真空", 0)
    writeout("右下料破真空", 1)
    pause(120)
    writeout("右下料破真空", 0)
    nozzles(pt("下料.抬起Z", 30))

    step("下料机器人回停放位")
    go("下料X轴", pt("下料.停放X", 900))
    give("ARM_U", OWNER)
end

while running() do
    if boxget("SafeOk") == 1 or boxget("仿真.演示") == 1 then
        run_cycle()
        boxinc("循环计数.机构2_下料机器人", 1)
    else
        step("等待：未安全（等演示节拍或安全扫描）")
        pause(PERIOD)
    end
end
