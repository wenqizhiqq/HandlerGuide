-- ============================================================================
--  机构1_上料机器人（对应 3D 图纸分组 g03 · LOADER ROBOT）
--  绑定：上料X轴 / 上料Y轴 / 上料吸嘴1..8Z轴 / 左上料吸真空·破真空·真空开关
--  一条流程 = 一条线程 = 一个独立 Lua 状态；循环条件必须写 running()，
--  否则停止请求杀不掉当前这一圈（NLua 状态不能从外部强杀）。
--  软限位 / 急停 / 门禁 / 气压都在 C# 的安全层里，脚本只能被拒绝
--  （moveabs 返回 false，原因看 lasterr()），不能绕过。
--
--  动作（与 3D 图纸同一套点位）：
--      取料位 X200 → 吸嘴下压 → 抽真空 → 抬起 → 放料位 X620 → 下压 → 破真空
--      → 抬起 → 回停放位 X0
-- ============================================================================

local OWNER  = 41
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
    for i = 1, 8 do go("上料吸嘴" .. i .. "Z轴", z) end
end

local function run_cycle()
    if not take("ARM_X", OWNER) then
        step("让行：ARM_X 被占用")
        pause(PERIOD)
        return
    end

    -- ① 走到取料位（上方那条料盘 / 上料位料盘）
    step("上料机器人 → 取料位 200")
    go("上料X轴", pt("上料.取料X", 200))
    go("上料Y轴", pt("上料.取料Y", 0))

    -- ② 2×4 吸嘴组下压取料，逐路真空建立
    step("上料吸嘴下压取料")
    nozzles(pt("上料.取料Z", 5))
    writeout("左上料吸真空", 1)
    pause(120)

    -- ③ 抬起 → 搬到放料位（梭车交接位）
    step("上料机器人 → 放料位 620")
    nozzles(pt("上料.抬起Z", 30))
    go("上料X轴", pt("上料.放料X", 620))
    nozzles(pt("上料.放料Z", 5))

    -- ④ 破真空放料 → 抬起 → 回停放位
    step("破真空放料")
    writeout("左上料吸真空", 0)
    writeout("左上料破真空", 1)
    pause(120)
    writeout("左上料破真空", 0)
    nozzles(pt("上料.抬起Z", 30))

    step("上料机器人回停放位")
    go("上料X轴", pt("上料.停放X", 0))
    give("ARM_X", OWNER)
end

while running() do
    if boxget("SafeOk") == 1 or boxget("仿真.演示") == 1 then
        run_cycle()
        boxinc("循环计数.机构1_上料机器人", 1)
    else
        step("等待：未安全（等演示节拍或安全扫描）")
        pause(PERIOD)
    end
end
