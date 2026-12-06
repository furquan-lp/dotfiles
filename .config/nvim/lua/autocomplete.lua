-- Ghost-text autocomplete with pluggable backends.
--
-- Backends:
--   deepseek (default) - DeepSeek V4 Flash via its native FIM endpoint
--       (api.deepseek.com/beta, prompt+suffix); one streaming curl per request.
--   mistral - Codestral via api.mistral.ai/v1/fim/completions; same shape.
--       Runs on a free-tier key, so rate limits (~1 req/s) apply - the 400ms
--       debounce plus one-request-at-a-time keeps us mostly under them, and
--       429s are silently dropped.
--   qwen (experimental) - Qwen3-Coder 480B via OpenRouter's raw completions
--       route, hand-building the PSM fill-in-the-middle prompt
--       (<|fim_prefix|>p<|fim_suffix|>s<|fim_middle|>). Pinned to DeepInfra,
--       the one provider verified to pass FIM tokens through untemplated.
--       The model tends to over-generate past the join point; the shared
--       overlap trimming below the render handles that.
--   claude - the original persistent `claude -p` worker (stream-json in/out,
--       haiku with thinking disabled via MAX_THINKING_TOKENS=0), prompting a
--       chat model with the buffer split at a <CURSOR> marker.
--
-- HTTP backends read API keys from ~/.config/llm/secrets/<name>; if the key
-- file is missing the module falls back to the claude backend (or stays off).
-- Switch at runtime with :ClaudeCompleteBackend {deepseek|mistral|claude}.
--
-- Suggestions stream in as dimmed virtual text at the cursor; any edit,
-- cursor move, or leaving insert mode dismisses them. Only the newest
-- request is honored ("gen" counter). The claude worker is recycled every
-- max_turns completions so its conversation history stays bounded.

local M = {}

local ns = vim.api.nvim_create_namespace("claude_autocomplete")

local config = {
	enabled = false,
	backend = "deepseek",
	debounce_ms = 400,
	accept_key = "<C-l>",
	toggle_key = "<leader>ta",
	model = "haiku", -- claude backend only
	context_before = 60, -- lines of context above the cursor
	context_after = 20, -- lines of context below the cursor
	max_turns = 25, -- recycle the claude worker after this many completions
	max_output_tokens = 160, -- hard cap per suggestion (bounds latency too)
	secrets_dir = vim.fn.expand("~/.config/llm/secrets"),
}

local system_prompt = table.concat({
	"You are an inline code completion engine.",
	"The user message is a code file split at the cursor: everything before",
	"and after <CURSOR> already exists in the buffer and will stay exactly as",
	"it is. Output ONLY the raw text to insert at <CURSOR> - the minimal",
	"insertion that connects the code before the cursor to the code after it.",
	"<CURSOR> is only a position marker, not an HTML tag: it has no closing",
	"tag, and your output must never contain <CURSOR> or </CURSOR>.",
	"NEVER repeat, rewrite, or close code that already appears after <CURSOR>.",
	"Usually the right insertion is the rest of the current line, or a single",
	"line; produce several lines only when the surrounding code clearly calls",
	"for it (e.g. an empty function body). If the code is already complete and",
	"nothing needs inserting, output nothing at all.",
	"No explanation and no commentary. Never wrap the output in markdown",
	"code fences (```), even when completing comments or docstrings -",
	"the output is inserted into the file verbatim.",
	"Match the file's existing indentation style.",
	"Each request is independent; ignore previous requests.",
}, " ")

-- Claude worker state
local job = nil
local turns = 0
local stdout_tail = ""

-- HTTP request state (one streaming curl at a time)
local http_job = nil

-- Request state
local gen = 0 -- bumped on every new request and on invalidation
local in_flight = false -- claude backend only (worker answers serially)
local pending = nil -- newest request queued while the claude worker is busy
local current = nil -- request being answered right now
local accumulated = ""
local timer = nil

local suggestion = nil -- { text, row, col, bufnr }

local secrets = {} -- name -> key (false when the file is missing)

local function get_secret(name)
	if secrets[name] == nil then
		local f = io.open(config.secrets_dir .. "/" .. name, "r")
		if f then
			secrets[name] = vim.trim(f:read("*a"))
			f:close()
		else
			secrets[name] = false
		end
	end
	return secrets[name] or nil
end

-- FIM-endpoint backends. `delta` pulls the streamed text out of one SSE event.
local http_backends = {
	deepseek = {
		url = "https://api.deepseek.com/beta/completions",
		secret = "deepseek",
		body = function(req)
			return {
				model = "deepseek-v4-flash",
				prompt = req.prefix,
				suffix = req.suffix,
				temperature = 0,
				max_tokens = config.max_output_tokens,
				stop = { "\n\n\n" },
				stream = true,
			}
		end,
		delta = function(ev)
			local c = (ev.choices or {})[1]
			return c and c.text
		end,
	},
	mistral = {
		url = "https://api.mistral.ai/v1/fim/completions",
		secret = "mistral-free",
		body = function(req)
			return {
				model = "codestral-2508",
				prompt = req.prefix,
				suffix = req.suffix,
				temperature = 0,
				top_p = 1,
				max_tokens = config.max_output_tokens,
				stop = { "\n\n\n" },
				stream = true,
			}
		end,
		delta = function(ev)
			local c = (ev.choices or {})[1]
			local m = c and (c.delta or c.message)
			return m and m.content
		end,
	},
	qwen = {
		url = "https://openrouter.ai/api/v1/completions",
		secret = "openrouter",
		body = function(req)
			return {
				model = "qwen/qwen3-coder",
				prompt = "<|fim_prefix|>" .. req.prefix .. "<|fim_suffix|>" .. req.suffix .. "<|fim_middle|>",
				temperature = 0,
				max_tokens = config.max_output_tokens,
				stop = { "\n\n\n" },
				stream = true,
				provider = { order = { "deepinfra/turbo" }, allow_fallbacks = false },
				plugins = { { id = "context-compression", enabled = false } },
			}
		end,
		delta = function(ev)
			local c = (ev.choices or {})[1]
			return c and c.text
		end,
	},
}

local function stop_timer()
	if timer then
		vim.fn.timer_stop(timer)
		timer = nil
	end
end

local function stop_http()
	if http_job then
		vim.fn.jobstop(http_job)
		http_job = nil
	end
end

local function stop_worker()
	if job then
		vim.fn.jobstop(job)
		job = nil
	end
	turns = 0
	stdout_tail = ""
	in_flight = false
	pending = nil
	stop_http()
end

local function clear_ghost()
	if suggestion and vim.api.nvim_buf_is_valid(suggestion.bufnr) then
		vim.api.nvim_buf_clear_namespace(suggestion.bufnr, ns, 0, -1)
	end
	suggestion = nil
end

-- Drop the ghost and mark any in-flight response as stale
local function invalidate()
	gen = gen + 1
	clear_ghost()
	stop_http() -- a stale HTTP stream is pure waste; the worker just skips
end

-- <CURSOR> looks like an opening HTML tag, so chat models occasionally
-- "close" it by ending the completion with </CURSOR>, or echo the marker
-- itself. Strip both wherever they appear; a line that was nothing but the
-- marker is dropped entirely. While streaming, also hold back a trailing
-- partial marker (e.g. "</CURS") so it never flashes as ghost text.
function M._strip_markers(text, streaming)
	local lines = {}
	for _, l in ipairs(vim.split(text, "\n", { plain = true })) do
		local stripped, n = l:gsub("</?CURSOR>", "")
		if n == 0 or vim.trim(stripped) ~= "" then
			lines[#lines + 1] = stripped
		end
	end
	local out = table.concat(lines, "\n")
	if streaming then
		for len = 8, 1, -1 do
			local tail = out:sub(-len)
			if #tail == len and (("</CURSOR>"):sub(1, len) == tail or ("<CURSOR>"):sub(1, len) == tail) then
				out = out:sub(1, #out - len)
				break
			end
		end
	end
	return out
end

-- Models sometimes wrap the completion in markdown fences despite being told
-- not to (especially inside comments/docstrings). Drop a first line that is
-- nothing but backticks (plus an optional language tag) - including a
-- still-streaming partial fence - and a last line that is only backticks.
function M._strip_fences(text)
	local lines = vim.split(text, "\n", { plain = true })
	if lines[1] and lines[1]:match("^%s*`+[%w_%-]*%s*$") then
		table.remove(lines, 1)
	end
	if #lines > 0 and lines[#lines]:match("^%s*`+%s*$") then
		table.remove(lines, #lines)
	end
	return table.concat(lines, "\n")
end

-- Cut a suggestion off at the point where it starts re-typing code that
-- already exists below the cursor (models love to rewrite the rest of
-- the block instead of inserting the one missing piece). Only lines with
-- some substance (> 3 chars trimmed) count as duplicates, so legitimate
-- short closers like "}", "end", or ");" are never trimmed away.
local function trim_overlap(req, text)
	local line = vim.api.nvim_buf_get_lines(req.bufnr, req.row, req.row + 1, false)[1] or ""
	local lines = vim.split(text, "\n", { plain = true })

	-- Same-line case: don't re-type what already follows the cursor
	local suffix = vim.trim(line:sub(req.col + 1))
	if #lines == 1 and #suffix > 3 then
		local first = lines[1]:gsub("%s+$", "")
		if vim.endswith(first, suffix) then
			lines[1] = first:sub(1, #first - #suffix):gsub("%s+$", "")
		end
	end

	-- Multi-line case: stop at the first line that duplicates the next
	-- existing non-blank line below the cursor
	local below = vim.api.nvim_buf_get_lines(req.bufnr, req.row + 1, req.row + 1 + config.context_after, false)
	local next_line
	for _, l in ipairs(below) do
		if vim.trim(l) ~= "" then
			next_line = vim.trim(l)
			break
		end
	end
	if next_line and #next_line > 3 then
		for i = 1, #lines do
			if vim.trim(lines[i]) == next_line then
				lines = vim.list_slice(lines, 1, i - 1)
				break
			end
		end
	end
	return table.concat(lines, "\n")
end

local function render(req, text, is_final)
	-- Only render while the cursor is still exactly where the request was made
	if not vim.api.nvim_buf_is_valid(req.bufnr) or vim.api.nvim_get_current_buf() ~= req.bufnr then
		return
	end
	local pos = vim.api.nvim_win_get_cursor(0)
	if pos[1] - 1 ~= req.row or pos[2] ~= req.col then
		return
	end

	text = M._strip_markers(M._strip_fences(text), not is_final)
	local cut = text:find("\n\n\n", 1, true)
	if cut then
		text = text:sub(1, cut - 1)
	end
	text = trim_overlap(req, text):gsub("%s+$", "")
	if text == "" then
		-- Everything the model produced duplicates existing code: no ghost,
		-- and drop one shown earlier in this stream if it's now all-duplicate
		if suggestion and suggestion.bufnr == req.bufnr and suggestion.row == req.row and suggestion.col == req.col then
			clear_ghost()
		end
		return
	end

	local lines = vim.split(text, "\n", { plain = true })
	local virt_lines = {}
	for i = 2, #lines do
		virt_lines[#virt_lines + 1] = { { lines[i], "ClaudeGhostText" } }
	end
	vim.api.nvim_buf_clear_namespace(req.bufnr, ns, 0, -1)
	local ok = pcall(vim.api.nvim_buf_set_extmark, req.bufnr, ns, req.row, req.col, {
		virt_text = { { lines[1], "ClaudeGhostText" } },
		virt_text_pos = "inline",
		virt_lines = #virt_lines > 0 and virt_lines or nil,
	})
	if ok then
		suggestion = { text = text, row = req.row, col = req.col, bufnr = req.bufnr }
	end
end

-- ---------------------------------------------------------------------------
-- claude backend (persistent stream-json worker)

local function handle_event(ev)
	if ev.type == "stream_event" and current then
		local e = ev.event or {}
		if e.type == "content_block_delta" and (e.delta or {}).type == "text_delta" then
			accumulated = accumulated .. e.delta.text
			if current.gen == gen then
				render(current, accumulated, false)
			end
		end
	elseif ev.type == "result" then
		in_flight = false
		turns = turns + 1
		local final = type(ev.result) == "string" and ev.result or accumulated
		if current and current.gen == gen and not ev.is_error then
			render(current, final, true)
		end
		current = nil
		if ev.is_error or turns >= config.max_turns then
			stop_worker() -- a fresh worker is spawned on the next request
		end
		if pending then
			local req = pending
			pending = nil
			M._send(req)
		end
	end
end

local function ensure_worker()
	if job then
		return true
	end
	-- luacheck: no max line length
	job = vim.fn.jobstart({
		"claude",
		"-p",
		"--model",
		config.model,
		"--strict-mcp-config",
		"--system-prompt",
		system_prompt,
		"--tools",
		"",
		"--no-session-persistence",
		"--disable-slash-commands",
		"--setting-sources",
		"",
		"--input-format",
		"stream-json",
		"--output-format",
		"stream-json",
		"--include-partial-messages",
		"--verbose",
	}, {
		env = {
			MAX_THINKING_TOKENS = "0",
			CLAUDE_CODE_MAX_OUTPUT_TOKENS = tostring(config.max_output_tokens),
		},
		on_stdout = function(_, data)
			data[1] = stdout_tail .. data[1]
			stdout_tail = table.remove(data)
			for _, line in ipairs(data) do
				if line ~= "" then
					local ok, ev = pcall(vim.json.decode, line)
					if ok and type(ev) == "table" then
						handle_event(ev)
					end
				end
			end
		end,
		on_exit = function()
			job = nil
			in_flight = false
			current = nil
		end,
	})
	if job <= 0 then
		job = nil
		vim.notify("autocomplete: failed to start `claude` worker", vim.log.levels.WARN)
		return false
	end
	return true
end

local function send_claude(req)
	if not ensure_worker() then
		return
	end
	in_flight = true
	current = req
	accumulated = ""
	local msg = vim.json.encode({
		type = "user",
		message = { role = "user", content = { { type = "text", text = req.text } } },
	})
	vim.fn.chansend(job, msg .. "\n")
end

-- ---------------------------------------------------------------------------
-- FIM HTTP backends (one streaming curl per request)

local function send_http(req)
	local b = http_backends[config.backend]
	local key = get_secret(b.secret)
	if not key then
		return
	end
	stop_http()
	current = req
	accumulated = ""
	local tail = ""
	-- The key travels via the environment, not argv, so it never shows in ps.
	local this_job
	this_job = vim.fn.jobstart({
		"sh",
		"-c",
		'exec curl -sS -N --max-time 30 -X POST "$AC_URL" '
			.. '-H "Content-Type: application/json" -H "Authorization: Bearer $AC_KEY" '
			.. "--data-binary @-",
	}, {
		env = { AC_URL = b.url, AC_KEY = key },
		on_stdout = function(_, data)
			if req.gen ~= gen then
				return
			end
			data[1] = tail .. data[1]
			tail = table.remove(data)
			for _, line in ipairs(data) do
				local payload = line:match("^data:%s*(.*)")
				if payload and payload ~= "[DONE]" then
					local ok, ev = pcall(vim.json.decode, payload)
					if ok and type(ev) == "table" then
						local delta = b.delta(ev)
						if type(delta) == "string" and delta ~= "" then
							accumulated = accumulated .. delta
							render(req, accumulated, false)
						end
					end
				end
			end
		end,
		on_exit = function()
			if http_job == this_job then
				http_job = nil
			end
			-- Errors (bad key, 429s, timeouts) just mean no ghost this round.
			if req.gen == gen and accumulated ~= "" then
				render(req, accumulated, true)
			end
		end,
	})
	if this_job <= 0 then
		return
	end
	http_job = this_job
	vim.fn.chansend(this_job, vim.json.encode(b.body(req)))
	vim.fn.chanclose(this_job, "stdin")
end

-- ---------------------------------------------------------------------------

function M._send(req)
	if http_backends[config.backend] then
		send_http(req)
	else
		send_claude(req)
	end
end

local function build_request()
	local bufnr = vim.api.nvim_get_current_buf()
	local pos = vim.api.nvim_win_get_cursor(0)
	local row, col = pos[1] - 1, pos[2]

	local start_row = math.max(0, row - config.context_before)
	local before = vim.api.nvim_buf_get_lines(bufnr, start_row, row, false)
	local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
	local after = vim.api.nvim_buf_get_lines(bufnr, row + 1, row + 1 + config.context_after, false)

	local before_text = table.concat(before, "\n")
	if #before > 0 then
		before_text = before_text .. "\n"
	end
	local after_text = line:sub(col + 1)
	if #after > 0 then
		after_text = after_text .. "\n" .. table.concat(after, "\n")
	end

	local prefix = before_text .. line:sub(1, col)
	local name = vim.fn.expand("%:t")
	local text = ("File: %s\nLanguage: %s\n\n%s<CURSOR>%s"):format(
		name ~= "" and name or "(unnamed)",
		vim.bo[bufnr].filetype ~= "" and vim.bo[bufnr].filetype or "unknown",
		prefix,
		after_text
	)
	return {
		bufnr = bufnr,
		row = row,
		col = col,
		text = text, -- claude backend: chat prompt with <CURSOR> marker
		prefix = prefix, -- FIM backends: raw split at the cursor
		suffix = after_text,
	}
end

-- Request a completion for the current cursor position immediately
-- (the autocmds normally call this via the debounce timer)
function M.trigger()
	if vim.bo.buftype ~= "" then
		return
	end
	local req = build_request()
	gen = gen + 1
	req.gen = gen
	if http_backends[config.backend] then
		M._send(req) -- send_http cancels any in-flight stream itself
	elseif in_flight then
		pending = req
	else
		M._send(req)
	end
end

function M.accept()
	if not suggestion or not vim.api.nvim_buf_is_valid(suggestion.bufnr) then
		return
	end
	local s = suggestion
	clear_ghost()
	local lines = vim.split(s.text, "\n", { plain = true })
	vim.api.nvim_buf_set_text(s.bufnr, s.row, s.col, s.row, s.col, lines)
	local last_row = s.row + #lines - 1
	local last_col = #lines == 1 and s.col + #lines[1] or #lines[#lines]
	pcall(vim.api.nvim_win_set_cursor, 0, { last_row + 1, last_col })
end

function M.toggle()
	config.enabled = not config.enabled
	if not config.enabled then
		stop_timer()
		invalidate()
		stop_worker()
	end
	vim.notify("Autocomplete " .. (config.enabled and ("on (" .. config.backend .. ")") or "off"))
end

local function backend_usable(name)
	if http_backends[name] then
		return get_secret(http_backends[name].secret) ~= nil
	end
	return name == "claude" and vim.fn.executable("claude") == 1
end

function M.set_backend(name)
	if not (http_backends[name] or name == "claude") then
		vim.notify("autocomplete: unknown backend " .. name, vim.log.levels.WARN)
		return
	end
	if not backend_usable(name) then
		vim.notify("autocomplete: backend " .. name .. " unavailable (missing key or binary)", vim.log.levels.WARN)
		return
	end
	invalidate()
	stop_worker()
	config.backend = name
	vim.notify("Autocomplete backend: " .. name)
end

-- Test/introspection helper: the currently shown suggestion, if any.
function M._suggestion()
	return suggestion
end

function M.setup(opts)
	config = vim.tbl_deep_extend("force", config, opts or {})

	-- Fall back gracefully when the configured backend can't run here:
	-- preferred backend -> claude -> feature stays off.
	if not backend_usable(config.backend) then
		if config.backend ~= "claude" and backend_usable("claude") then
			config.backend = "claude"
		else
			return
		end
	end

	vim.api.nvim_set_hl(0, "ClaudeGhostText", { link = "Comment", default = true })

	local group = vim.api.nvim_create_augroup("claude-autocomplete", { clear = true })

	vim.api.nvim_create_autocmd("TextChangedI", {
		group = group,
		callback = function()
			invalidate()
			if not config.enabled or vim.bo.buftype ~= "" then
				return
			end
			stop_timer()
			timer = vim.fn.timer_start(config.debounce_ms, function()
				timer = nil
				M.trigger()
			end)
		end,
	})

	vim.api.nvim_create_autocmd("CursorMovedI", {
		group = group,
		callback = function()
			if suggestion then
				local pos = vim.api.nvim_win_get_cursor(0)
				if pos[1] - 1 ~= suggestion.row or pos[2] ~= suggestion.col then
					invalidate()
				end
			end
		end,
	})

	vim.api.nvim_create_autocmd("InsertLeave", {
		group = group,
		callback = function()
			stop_timer()
			invalidate()
		end,
	})

	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = stop_worker,
	})

	vim.keymap.set("i", config.accept_key, M.accept, { desc = "Accept ghost completion" })
	vim.keymap.set("n", config.toggle_key, M.toggle, { desc = "[T]oggle [A]utocomplete" })
	vim.api.nvim_create_user_command("ClaudeCompleteToggle", M.toggle, {})
	vim.api.nvim_create_user_command("ClaudeCompleteBackend", function(cmd)
		M.set_backend(cmd.args)
	end, {
		nargs = 1,
		complete = function()
			return { "deepseek", "mistral", "qwen", "claude" }
		end,
	})
end

return M
