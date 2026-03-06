local oneapi_env = {}

local function path_for(os_type, install_path, suffix_windows, suffix_linux)
  if os_type == "windows" then
    return install_path .. "\\" .. suffix_windows
  end
  return install_path .. "/" .. suffix_linux
end

local function append_env(env_vars, key, value)
  table.insert(env_vars, { key = key, value = value })
end

function oneapi_env.build_env(tool, install_path, os_type)
  local env_vars = {
    { key = "ONEAPI_ROOT", value = install_path },
  }

  append_env(env_vars, "PATH", path_for(os_type, install_path, "compiler\\latest\\windows\\bin", "compiler/latest/linux/bin"))
  append_env(env_vars, "PATH", path_for(os_type, install_path, "mkl\\latest\\bin", "mkl/latest/bin"))

  if tool == "hpckit" then
    append_env(env_vars, "PATH", path_for(os_type, install_path, "mpi\\latest\\bin", "mpi/latest/bin"))
    append_env(env_vars, "PATH", path_for(os_type, install_path, "mpi\\latest\\libfabric\\bin", "mpi/latest/libfabric/bin"))
  end

  if os_type == "linux" then
    append_env(env_vars, "LD_LIBRARY_PATH", install_path .. "/compiler/latest/linux/lib")
    append_env(env_vars, "LD_LIBRARY_PATH", install_path .. "/mkl/latest/lib/intel64")
    if tool == "hpckit" then
      append_env(env_vars, "LD_LIBRARY_PATH", install_path .. "/mpi/latest/lib")
      append_env(env_vars, "LD_LIBRARY_PATH", install_path .. "/mpi/latest/libfabric/lib")
    end
  end

  append_env(env_vars, "CMAKE_PREFIX_PATH", path_for(os_type, install_path, "compiler\\latest\\windows", "compiler/latest/linux"))
  append_env(env_vars, "CMAKE_PREFIX_PATH", path_for(os_type, install_path, "mkl\\latest", "mkl/latest"))

  append_env(env_vars, "LIBRARY_PATH", path_for(os_type, install_path, "compiler\\latest\\windows\\lib", "compiler/latest/linux/lib"))
  append_env(env_vars, "LIBRARY_PATH", path_for(os_type, install_path, "mkl\\latest\\lib\\intel64", "mkl/latest/lib/intel64"))

  append_env(env_vars, "CPATH", path_for(os_type, install_path, "compiler\\latest\\windows\\include", "compiler/latest/linux/include"))
  append_env(env_vars, "CPATH", path_for(os_type, install_path, "mkl\\latest\\include", "mkl/latest/include"))

  return env_vars
end

return oneapi_env