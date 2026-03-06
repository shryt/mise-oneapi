package.path = package.path .. ";./?.lua;./?/init.lua;./lib/?.lua"
local version = require("lib.version")

local parts = version.parse("2025.3.1")
assert(#parts == 3, "should parse into 3 parts")
assert(parts[1] == 2025, "first part should be 2025")
assert(parts[2] == 3, "second part should be 3")
assert(parts[3] == 1, "third part should be 1")

local wildcard_parts = version.parse("2025.2.x")
assert(wildcard_parts[3] == -1, "wildcard x should map to -1")

assert(version.compare("2025.3.1", "2024.2.1") == 1, "comparison greater-than should work")
assert(version.compare("2024.2.1", "2025.3.1") == -1, "comparison less-than should work")
assert(version.compare("2025.3.1", "2025.3.1") == 0, "comparison equality should work")
assert(version.compare("2025.2.0", "2025.2.x") == 0, "wildcard comparison should match")

assert(version.is_valid_oneapi_version("2025.3.1"), "2025.3.1 should be valid")
assert(not version.is_valid_oneapi_version("2019.0.0"), "2019.0.0 should be invalid")
assert(not version.is_valid_oneapi_version("2100.0.0"), "2100.0.0 should be invalid")

local sorted = version.sort_descending({ "2024.2.1", "2025.3.1", "2025.1.0", "2023.0.0" })
assert(sorted[1] == "2025.3.1", "latest should be first in sorted list")
assert(sorted[#sorted] == "2023.0.0", "oldest should be last in sorted list")
assert(version.get_latest({ "2024.2.1", "2025.3.1", "2025.1.0" }) == "2025.3.1", "latest helper should work")

assert(version.match("2025.3.1", ">= 2024.0.0"), "constraint >= should work")
assert(not version.match("2024.3.1", ">= 2025.0.0"), "constraint >= should reject older versions")
assert(version.match("2025.3.1", "== 2025.3.1"), "constraint == should match exact")
assert(not version.match("2025.3.0", "== 2025.3.1"), "constraint == should reject others")
