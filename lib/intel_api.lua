local intel_api = {}
local version_mod = require("lib.version")

local TOOL_PAGES = {
  basekit = "https://www.intel.com/content/www/us/en/developer/tools/oneapi/base-toolkit-download.html",
  hpckit = "https://www.intel.com/content/www/us/en/developer/tools/oneapi/hpc-toolkit-download.html",
}

local CATALOG = {
  basekit = {
    ["2025.3.1"] = { release_date = "2026-01-22", sha384 = "8c9c64f68b3810f709b0bb159fc563c697cdc1eea704c6260e7009384e0859ad45be639e8883ffbff8d4219f585e0e35" },
    ["2024.2.1"] = { release_date = "2024-11-20" },
    ["2024.2.0"] = { release_date = "2024-11-13" },
  },
  hpckit = {
    ["2025.3.1"] = { release_date = "2026-01-22" },
    ["2024.2.1"] = { release_date = "2024-11-20" },
    ["2024.2.0"] = { release_date = "2024-11-13" },
  },
}

local function to_underscore_version(v)
  return (string.gsub(v, "\.", "_"))
end

local function year_of_version(v)
  return string.sub(v, 1, 4)
end

function intel_api.normalize_os_type(os_type)
  local value = string.lower(os_type or "")
  if value == "windows" then
    return "windows"
  end
  if value == "linux" then
    return "linux"
  end
  if value == "darwin" or value == "macos" then
    return "darwin"
  end
  return "unknown"
end

function intel_api.get_supported_tools()
  return { "basekit", "hpckit" }
end

function intel_api.is_supported_tool(tool)
  return CATALOG[tool] ~= nil
end

local function scrape_latest_version(tool)
  local ok_http, http = pcall(require, "http")
  if not ok_http then
    return nil
  end

  local page = TOOL_PAGES[tool]
  if not page then
    return nil
  end

  local resp = http.get({ url = page })
  if not resp or resp.status_code ~= 200 then
    return nil
  end

  local latest = string.match(resp.body, "Version%s*([0-9]+%.[0-9]+%.[0-9]+)")
  if latest and version_mod.is_valid_oneapi_version(latest) then
    return latest
  end
  return nil
end

function intel_api.get_available_versions(tool)
  if not intel_api.is_supported_tool(tool) then
    return {}
  end

  local result = {}
  for ver, _ in pairs(CATALOG[tool]) do
    if version_mod.is_valid_oneapi_version(ver) then
      table.insert(result, ver)
    end
  end

  local latest = scrape_latest_version(tool)
  if latest then
    local found = false
    for _, v in ipairs(result) do
      if v == latest then
        found = true
        break
      end
    end
    if not found then
      table.insert(result, latest)
    end
  end

  return result
end

function intel_api.get_version_info(tool, version_str)
  if not intel_api.is_supported_tool(tool) then
    return nil
  end
  return CATALOG[tool][version_str]
end

local function build_filename(tool, version_str, os_type)
  local ver = to_underscore_version(version_str)
  local year = year_of_version(version_str)
  local prefix = tool == "basekit" and "BaseKit" or "HPCKit"

  if os_type == "windows" then
    return "w_" .. prefix .. "_Complete_" .. ver .. ".exe"
  end
  if os_type == "linux" then
    return "l_" .. prefix .. "_p_" .. ver .. "_" .. year .. ".sh"
  end
  return nil
end

local function try_extract_download_url_from_page(tool, version_str, filename)
  local ok_http, http = pcall(require, "http")
  if not ok_http then
    return nil
  end

  local page = TOOL_PAGES[tool]
  if not page then
    return nil
  end

  local resp = http.get({ url = page })
  if not resp or resp.status_code ~= 200 then
    return nil
  end

  local escaped_filename = string.gsub(filename, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")

  for url in string.gmatch(resp.body, "https://registrationcenter%-download%.intel%.com[^\"'%s]+") do
    if string.find(url, escaped_filename) then
      return url
    end
  end

  local underscored = to_underscore_version(version_str)
  for url in string.gmatch(resp.body, "https://registrationcenter%-download%.intel%.com[^\"'%s]+") do
    if string.find(url, underscored, 1, true) then
      return url
    end
  end

  return nil
end

local function fallback_url(version_str, filename)
  return "https://registrationcenter-download.intel.com/download/id/" .. version_str .. "/" .. filename
end

function intel_api.get_artifact(tool, version_str, os_type)
  if not intel_api.is_supported_tool(tool) then
    return nil
  end

  if not version_mod.is_valid_oneapi_version(version_str) then
    return nil
  end

  if os_type == "darwin" or os_type == "unknown" then
    return nil
  end

  local filename = build_filename(tool, version_str, os_type)
  if not filename then
    return nil
  end

  local url = try_extract_download_url_from_page(tool, version_str, filename)
  if not url then
    url = fallback_url(version_str, filename)
  end

  local version_info = intel_api.get_version_info(tool, version_str) or {}

  return {
    filename = filename,
    url = url,
    sha384 = version_info.sha384,
  }
end

return intel_api
