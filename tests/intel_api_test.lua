package.path = package.path .. ";./?.lua;./?/init.lua;./lib/?.lua"
local intel_api = require("lib.intel_api")

local function run()
  assert(intel_api.is_supported_tool("basekit"), "basekit should be supported")
  assert(intel_api.is_supported_tool("hpckit"), "hpckit should be supported")
  assert(not intel_api.is_supported_tool("oneapi"), "oneapi should not be treated as a single tool")

  local base_versions = intel_api.get_available_versions("basekit")
  assert(#base_versions > 0, "basekit should expose available versions")

  local hpc_versions = intel_api.get_available_versions("hpckit")
  assert(#hpc_versions > 0, "hpckit should expose available versions")

  local base_artifact = intel_api.get_artifact("basekit", "2025.3.1", "windows")
  assert(base_artifact ~= nil, "basekit windows artifact should exist")
  assert(string.find(base_artifact.filename, "BaseKit") ~= nil, "filename should target BaseKit")
  assert(string.find(base_artifact.url, "intel") ~= nil, "artifact URL should target intel host")

  local hpc_artifact = intel_api.get_artifact("hpckit", "2025.3.1", "linux")
  assert(hpc_artifact ~= nil, "hpckit linux artifact should exist")
  assert(string.find(hpc_artifact.filename, "HPCKit") ~= nil, "filename should target HPCKit")

  local darwin_artifact = intel_api.get_artifact("basekit", "2025.3.1", "darwin")
  assert(darwin_artifact == nil, "darwin should currently be unsupported")

  local info = intel_api.get_version_info("basekit", "2025.3.1")
  assert(info ~= nil, "version info should be available")
  assert(info.release_date ~= nil, "version info should include release date")
end

run()
