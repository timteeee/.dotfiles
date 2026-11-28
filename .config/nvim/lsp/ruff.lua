-- Point ruff at the project's virtualenv interpreter so import resolution
-- matches the environment the code actually runs in.

local function workspace_root(params)
    if params.workspaceFolders and params.workspaceFolders[1] then
        return vim.uri_to_fname(params.workspaceFolders[1].uri)
    end
    return params.rootPath
end

return {
    before_init = function(params, config)
        local root = workspace_root(params)
        if not root then
            return
        end

        local venv = vim.fs.find({ ".venv", "venv" }, { path = root, limit = 1 })[1]
        local python = venv and venv .. "/bin/python"
        if not python or not vim.uv.fs_stat(python) then
            return
        end

        config.settings = config.settings or {}
        config.settings.ruff = vim.tbl_deep_extend("force", config.settings.ruff or {}, {
            interpreter = { python },
        })
    end,
}
