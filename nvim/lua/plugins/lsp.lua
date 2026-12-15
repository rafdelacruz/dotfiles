 return {
    {
        "mason-org/mason.nvim",
        opts = {},
    },

    {
        "neovim/nvim-lspconfig",
    },

    {
        "mason-org/mason-lspconfig.nvim",

        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
        },

        opts = {
            ensure_installed = {
                "lua_ls",
                "pyright",
                "clangd",
                "jsonls",
            },
        },

        config = function(_, opts)
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(event)
                    local map = function(keys, func, desc)
                        vim.keymap.set("n", keys, func, {
                            buffer = event.buf,
                            desc = "LSP: " .. desc,
                        })
                    end

                    map("gd", vim.lsp.buf.definition, "Go to Definition")
                    map("gr", vim.lsp.buf.references, "References")
                    map("K", vim.lsp.buf.hover, "Hover Documentation")
                    map("<leader>rn", vim.lsp.buf.rename, "Rename")
                    map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
                end,
            })

            -- Blink completion capabilities
            local capabilities = require("blink.cmp").get_lsp_capabilities()

            local clangd_capabilities = vim.deepcopy(capabilities)
            clangd_capabilities.textDocument = clangd_capabilities.textDocument or {}
            clangd_capabilities.textDocument.inactiveRegionsCapabilities = {
                inactiveRegions = true,
            }

            -- Apply capabilities to all LSP servers
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            -- clangd's inactive-region notification needs a custom Neovim renderer
            vim.lsp.config("clangd", {
                capabilities = clangd_capabilities
            })
            require("clangd-inactive").setup()

            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim", "Snacks" },
                        },
                    },
                },
            })

            require("mason-lspconfig").setup(opts)
        end,
    },
}
