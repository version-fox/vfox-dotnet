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

local util = require("util")

--- Report the native hosting folder of the .NET SDK for `vfox include-path dotnet`
--- and `vfox lib-path dotnet`. Runtime-only installs ship no host pack.
--- @param ctx { path: string, version: string }
function PLUGIN:Paths(ctx)
    if not ctx.version or ctx.version:match("%-runtime$") or ctx.version:match("%-aspnetcore$") then
        return nil
    end
    local rid = util:getOsTypeAndArch().rid
    local native = ctx.path
        .. "/packs/Microsoft.NETCore.App.Host."
        .. rid
        .. "/"
        .. ctx.version
        .. "/runtimes/"
        .. rid
        .. "/native"
    local header = io.open(native .. "/nethost.h", "rb")
    if not header then
        return nil
    end
    header:close()
    return { paths = { include = native, lib = native } }
end
