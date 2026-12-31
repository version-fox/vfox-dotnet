-- Copyright 2026 Han Li and contributors
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--   http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

local test = require("vfox.test")
local plugin = test.load({ os = "linux", arch = "amd64" })
local util = require("util")

local root = "/tmp/dotnet-sdk"
local function call(version, existing)
    local real_open = io.open
    io.open = function(path, mode)
        if existing[path] then
            return { close = function() end }
        end
        return real_open(path, mode)
    end
    local ok, result = pcall(function()
        return plugin:Paths({ path = root, version = version })
    end)
    io.open = real_open
    if not ok then
        error(result)
    end
    return result
end

local linux_native = root .. "/packs/Microsoft.NETCore.App.Host.linux-x64/10.0.0/runtimes/linux-x64/native"
local linux = call("10.0.0", { [linux_native .. "/nethost.h"] = true })
assert(linux ~= nil and linux.paths.include == linux_native and linux.paths.lib == linux_native)
assert(call("10.0.0", {}) == nil)
assert(call("10.0.0-runtime", { [linux_native .. "/nethost.h"] = true }) == nil)

local original = util.getOsTypeAndArch
util.getOsTypeAndArch = function()
    return { rid = "win-x64" }
end
local win_native = root .. "/packs/Microsoft.NETCore.App.Host.win-x64/10.0.0/runtimes/win-x64/native"
local win = call("10.0.0", { [win_native .. "/nethost.h"] = true })
assert(win ~= nil and win.paths.include == win_native and win.paths.lib == win_native)
util.getOsTypeAndArch = function()
    return { rid = "osx-arm64" }
end
local mac_native = root .. "/packs/Microsoft.NETCore.App.Host.osx-arm64/10.0.0/runtimes/osx-arm64/native"
local mac = call("10.0.0", { [mac_native .. "/nethost.h"] = true })
assert(mac ~= nil and mac.paths.include == mac_native and mac.paths.lib == mac_native)
util.getOsTypeAndArch = original

print("PASS: Paths returns the native hosting folder for each SDK platform")
