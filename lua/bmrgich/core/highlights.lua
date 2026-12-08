-- ---
-- label: per-language highlight overrides
-- role: recolor one language on top of the active colorscheme (Java -> IntelliJ Dark)
-- invariants: every group is set with a ".<lang>" suffix, so other languages keep the
--   colorscheme's colors; re-applied on ColorScheme because :colorscheme runs `hi clear`
-- gotchas: treesitter falls back @keyword.return.java -> @keyword.return -> @keyword, so
--   each capture subgroup needs its own entry (@keyword.java alone misses `return`).
--   jdtls semantic tokens (@lsp.*) outrank treesitter: type 125 < mod 126 < typemod 127,
--   and stacked groups merge attributes, so a mod entry can add italic without an fg.
-- last-touched: 2026-12-07
-- ---

-- IntelliJ IDEA "Dark" (New UI / Islands Dark) editor palette.
local intellij_dark = {
	text = "#BCBEC4",
	keyword = "#CF8E6D",
	string = "#6AAB73",
	number = "#2AACB8",
	method = "#56A8F5",
	field = "#C77DBB",
	annotation = "#B3AE60",
	type_param = "#16BAAC",
	comment = "#7A7E85",
	doc = "#5F826B",
}

local function java(p)
	local text = { fg = p.text }
	local keyword = { fg = p.keyword }
	local field = { fg = p.field }
	return {
		-- Treesitter (before jdtls attaches, and for anything it doesn't token)
		["@keyword"] = keyword,
		["@keyword.conditional"] = keyword,
		["@keyword.exception"] = keyword,
		["@keyword.import"] = keyword,
		["@keyword.modifier"] = keyword,
		["@keyword.operator"] = keyword,
		["@keyword.repeat"] = keyword,
		["@keyword.return"] = keyword,
		["@keyword.type"] = keyword,
		["@type.builtin"] = keyword, -- int, void, boolean
		["@boolean"] = keyword,
		["@constant.builtin"] = keyword, -- null
		["@variable.builtin"] = keyword, -- this, super
		["@string"] = { fg = p.string },
		["@character"] = { fg = p.string },
		["@string.escape"] = keyword,
		["@character.special"] = keyword,
		["@number"] = { fg = p.number },
		["@number.float"] = { fg = p.number },
		["@comment"] = { fg = p.comment },
		["@comment.documentation"] = { fg = p.doc },
		["@attribute"] = { fg = p.annotation },
		["@function.method"] = { fg = p.method }, -- declarations
		["@function.method.call"] = text,
		["@variable.member"] = field,
		["@constant"] = { fg = p.field, italic = true }, -- ALL_CAPS
		["@type"] = text,
		["@variable"] = text,
		["@variable.parameter"] = text,
		["@operator"] = text,
		["@punctuation.bracket"] = text,
		["@punctuation.delimiter"] = text,
		["@label"] = text,

		-- jdtls semantic tokens
		["@lsp.type.class"] = text,
		["@lsp.type.interface"] = text,
		["@lsp.type.enum"] = text,
		["@lsp.type.record"] = text,
		["@lsp.type.type"] = text,
		["@lsp.type.namespace"] = text,
		["@lsp.type.variable"] = text,
		["@lsp.type.parameter"] = text,
		["@lsp.type.method"] = text, -- calls; declarations below
		["@lsp.typemod.method.declaration"] = { fg = p.method },
		["@lsp.type.property"] = field,
		["@lsp.type.recordComponent"] = field,
		["@lsp.type.enumMember"] = { fg = p.field, italic = true },
		["@lsp.type.typeParameter"] = { fg = p.type_param },
		["@lsp.type.annotation"] = { fg = p.annotation },
		["@lsp.type.annotationMember"] = text,
		["@lsp.type.keyword"] = keyword,
		["@lsp.type.modifier"] = keyword,
		["@lsp.mod.static"] = { italic = true },
		["@lsp.mod.deprecated"] = { strikethrough = true },
	}
end

local by_lang = {
	-- Off for now (2026-12-07): Java uses the active colorscheme's colors.
	-- Uncomment to force IntelliJ Dark on Java buffers under any colorscheme.
	-- java = java(intellij_dark),
}

local function apply()
	for lang, groups in pairs(by_lang) do
		for group, spec in pairs(groups) do
			vim.api.nvim_set_hl(0, group .. "." .. lang, spec)
		end
	end
end

apply()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("bmrgich_lang_highlights", { clear = true }),
	callback = apply,
})
