-- <leader>r : save and run the current Java file in a split terminal.
-- Uses the project's ./run script if one exists above the file, otherwise
-- falls back to `java File.java` (single-file source launch).
vim.keymap.set("n", "<leader>r", function()
	vim.cmd("write")
	local file = vim.api.nvim_buf_get_name(0)
	local script = vim.fs.find("run", { upward = true, path = vim.fs.dirname(file), type = "file" })[1]
	local cmd = script and { script, file } or { "java", file }
	vim.cmd("botright 15split | enew")
	vim.fn.jobstart(cmd, { term = true, cwd = script and vim.fs.dirname(script) or nil })
	vim.cmd("startinsert")
end, { buffer = true, desc = "[R]un Java file" })
