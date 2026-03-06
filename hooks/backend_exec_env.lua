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
local oneapi_env = require("lib.oneapi_env")

function PLUGIN:BackendExecEnv(ctx)
  local install_path = ctx.install_path
  local tool = ctx.tool

  if not install_path or install_path == "" then
    error("install_path is required")
  end
  if not tool or tool == "" then
    error("tool is required")
  end
  if not intel_api.is_supported_tool(tool) then
    error("unsupported tool: " .. tool)
  end

  local os_type = intel_api.normalize_os_type(RUNTIME.osType)
  local env_vars = oneapi_env.build_env(tool, install_path, os_type)

  return {
    env_vars = env_vars,
  }
end
