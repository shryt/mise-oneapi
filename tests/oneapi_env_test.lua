package.path = package.path .. ";./?.lua;./?/init.lua;./lib/?.lua"

local oneapi_env = require("lib.oneapi_env")

local base_env = oneapi_env.build_env("basekit", "/tmp/oneapi", "linux")
assert(#base_env > 0, "basekit env should not be empty")

local has_root = false
for _, item in ipairs(base_env) do
  if item.key == "ONEAPI_ROOT" then
    has_root = true
    break
  end
end
assert(has_root, "ONEAPI_ROOT should be present")

local hpc_env = oneapi_env.build_env("hpckit", "C:\\oneapi", "windows")
local has_mpi_path = false
for _, item in ipairs(hpc_env) do
  if item.key == "PATH" and string.find(item.value, "mpi") ~= nil then
    has_mpi_path = true
    break
  end
end
assert(has_mpi_path, "hpckit should include mpi path entries")
