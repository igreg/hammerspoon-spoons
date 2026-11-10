--- === ReloadOnChange ===
---
--- Reloads the Hammerspoon configuration when the content of a watched file changes.
---
--- The ReloadConfiguration spoon reloads on every filesystem event, so saving a file
--- without changing it, or an update to an unrelated file such as `.DS_Store`, also
--- triggers a reload. This spoon keeps a copy of each watched file's content and only
--- reloads when a changed file's content differs from that copy.
---
--- Download: [https://github.com/igreg/hammerspoon-spoons/raw/main/Spoons/ReloadOnChange.spoon.zip](https://github.com/igreg/hammerspoon-spoons/raw/main/Spoons/ReloadOnChange.spoon.zip)

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "ReloadOnChange"
obj.version = "1.0"
obj.author = "igreg"
obj.homepage = "https://github.com/igreg/hammerspoon-spoons"
obj.license = "MIT - https://opensource.org/licenses/MIT"

--- ReloadOnChange.watch_paths
--- Variable
--- List of directories or files to watch. Defaults to `{ hs.configdir }`.
obj.watch_paths = { hs.configdir }

--- ReloadOnChange.file_pattern
--- Variable
--- Lua pattern that a file's path must match to be watched. Defaults to `"%.lua$"`.
obj.file_pattern = "%.lua$"

--- ReloadOnChange.logger
--- Variable
--- Logger object used within the Spoon. Can be accessed to set the default log level for the messages coming from the Spoon.
obj.logger = hs.logger.new("ReloadOnChange")

local function readFile(path)
	local file = io.open(path, "rb")
	if not file then
		return nil
	end
	local content = file:read("a")
	file:close()
	return content
end

local function canonicalPath(path)
	return hs.fs.pathToAbsolute(path) or path
end

function obj:_snapshot(path)
	local mode = hs.fs.attributes(path, "mode")
	if mode == "directory" then
		for entry in hs.fs.dir(path) do
			if entry ~= "." and entry ~= ".." then
				self:_snapshot(path .. "/" .. entry)
			end
		end
	elseif mode == "file" and path:match(self.file_pattern) then
		self._contents[canonicalPath(path)] = readFile(path)
	end
end

function obj:_onChange(paths)
	for _, path in ipairs(paths) do
		if path:match(self.file_pattern) and readFile(path) ~= self._contents[canonicalPath(path)] then
			self.logger.i("Content changed, reloading: " .. path)
			hs.reload()
			return
		end
	end
end

--- ReloadOnChange:start()
--- Method
--- Takes a copy of every watched file's content and starts watching for changes
---
--- Parameters:
---  * None
---
--- Returns:
---  * The ReloadOnChange object
function obj:start()
	self:stop()
	self._contents = {}
	self._watchers = {}
	for _, path in ipairs(self.watch_paths) do
		self:_snapshot(path)
		local watcher = hs.pathwatcher.new(path, function(paths)
			self:_onChange(paths)
		end)
		table.insert(self._watchers, watcher:start())
	end
	return self
end

--- ReloadOnChange:stop()
--- Method
--- Stops watching for changes
---
--- Parameters:
---  * None
---
--- Returns:
---  * The ReloadOnChange object
function obj:stop()
	for _, watcher in ipairs(self._watchers or {}) do
		watcher:stop()
	end
	self._watchers = nil
	self._contents = nil
	return self
end

--- ReloadOnChange:bindHotkeys(mapping)
--- Method
--- Binds hotkeys for ReloadOnChange
---
--- Parameters:
---  * mapping - A table containing hotkey modifier/key details for the following items:
---   * reloadConfiguration - Reloads the configuration immediately, whether or not anything changed
---
--- Returns:
---  * The ReloadOnChange object
function obj:bindHotkeys(mapping)
	hs.spoons.bindHotkeysToSpec({ reloadConfiguration = hs.reload }, mapping)
	return self
end

return obj
