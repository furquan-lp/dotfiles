-- Light/dark colorscheme that follows the desktop.
--
-- theme-switch (~/.local/bin/theme-switch, run by a systemd timer at 06:00 and
-- 18:00) writes "dark" or "light" to $XDG_STATE_HOME/theme-switch/mode. That
-- file is read at startup and watched afterwards, so running instances switch
-- live. Without it, the time of day decides (dark from 18:00 to 06:00).
local M = {}

local themes = { dark = "kanagawa-wave", light = "gruvbox" }

local state_dir =
	vim.fs.joinpath(vim.env.XDG_STATE_HOME or vim.fs.joinpath(vim.env.HOME, ".local/state"), "theme-switch")
local mode_file = vim.fs.joinpath(state_dir, "mode")

local applied -- g:colors_name as set by our last apply (kanagawa-wave sets "kanagawa")
local watcher

-- "dark"/"light" from the mode file, nil if missing
local function file_mode()
	local f = io.open(mode_file, "r")
	if not f then
		return nil
	end
	local value = f:read("*l")
	f:close()
	return themes[value] and value or nil
end

local function clock_mode()
	local hour = tonumber(os.date("%H"))
	return (hour >= 18 or hour < 6) and "dark" or "light"
end

local function apply(mode)
	-- Before :colorscheme: kanagawa-wave doesn't set 'background' itself
	vim.o.background = mode
	vim.cmd.colorscheme(themes[mode])
	applied = vim.g.colors_name
end

local function watch()
	if watcher then
		return
	end
	-- Watch the directory, not the file: theme-switch replaces it by rename
	vim.fn.mkdir(state_dir, "p")
	watcher = vim.uv.new_fs_event()
	if not watcher then
		return
	end
	watcher:start(state_dir, {}, function(err, filename)
		if err or filename ~= "mode" then
			return
		end
		vim.schedule(function()
			local mode = file_mode()
			-- Leave a colorscheme picked by hand alone
			if mode and vim.g.colors_name == applied and vim.o.background ~= mode then
				apply(mode)
			end
		end)
	end)
end

--- Whether theme-switch has recorded a mode on this machine.
function M.has_mode()
	return file_mode() ~= nil
end

--- Apply the current light/dark colorscheme and follow theme-switch changes.
--- @param opts? { dark?: string, light?: string } colorscheme for each mode
function M.setup(opts)
	themes = vim.tbl_extend("force", themes, opts or {})
	apply(file_mode() or clock_mode())
	watch()
end

return M
