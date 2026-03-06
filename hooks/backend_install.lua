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

local cmd = require("cmd")
local http = require("http")
local file = require("file")
local intel_api = require("lib.intel_api")

local function mkdir_p(path)
  if RUNTIME.osType == "Windows" then
    cmd.exec('if not exist "' .. path .. '" mkdir "' .. path .. '"')
    return
  end
  cmd.exec('mkdir -p "' .. path .. '"')
end

local function install_command(installer_path, install_path)
  if RUNTIME.osType == "Windows" then
    return '"' .. installer_path .. '" -s -a --silent --eula accept --install-dir="' .. install_path .. '"'
  end

  return 'chmod +x "' .. installer_path .. '" && sh "' .. installer_path .. '" -a --silent --eula accept --install-dir "' .. install_path .. '"'
end

function PLUGIN:BackendInstall(ctx)
  local tool = ctx.tool
  local version = ctx.version
  local install_path = ctx.install_path

  if not tool or tool == "" then
    error("tool is required")
  end
  if not version or version == "" then
    error("version is required")
  end
  if not install_path or install_path == "" then
    error("install_path is required")
  end

  if not intel_api.is_supported_tool(tool) then
    error("unsupported tool: " .. tool)
  end

  local os_type = intel_api.normalize_os_type(RUNTIME.osType)
  local artifact = intel_api.get_artifact(tool, version, os_type)
  if not artifact then
    error("no install artifact for " .. tool .. "@" .. version .. " on " .. os_type)
  end

  mkdir_p(install_path)

  local download_dir = file.join_path(install_path, ".download")
  mkdir_p(download_dir)

  local installer_path = file.join_path(download_dir, artifact.filename)

  http.download_file({ url = artifact.url }, installer_path)

  local command = install_command(installer_path, install_path)
  local result = cmd.exec(command)
  if result and (string.find(string.lower(result), "error", 1, true) or string.find(string.lower(result), "failed", 1, true)) then
    error("installer failed: " .. result)
  end

  return {}
end
