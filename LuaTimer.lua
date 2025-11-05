LuaTimer = {}
LuaTimer.timers = {}
LuaTimer.nextId = 0

local function terminalAvailable()
    if type(io.popen) ~= "function" then
        return false
    end
    local test
    if package.config:sub(1,1) == "\\" then
        local f = io.popen("echo test 2>NUL")
        if f then
            test = f:read("*a")
            f:close()
        end
    else
        local f = io.popen("echo test 2>/dev/null")
        if f then
            test = f:read("*a")
            f:close()
        end
    end
    return test ~= nil and test:match("test") ~= nil
end

LuaTimer.osExecuteSupported = terminalAvailable()

local function getTime()
    return os.clock() * 1000
end

local function sleep(ms)
    if LuaTimer.osExecuteSupported then
        if package.config:sub(1,1) == "\\" then
            os.execute("ping -n " .. math.floor(ms/1000 + 1) .. " localhost > NUL")
        else
            os.execute("sleep " .. ms/1000)
        end
    else
        print("TERMINAL ISNT AVAILABLE.. CPU BUSY WAIT METHOD WILL BE USED")
        local t0 = getTime()
        while getTime() - t0 < ms do end
    end
end

function LuaTimer:schedule(func, delay)
    LuaTimer.nextId = LuaTimer.nextId + 1
    local id = LuaTimer.nextId
    LuaTimer.timers[id] = { func = func, delay = delay, repeatCount = 1, lastTime = getTime() }
    return id
end

function LuaTimer:scheduleTimer(func, delay, count)
    LuaTimer.nextId = LuaTimer.nextId + 1
    local id = LuaTimer.nextId
    LuaTimer.timers[id] = { func = func, delay = delay, repeatCount = count, lastTime = getTime() }
    return id
end

function LuaTimer:cancel(id)
    LuaTimer.timers[id] = nil
end

function LuaTimer:cancelAll()
    LuaTimer.timers = {}
end

function LuaTimer:onTick()
    local now = getTime()
    for id, timer in pairs(LuaTimer.timers) do
        if now - timer.lastTime >= timer.delay then
            local success, err = pcall(timer.func)
            if not success then
                print("Timer error:", err)
            end
            timer.lastTime = now
            if timer.repeatCount > 0 then
                timer.repeatCount = timer.repeatCount - 1
                if timer.repeatCount == 0 then
                    LuaTimer.timers[id] = nil
                end
            end
        end
    end
end

while true do
    LuaTimer:onTick()
    sleep(1)
end
