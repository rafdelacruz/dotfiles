return {
    {
        "rebelot/kanagawa.nvim",
        priority = 1000,
        opts = {
            transparent = false,
            theme = "dragon",
            keywordStyle = { italic = false, bold = true },
            statementStyle = { bold = true },
            colors = {
                palette = {
                    -- Keep Dragon's deep near-black backgrounds
                    dragonBlack3 = "#100f0f",
                    dragonBlack4 = "#181616",
                    dragonBlack5 = "#242121",
                },
                theme = {
                    dragon = {
                        syn = {
                            -- 75% contrast: richer than muted Dragon, slightly softer than full Wave
                            type       = "#85acc0", -- Clear steel-cyan for classes, types & imports
                            fun        = "#86a0d0", -- Balanced royal-slate blue for functions & methods
                            keyword    = "#9b88ae", -- Medium dusty-violet for keywords (if, def, return, import)
                            string     = "#91ab73", -- Natural sage green for strings
                            number     = "#c4888a", -- Soft rose-berry for numbers & booleans
                            constant   = "#e28a6a", -- Warm muted tangerine for constants & None/True/False
                            parameter  = "#d5ba87", -- Warm soft gold for function arguments/parameters
                            identifier = "#c0ba98", -- Soft cream for object attributes/members
                            operator   = "#b49f77", -- Muted warm gold for operators (=, +, *, /)
                            special1   = "#7ca2bd", -- Calm blue-teal for built-ins (print, len, self)
                            preproc    = "#d86e7b", -- Balanced crimson-rose for #include, #define & C macros
                        },
                    },
                },
            },
            overrides = function(colors)
                local theme = colors.theme
                return {
                    -- 1. Main floating windows & file tree indent lines
                    NormalFloat = { bg = theme.ui.bg },
                    FloatBorder = { fg = theme.ui.float.fg_border, bg = theme.ui.bg },
                    FloatTitle = { fg = theme.ui.special, bg = theme.ui.bg, bold = true },
                    SnacksPickerTree = { fg = theme.ui.nontext, bg = theme.ui.bg },
                    SnacksIndent = { fg = theme.ui.nontext, bg = theme.ui.bg },
                    SnacksPickerList = { bg = theme.ui.bg },
                    SnacksPickerDir = { fg = theme.ui.nontext, bg = theme.ui.bg },

                    -- 2. File Explorer title label & search input box
                    SnacksPickerTitle = { fg = theme.ui.fg, bg = theme.ui.bg, bold = true },
                    SnacksPickerBorder = { fg = theme.ui.float.fg_border, bg = theme.ui.bg },
                    SnacksPickerInput = { fg = theme.ui.fg, bg = theme.ui.bg },
                    SnacksPickerInputBorder = { fg = theme.ui.float.fg_border, bg = theme.ui.bg },
                    SnacksPickerInputTitle = { fg = theme.ui.fg, bg = theme.ui.bg },
                    SnacksPickerBoxTitle = { fg = theme.ui.fg, bg = theme.ui.bg },
                    SnacksPickerPrompt = { fg = theme.ui.special, bg = theme.ui.bg },
                    SnacksPickerTotals = { fg = theme.ui.nontext, bg = theme.ui.bg },

                    -- 3. Line numbers & Git signs gutter
                    LineNr = { fg = theme.ui.nontext, bg = theme.ui.bg },
                    CursorLineNr = { fg = theme.diag.warning, bg = theme.ui.bg, bold = true },
                    SignColumn = { bg = theme.ui.bg },
                    FoldColumn = { bg = theme.ui.bg },
                    GitSignsAdd = { fg = theme.vcs.added, bg = theme.ui.bg },
                    GitSignsChange = { fg = theme.vcs.changed, bg = theme.ui.bg },
                    GitSignsDelete = { fg = theme.vcs.removed, bg = theme.ui.bg },

                    -- 4. Visible vertical border & active tab indicator
                    WinSeparator = { fg = theme.ui.nontext, bg = theme.ui.bg },
                    VertSplit = { fg = theme.ui.nontext, bg = theme.ui.bg },
                    BufferLineIndicatorSelected = { fg = theme.syn.fun },

                    -- 5. Crisp syntax & Python/C/C++ Treesitter differentiation
                    Comment = { fg = "#7a8382", italic = true },
                    Function = { fg = theme.syn.fun, bold = true },
                    Type = { fg = theme.syn.type, bold = true },
                    PreProc = { fg = theme.syn.preproc, bold = true },
                    ["@module"] = { fg = theme.syn.type },
                    ["@variable"] = { fg = theme.ui.fg },
                    ["@variable.parameter"] = { fg = theme.syn.parameter, italic = true },
                    ["@variable.member"] = { fg = theme.syn.identifier },
                    ["@function.builtin"] = { fg = theme.syn.special1, bold = true },
                    ["@constant.builtin"] = { fg = theme.syn.constant, bold = true },
                    ["@keyword.directive"] = { fg = theme.syn.preproc, bold = true },
                    ["@keyword.directive.define"] = { fg = theme.syn.preproc, bold = true },
                    ["@function.macro"] = { fg = theme.syn.preproc, bold = true },
                    ["@constant.macro"] = { fg = theme.syn.constant, bold = true },
                }
            end,
        },
        config = function(_, opts)
            require("kanagawa").setup(opts)
            vim.o.background = "dark"
            vim.cmd.colorscheme("kanagawa-dragon")
        end,
    },
}
