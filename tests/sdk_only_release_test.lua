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
local json = require("json")

local BASE = "https://builds.dotnet.microsoft.com/dotnet/release-metadata/"

-- Microsoft lists 2.1.201 as an SDK-only release in the 2.0 channel.
local function release(version, sdk)
    local url = "https://example.invalid/dotnet-sdk-" .. sdk .. "-linux-x64.tar.gz"
    return {
        ["release-version"] = version,
        sdk = { version = sdk, files = { { rid = "linux-x64", url = url, hash = "hash-" .. sdk } } },
    }
end

local bodies = {
    [BASE .. "releases-index.json"] = json.encode({
        ["releases-index"] = {
            { ["channel-version"] = "2.1", ["releases.json"] = BASE .. "2.1/releases.json" },
            { ["channel-version"] = "2.0", ["releases.json"] = BASE .. "2.0/releases.json" },
        },
    }),
    [BASE .. "2.1/releases.json"] = json.encode({ releases = { release("2.1.30", "2.1.818") } }),
    [BASE .. "2.0/releases.json"] = json.encode({
        releases = { release("2.0.9", "2.1.202"), release("2.1.201", "2.1.201") },
    }),
}

local fetched = {}
local plugin = test.load({
    os = "linux",
    arch = "amd64",
    http = function(request)
        fetched[request.url] = true
        return { status_code = 200, body = assert(bodies[request.url]), headers = {} }
    end,
})

assert(plugin:PreInstall({ version = "2.1" }).version == "2.1.30")
assert(plugin:PreInstall({ version = "2.1.30" }).sha512 == "hash-2.1.818")
assert(not fetched[BASE .. "2.0/releases.json"], "a 2.1 match should not need the 2.0 channel")

local sdk = plugin:PreInstall({ version = "2.1.201" })
assert(sdk.version == "2.1.201")
assert(sdk.url == "https://example.invalid/dotnet-sdk-2.1.201-linux-x64.tar.gz")
assert(sdk.sha512 == "hash-2.1.201")

local listed = {}
for _, info in ipairs(plugin:Available({})) do
    listed[info.version] = true
end
assert(listed[sdk.version], "the SDK-only release should also appear in search")

-- An SDK component version alone (2.1.202 belongs to release 2.0.9) is not a release.
for _, version in ipairs({ "2.1.202", "2.1.999", "2.1.201-runtime" }) do
    local ok, err = pcall(plugin.PreInstall, plugin, { version = version })
    assert(not ok and tostring(err):find("dotnet version " .. version .. " is not available for linux-x64", 1, true))
end

print("PASS: an SDK-only release listed in the 2.0 channel resolves by its exact 2.1 version")
