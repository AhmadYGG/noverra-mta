Jobs = {}

function Jobs.start(source, jobType)
    local charId = getCharacterId(source)
    if not charId then return false end
    if jobType == JOB_TYPES.UNEMPLOYED then
        setElementData(source, "char:job", 0)
        setElementData(source, "char:job_rank", 0)
        db.exec("UPDATE characters SET job = 0, job_rank = 0 WHERE id = ?", charId)
        sendMessage(source, "info", "Kamu sekarang menganggur.")
        return true
    end
    local existing = getElementData(source, "char:job") or 0
    if existing > 0 then
        sendMessage(source, "error", "Kamu sudah memiliki pekerjaan. Gunakan /quitjob.")
        return false
    end
    setElementData(source, "char:job", jobType)
    setElementData(source, "char:job_rank", 1)
    db.exec("UPDATE characters SET job = ?, job_rank = 1 WHERE id = ?", jobType, charId)
    local jobNames = { [1] = "Taksi", [2] = "Mekanik", [3] = "Trucker", [4] = "Nelayan", [5] = "Penebang", [6] = "Penambang", [7] = "Kurir" }
    sendMessage(source, "success", "Kamu mulai bekerja sebagai " .. (jobNames[jobType] or "Pekerja") .. "!")
    EventBus.emit(EventBus.EVENTS.JOB_START, source, jobType)
    return true
end

function Jobs.quit(source)
    local charId = getCharacterId(source)
    if not charId then return false end
    local job = getElementData(source, "char:job") or 0
    if job == 0 then
        sendMessage(source, "error", "Kamu tidak memiliki pekerjaan.")
        return false
    end
    setElementData(source, "char:job", 0)
    setElementData(source, "char:job_rank", 0)
    db.exec("UPDATE characters SET job = 0, job_rank = 0 WHERE id = ?", charId)
    sendMessage(source, "info", "Kamu berhenti dari pekerjaan.")
    EventBus.emit(EventBus.EVENTS.JOB_QUIT, source, job)
    return true
end

function Jobs.completeTask(source, reward)
    local charId = getCharacterId(source)
    if not charId then return false end
    local job = getElementData(source, "char:job") or 0
    if job == 0 then
        sendMessage(source, "error", "Kamu tidak bekerja.")
        return false
    end
    local pay = reward or math.random(50, 200)
    local cash = getElementData(source, "char:cash") or 0
    setElementData(source, "char:cash", cash + pay)
    local exp = getElementData(source, "char:job_rank") or 1
    sendMessage(source, "success", string.format("Tugas selesai! +$%d", pay))
    EventBus.emit(EventBus.EVENTS.JOB_COMPLETE, source, job, pay)
    return true
end

function Jobs.getSalary(source)
    local charId = getCharacterId(source)
    if not charId then return 0 end
    local job = getElementData(source, "char:job") or 0
    local rank = getElementData(source, "char:job_rank") or 1
    local salaries = { [0] = 0, [1] = 200, [2] = 300, [3] = 400, [4] = 250, [5] = 250, [6] = 300, [7] = 200 }
    local base = salaries[job] or 0
    return base + (rank - 1) * 50
end

function Jobs.payday(source)
    local salary = Jobs.getSalary(source)
    if salary > 0 then
        local cash = getElementData(source, "char:cash") or 0
        setElementData(source, "char:cash", cash + salary)
        sendMessage(source, "success", string.format("Gaji: +$%d", salary))
    end
end

addEvent("mochi:job-start", true)
addEventHandler("mochi:job-start", root, function(jobType)
    Jobs.start(client, jobType)
end)

addEvent("mochi:job-quit", true)
addEventHandler("mochi:job-quit", root, function()
    Jobs.quit(client)
end)

addEvent("mochi:job-complete", true)
addEventHandler("mochi:job-complete", root, function(reward)
    Jobs.completeTask(client, reward)
end)
