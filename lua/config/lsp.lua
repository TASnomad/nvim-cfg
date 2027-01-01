local mason_lspconfig = require("mason-lspconfig")

-- Completion capabilities: blink.cmp sets them for every server itself
-- (vim.lsp.config('*', ...) in its plugin file), nothing to do here.
-- Do NOT advertise `completion.dynamicRegistration = true`: lua_ls then registers
-- completion dynamically instead of declaring `completionProvider`, and blink.cmp
-- only asks servers that declare it, so Lua files got no LSP completions.

local servers = {
    pylsp = {
        pylsp = {
            plugins = {
                -- Keep basic error checks; enable heavier tools per project when needed.
                pyflakes = { enabled = true },
                pylint = { enabled = false },
                pycodestyle = { enabled = false },
                pydocstyle = { enabled = false },
                mccabe = { enabled = false },
                flake8 = { enabled = false },
                jedi_completion = { fuzzy = true },
                pyls_isort = { enabled = false },
                pylsp_mypy = { enabled = false },
            },
        }
    },
    lua_ls = {
        Lua = {
            runtime = {
                -- Tell the language server which version of Lua you're using (most likely LuaJIT in the case of Neovim)
                version = "LuaJIT",
            },
            -- No workspace.library here: lazydev.nvim (lua/plugins/lsp.lua) gives lua_ls
            -- the Neovim runtime, plus a plugin's types only once it is `require`d,
            -- and only in Neovim config/plugin directories.
        },
    },
    dockerls = {},
    docker_compose_language_service = {},
    biome = {},
    bashls = {},
    graphql = {},
    rust_analyzer = {
        ["rust-analyzer"] = {
            check = {
                command = "clippy",
            },
            cargo = {
                features = "all", -- Enable all features
            },
        },
    },
    jsonls = {},
    tsc = {},
    vimls = {},
    buf_ls = {},
    clangd = {},
    -- cssls + tailwindcss: Neovim colours the colours they report (CSS functions
    -- and names, Tailwind classes; vim.lsp.document_color is on by default).
    -- tailwindcss only starts in projects with a Tailwind/PostCSS config or dependency.
    cssls = {},
    tailwindcss = {},
    asm_lsp = {},
}

-- Per-server config besides `settings`
local server_config = {
    -- no CSS formatter (lspconfig turns it on): format on save would rewrite CSS files
    cssls = { init_options = { provideFormatter = false } },
}

local function configure_pylsp_venv(_, config)
    local candidates = {}
    if config.root_dir then
        candidates = {
            vim.fs.joinpath(config.root_dir, ".venv"),
            vim.fs.joinpath(config.root_dir, "venv"),
        }
    end
    if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
        table.insert(candidates, vim.fn.fnamemodify(vim.env.VIRTUAL_ENV, ":p"))
    end

    for _, venv in ipairs(candidates) do
        local python = vim.fs.joinpath(venv, "bin", "python")
        if vim.fn.executable(python) == 1 then
            -- Point Jedi at project dependencies while keeping Mason's pylsp.
            local plugins = config.settings.pylsp.plugins
            plugins.jedi = vim.tbl_deep_extend("force", plugins.jedi or {}, { environment = python })
            return
        end
    end
end


-- NOTE: only configuring nix LSP on nix machines
if vim.fn.executable("nix-build") == 1 then
    servers['nil_ls'] = {
        ['nil'] = {
            formatting = {
                command = { 'alejandra' }
            }
        }
    }
end

local diagnostic_float_group = vim.api.nvim_create_augroup("lsp_diagnostic_float", { clear = true })
vim.api.nvim_create_autocmd("CursorHold", {
    group = diagnostic_float_group,
    callback = function()
        local bufnr = vim.api.nvim_get_current_buf()
        local float_opts = {
            bufnr = bufnr,
            focusable = false,
            close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
            border = "rounded",
            source = true,
            prefix = " ",
            scope = "cursor"
        }
        if not vim.b.diagnostics_pos then
            vim.b.diagnostics_pos = { nil, nil }
        end
        local cursor_pos = vim.api.nvim_win_get_cursor(0)
        if (cursor_pos[1] ~= vim.b.diagnostics_pos[1] or cursor_pos[2] ~= vim.b.diagnostics_pos[2])
            and #vim.diagnostic.get(bufnr) > 0 then
            local win_list = vim.fn.win_findbuf(bufnr)
            for _, win in ipairs(win_list) do
                if vim.api.nvim_win_get_config(win).relative ~= "" then
                    return -- Skipping, since we have a floating window already present
                end
            end
            vim.diagnostic.open_float(float_opts)
        end
        vim.b.diagnostics_pos = cursor_pos
    end
})

local custom_attach = function(client, bufnr)
    -- Mappings.
    local opts = { silent = true, buffer = bufnr, noremap = true }

    -- Returns a copy of `opts` with a description: `opts` itself is never modified,
    -- so descriptions can't leak from one mapping to the next.
    local function with_desc(desc)
        return vim.tbl_extend("force", opts, { desc = desc })
    end

    -- Hover, references, implementation, rename, code action, type definition and
    -- document symbols use Neovim's defaults (:h lsp-defaults); their which-key
    -- descriptions are in lua/config/which-key.lua.
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, with_desc("Go to definition"))
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, with_desc("Go to declaration"))
    vim.keymap.set("n", "gK", vim.lsp.buf.signature_help, with_desc("Signature help"))
    -- Next/previous diagnostic: Neovim's ]d / [d, typed )d / (d (see lua/mappings.lua);
    -- the float on jump comes from `jump.on_jump` in the diagnostic config below.
    vim.keymap.set("n", "<leader>q", function() vim.diagnostic.setqflist({ open = true }) end,
        with_desc("Show diagnostics in quickfix list"))
    vim.keymap.set("n", "<leader>Q", function() vim.diagnostic.setloclist({ open = true }) end,
        with_desc("Show buffer diagnostics in location list"))

    if vim.lsp.inlay_hint then
        vim.keymap.set('n', '<leader>L', function()
            local filter = { bufnr = bufnr }
            local enabled = vim.lsp.inlay_hint.is_enabled(filter)
            vim.lsp.inlay_hint.enable(not enabled, filter)
        end, with_desc("Toggle inlay hints"))
    end

    -- Debugger keymaps: see lua/config/dap.lua

    -- Set some key bindings conditional on server capabilities.
    -- grf: format, next to Neovim's other gr* LSP keys (grn, gra…)
    if client.server_capabilities.documentFormattingProvider then
        vim.keymap.set("n", "grf", function()
            vim.lsp.buf.format({ async = false, id = client.id })
        end, with_desc("Format buffer"))
    end
    if client.server_capabilities.documentRangeFormattingProvider then
        vim.keymap.set("x", "grf", function()
            vim.lsp.buf.format({ async = false, id = client.id })
        end, with_desc("Format selection"))
    end

    -- The blow command will highlight the current variable and its usages in the buffer.
    if client.server_capabilities.documentHighlightProvider then
        vim.cmd([[
        hi! link LspReferenceRead Visual
        hi! link LspReferenceText Visual
        hi! link LspReferenceWrite Visual
        augroup lsp_document_highlight
        autocmd! * <buffer>
        autocmd CursorHold <buffer> lua vim.lsp.buf.document_highlight()
        autocmd CursorMoved <buffer> lua vim.lsp.buf.clear_references()
        augroup END
        ]])
    end

    if vim.g.logging_level == 'debug' then
        local msg = string.format("Language server %s started!", client.name)
        vim.notify(msg, vim.log.levels.INFO, { title = 'Nvim-config LSP' })
    end
end


-- mason itself is set up by its plugin spec (lua/plugins/lsp.lua)

mason_lspconfig.setup({
    automatic_enable = false,
    ensure_installed = vim.tbl_keys(servers),
})

for k, v in pairs(servers) do
    vim.lsp.config(k, vim.tbl_extend("force", server_config[k] or {}, {
        on_attach = custom_attach,
        before_init = k == "pylsp" and configure_pylsp_venv or nil,
        settings = v,
    }))
    vim.lsp.enable(k)
end

-- global config for diagnostic
vim.diagnostic.config({
    virtual_text = {
        spacing = 4,
        prefix = function(diagnostic)
            local icons = {
                [vim.diagnostic.severity.ERROR] = "●",
                [vim.diagnostic.severity.WARN]  = "▲",
                [vim.diagnostic.severity.INFO]  = "ℹ",
                [vim.diagnostic.severity.HINT]  = "󰌶",
            }
            return icons[diagnostic.severity] or "■"
        end,
        format = function(diagnostic)
            return string.format("%s [%s]", diagnostic.message, diagnostic.source)
        end,
        source = "if_many",
    },
    -- Gutter signs
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "●",
            [vim.diagnostic.severity.WARN]  = "▲",
            [vim.diagnostic.severity.INFO]  = "ℹ",
            [vim.diagnostic.severity.HINT]  = "󰌶",
        },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    -- show the diagnostic float after ]d / [d (and other vim.diagnostic.jump calls)
    jump = {
        on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
        end,
    },
    float = {
        border = "rounded",
        source = true,
        header = "",
        prefix = "",
        focusable = false
    }
})

-- The DiagnosticVirtualText* colours (Error Lens look) are set in lua/autocommands.lua,
-- with the other highlight overrides, so they survive colorscheme changes.
