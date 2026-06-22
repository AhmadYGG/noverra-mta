Economy = {}

function Economy.getCash(player)
    return getElementData(player, "char:cash") or 0
end

function Economy.getBank(player)
    return getElementData(player, "char:bank") or 0
end

function Economy.addCash(player, amount, reason)
    local charId = Util.getCharacterId(player)
    if not charId then return false end
    local before = Economy.getCash(player)
    local after = before + amount
    if after > getConfig("economy").maxCash then after = getConfig("economy").maxCash end
    setElementData(player, "char:cash", after)
    Util.logEconomy(charId, ECONOMY_TYPES[reason] or "income", amount, before, after, reason)
    if amount > 0 then
        Util.sendMessage(player, "economy", string.format("+%s %d (%s)", getConfig("economy").currency, amount, reason or "income"))
    end
    Logger.debug("ECO", "Char %d cash +%d (%s)", charId, amount, reason or "?")
    return after
end

function Economy.removeCash(player, amount, reason)
    local charId = Util.getCharacterId(player)
    if not charId then return false end
    local before = Economy.getCash(player)
    if before < amount then return false end
    local after = before - amount
    setElementData(player, "char:cash", after)
    Util.logEconomy(charId, ECONOMY_TYPES[reason] or "expense", -amount, before, after, reason)
    Util.sendMessage(player, "economy", string.format("-%s %d (%s)", getConfig("economy").currency, amount, reason or "expense"))
    Logger.debug("ECO", "Char %d cash -%d (%s)", charId, amount, reason or "?")
    return after
end

function Economy.addBank(player, amount, reason)
    local charId = Util.getCharacterId(player)
    if not charId then return false end
    local before = Economy.getBank(player)
    local after = before + amount
    if after > getConfig("economy").maxBank then after = getConfig("economy").maxBank end
    setElementData(player, "char:bank", after)
    Util.logEconomy(charId, ECONOMY_TYPES[reason] or "bank_income", amount, before, after, reason)
    EventBus.emit(EventBus.EVENTS.ECO_BANK_ADD, player, amount, after)
    return after
end

function Economy.removeBank(player, amount, reason)
    local charId = Util.getCharacterId(player)
    if not charId then return false end
    local before = Economy.getBank(player)
    if before < amount then return false end
    local after = before - amount
    setElementData(player, "char:bank", after)
    Util.logEconomy(charId, ECONOMY_TYPES[reason] or "bank_expense", -amount, before, after, reason)
    EventBus.emit(EventBus.EVENTS.ECO_BANK_REMOVE, player, amount, after)
    return after
end

function Economy.transferCash(from, to, amount)
    local charId = Util.getCharacterId(from)
    local targetId = Util.getCharacterId(to)
    if not charId or not targetId then
        Util.sendMessage(from, "error", "Invalid transaction.")
        return false
    end
    if Economy.getCash(from) < amount then
        Util.sendMessage(from, "error", "Insufficient cash.")
        return false
    end
    if amount <= 0 then
        Util.sendMessage(from, "error", "Invalid amount.")
        return false
    end
    Economy.removeCash(from, amount, "transfer_sent")
    Economy.addCash(to, amount, "transfer_received")
    Util.sendMessage(from, "economy", string.format("Sent %s%d to %s", getConfig("economy").currency, amount, Util.getCharacterName(to)))
    Util.sendMessage(to, "economy", string.format("Received %s%d from %s", getConfig("economy").currency, amount, Util.getCharacterName(from)))
    EventBus.emit(EventBus.EVENTS.ECO_TRANSFER, from, to, amount)
    Logger.info("ECO", "Transfer: %d -> %d ($%d)", charId, targetId, amount)
    return true
end

function Economy.deposit(player, amount)
    local cash = Economy.getCash(player)
    if cash < amount then
        Util.sendMessage(player, "error", "Not enough cash.")
        return false
    end
    Economy.removeCash(player, amount, "deposit")
    Economy.addBank(player, amount, "deposit")
    Util.sendMessage(player, "economy", string.format("Deposited %s%d", getConfig("economy").currency, amount))
    return true
end

function Economy.withdraw(player, amount)
    local bank = Economy.getBank(player)
    if bank < amount then
        Util.sendMessage(player, "error", "Not enough in bank.")
        return false
    end
    Economy.removeBank(player, amount, "withdraw")
    Economy.addCash(player, amount, "withdraw")
    Util.sendMessage(player, "economy", string.format("Withdrew %s%d", getConfig("economy").currency, amount))
    return true
end

function Economy.balance(player)
    local cash = Economy.getCash(player)
    local bank = Economy.getBank(player)
    Util.sendMessage(player, "info", string.format("Cash: %s%d | Bank: %s%d", getConfig("economy").currency, cash, getConfig("economy").currency, bank))
end

function Economy.payday(player)
    local charId = Util.getCharacterId(player)
    if not charId then return false end
    local job = getElementData(player, "char:job") or 0
    local rank = getElementData(player, "char:job_rank") or 1
    local jobs = getConfig("jobs").types
    local salary = 0
    for _, j in ipairs(jobs) do
        if j.id == job then salary = j.salary; break end
    end
    if salary > 0 then
        salary = salary + (rank - 1) * 50
        Economy.addCash(player, salary, "job_salary")
        Util.sendMessage(player, "job", string.format("Payday: +%s%d (Rank %d)", getConfig("economy").currency, salary, rank))
        EventBus.emit(EventBus.EVENTS.ECO_PAYDAY, player, salary)
    end
    return salary
end