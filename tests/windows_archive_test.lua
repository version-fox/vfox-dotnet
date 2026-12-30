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

local base = "https://builds.dotnet.microsoft.com/dotnet/release-metadata/"
local releases = base .. "11.0/releases.json"
local index = {
    ["releases-index"] = {
        { ["channel-version"] = "11.0", ["releases.json"] = releases },
    },
}

-- .NET 11 lists the tarball before the zip for the same Windows RID.
local sdk = "https://example.invalid/dotnet-sdk-11.0.101-win-x64"
local channel = {
    ["release-type"] = "sts",
    releases = {
        {
            ["release-version"] = "11.0.1",
            sdk = {
                version = "11.0.101",
                files = {
                    { rid = "win-x64", url = sdk .. ".tar.gz", hash = "tar-hash" },
                    { rid = "win-x64", url = sdk .. ".zip", hash = "zip-hash" },
                },
            },
        },
    },
}

local plugin = test.load({
    os = "windows",
    arch = "amd64",
    http = function(request)
        if request.url == base .. "releases-index.json" then
            return { status_code = 200, body = json.encode(index) }
        elseif request.url == releases then
            return { status_code = 200, body = json.encode(channel) }
        end
        return { status_code = 404, body = "" }
    end,
})

for _, version in ipairs({ "11.0.1", "latest" }) do
    local release = plugin:PreInstall({ version = version })
    assert(release.url == sdk .. ".zip", "url: " .. tostring(release.url))
    assert(release.sha512 == "zip-hash", "sha512: " .. tostring(release.sha512))
end

print("PASS: Windows selects the SDK zip and its checksum even when the tarball comes first")
