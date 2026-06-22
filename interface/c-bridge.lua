--- ============================================================
--- Bridge: Bidirectional Lua ↔ CEF sync
--- ============================================================
Bridge = {}

-- Map: action → { server = "eventName" } or { client = "eventName" } or "close"
--   If "close": hides browser + navigates to about:blank
--   If server: triggers latent server event
--   If client: triggers local client event
--   If native: calls window[fn] directly (no event)

local browsers = {} -- { systemName = browserElement }

-- Inject JS bridge into a browser
function Bridge.inject(browser, actionMap)
    if not isElement(browser) then return end
    local jmap = toJSON(actionMap)
    executeBrowserJavascript(browser, [[
        window.__bridgeMap = ]] .. jmap .. [[;
        window.bridge = {
            emit: function(action) {
                var args = Array.prototype.slice.call(arguments, 1);
                var map = window.__bridgeMap;
                var entry = map && map[action];
                if (!entry) return;
                if (entry === 'close') {
                    document.body.style.display = 'none';
                    window.location = 'about:blank';
                } else if (entry.server) {
                    var pass = [entry.server, 5000, true].concat(args);
                    triggerLatentServerEvent.apply(null, pass);
                } else if (entry.client) {
                    var pass = [entry.client, localPlayer].concat(args);
                    triggerEvent.apply(null, pass);
                } else if (entry.native && typeof window[entry.native] === 'function') {
                    window[entry.native].apply(null, args);
                }
            }
        };
        window.cmd = function() { window.bridge.emit.apply(null, arguments); };
    ]])
end

-- Call a JS function with proper type marshalling
function Bridge.call(browser, fn, ...)
    if not isElement(browser) then return end
    local parts = {}
    for _, v in ipairs({...}) do
        local t = type(v)
        if t == "string" then
            parts[#parts + 1] = "'" .. v:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\n", "\\n"):gsub("\r", "\\r") .. "'"
        elseif t == "number" or t == "boolean" then
            parts[#parts + 1] = tostring(v)
        elseif t == "table" then
            parts[#parts + 1] = toJSON(v)
        else
            parts[#parts + 1] = "null"
        end
    end
    executeBrowserJavascript(browser, fn .. "(" .. table.concat(parts, ",") .. ")")
end

-- Update data (calls window.onBridgeUpdate(data))
function Bridge.update(browser, data)
    Bridge.call(browser, "onBridgeUpdate", data)
end

-- Notify (calls window.onBridgeNotify(type, msg))
function Bridge.notify(browser, mtype, msg)
    Bridge.call(browser, "onBridgeNotify", mtype, msg)
end

-- Register a browser for a system
function Bridge.register(system, browser)
    browsers[system] = browser
end

-- Get browser by system
function Bridge.get(system)
    return browsers[system]
end

-- Unregister
function Bridge.unregister(system)
    browsers[system] = nil
end

-- Create a standard CEF browser
function Bridge.createBrowser(system, url, w, h, actionMap)
    local browser = createBrowser(w or 1280, h or 720, true, true)
    if not browser then return nil end
    addEventHandler("onClientBrowserCreated", browser, function()
        loadBrowserURL(browser, url)
    end, false)
    addEventHandler("onClientBrowserDocumentReady", browser, function(u)
        if u ~= "about:blank" then Bridge.inject(browser, actionMap) end
    end)
    Bridge.register(system, browser)
    return browser
end

-- Destroy and cleanup
function Bridge.destroy(system)
    local browser = browsers[system]
    if browser then
        if isElement(browser) then destroyElement(browser) end
        browsers[system] = nil
    end
end

-- Clean all
function Bridge.destroyAll()
    for sys, _ in pairs(browsers) do Bridge.destroy(sys) end
end

return Bridge
