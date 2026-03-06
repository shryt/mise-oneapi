package.path = package.path .. ";./?.lua;./?/init.lua;./lib/?.lua"

require("metadata")

assert(PLUGIN.name == "oneapi", "plugin name should be oneapi")
assert(string.match(PLUGIN.version, "%d+%.%d+%.%d+") ~= nil, "version should follow semver")
assert(PLUGIN.description ~= nil and PLUGIN.description ~= "", "description should be set")
assert(PLUGIN.author ~= nil and PLUGIN.author ~= "", "author should be set")
assert(PLUGIN.license == "Apache 2.0", "license should be Apache 2.0")
assert(type(PLUGIN.notes) == "table", "notes should be a table")
