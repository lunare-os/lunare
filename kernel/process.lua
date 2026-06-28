PROCESS_STATE = {
    RUNNING = 1,
    INTERRUPTABLE = 2,
    UNINTERRUPTABLE = 3,
    STOPPED = 0,
    ZOMBIE = -1,
    DEAD = -2,
}

Process = {}

function Process:new(pid, ppid, func)
    if pid == 1 and ppid ~= 0 then
        error("PID 1 must be child of the PID 0 (Kernel)")
    end
    local coro
    if type(func) == "function" then
        coro = coroutine.create(func)
    else
        coro = func
    end
    local o = { pid = pid, ppid = ppid, state = PROCESS_STATE.RUNNING, coro = coro, children = {}, exit_code = nil }
    self.__index = self
    setmetatable(o, self)
    return o
end

function Process:yield()
    if self.state ~= PROCESS_STATE.RUNNING then
        return true
    end
    ok, err_msg = coroutine.resume(self.coro)
    if not ok then
        self.state = PROCESS_STATE.STOPPED
    end
    if err_msg then
        error(err_msg)
    else
        return false
    end
    return true
end
