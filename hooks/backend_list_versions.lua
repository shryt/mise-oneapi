local function setup_package_path()
  local root = "."
  if RUNTIME and RUNTIME.pluginDirPath then
    root = string.gsub(RUNTIME.pluginDirPath, "\\", "/")
  end

  local extra = {
    root .. "/?.lua",
    root .. "/?/init.lua",
    root .. "/lib/?.lua",
  }

  for _, p in ipairs(extra) do
    if not string.find(package.path, p, 1, true) then
      package.path = package.path .. ";" .. p
    end
  end
end

setup_package_path()

local intel_api = require("lib.intel_api")
local version = require("lib.version")

function PLUGIN:BackendListVersions(ctx)
  local tool = ctx.tool
  if not tool or tool == "" then
    error("tool is required")
  end

  if not intel_api.is_supported_tool(tool) then
    error("unsupported tool: " .. tool)
  end

  local versions = intel_api.get_available_versions(tool)
  if #versions == 0 then
    error("no versions found for tool: " .. tool)
  end

  return {
    versions = version.sort_descending(versions),
  }
end
