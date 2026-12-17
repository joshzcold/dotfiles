local function map(mode, lhs, rhs, opts)
  local options = { noremap = true, silent = true }
  if opts then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.api.nvim_set_keymap(mode, lhs, rhs, options)
end

-- User Config
-- ---
vim.g.user = {
  leaderkey = " ",
  transparent = false,
  event = "UserGroup",
  config = {
    undodir = vim.fn.stdpath("cache") .. "/undo",
  },
}
-- Global user group to register other custom autocmds
vim.api.nvim_create_augroup(vim.g.user.event, {})

-- `syntax sync fromstart` re-parses the whole buffer, so skip it when
-- treesitter is doing the highlighting and don't pay for it on every
-- InsertLeave.
vim.api.nvim_create_autocmd({ "BufEnter" }, {
  callback = function(e)
    if vim.b[e.buf].ts_highlight or vim.bo[e.buf].syntax == "" then
      return
    end
    vim.cmd([[:syntax sync fromstart]])
  end,
})

vim.api.nvim_create_autocmd({ "TermOpen" }, {
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})

-- From vim defaults.vim
-- ---
-- When editing a file, always jump to the last known cursor position.
-- Don't do it when the position is invalid, when inside an event handler
-- (happens when dropping a file on gvim) and for a commit message (it's
-- likely a different one than last time).
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.g.user.event,
  callback = function(args)
    local valid_line = vim.fn.line([['"]]) >= 1 and vim.fn.line([['"]]) < vim.fn.line("$")
    local not_commit = vim.b[args.buf].filetype ~= "commit"

    if valid_line and not_commit then
      vim.cmd([[normal! g`"]])
    end
  end,
})

-- Prompt for SudaWrite on :w to files we can't write, enabling 'confirm' only while such a buffer is focused.
-- Not suda_smart_edit: its buffer swap segfaults Nvim 0.12 when ui2 is enabled.
local function needs_sudo(path)
  if vim.uv.getuid() == 0 or path == "" or path:find("://") then
    return false
  end
  if vim.uv.fs_stat(path) then
    return vim.fn.filewritable(path) ~= 1
  end
  return vim.fn.filewritable(vim.fn.fnamemodify(path, ":h")) ~= 2
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = vim.g.user.event,
  callback = function(args)
    local buf = args.buf
    local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":p")
    if vim.bo[buf].buftype ~= "" or not needs_sudo(path) then
      return
    end
    vim.bo[buf].readonly = false

    local saved_confirm
    local function enable_confirm()
      if saved_confirm == nil then
        saved_confirm = vim.o.confirm
      end
      vim.o.confirm = true
    end
    vim.api.nvim_create_autocmd("BufEnter", { group = vim.g.user.event, buffer = buf, callback = enable_confirm })
    vim.api.nvim_create_autocmd({ "BufLeave", "BufWipeout" }, {
      group = vim.g.user.event,
      buffer = buf,
      callback = function()
        if saved_confirm ~= nil then
          vim.o.confirm, saved_confirm = saved_confirm, nil
        end
      end,
    })
    if vim.api.nvim_get_current_buf() == buf then
      enable_confirm()
    end

    vim.api.nvim_create_autocmd("BufWriteCmd", {
      group = vim.g.user.event,
      buffer = buf,
      nested = true,
      callback = function(w)
        if w.match:find("^suda://") then
          return
        end
        local target = vim.fn.fnamemodify(w.match, ":p")
        local bang = vim.v.cmdbang == 1
        if target ~= path or not needs_sudo(target) then
          vim.cmd("noautocmd write" .. (bang and "!" or "") .. " " .. vim.fn.fnameescape(target))
          return
        end
        -- An existing file was already confirmed by Nvim's own prompt (or forced with !).
        local ok = bang
          or vim.uv.fs_stat(target) ~= nil
          or vim.fn.confirm("No permission to create " .. vim.fn.fnamemodify(target, ":~") .. ". Write with sudo?", "&Yes\n&No", 1)
            == 1
        if ok then
          local before = vim.uv.fs_stat(target)
          vim.cmd("SudaWrite")
          local after = vim.uv.fs_stat(target)
          local changed = after
            and (not before or after.mtime.sec ~= before.mtime.sec or after.mtime.nsec ~= before.mtime.nsec)
          if changed and vim.v.shell_error == 0 then
            vim.bo[buf].modified = false
          end
        else
          vim.notify("Not written: " .. target, vim.log.levels.WARN)
        end
      end,
    })
  end,
})

-- Ansible
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "yaml.ansible" },
  callback = function(e)
    map("n", "<leader>lab", "Iansible.builtin.<esc>")
    map("n", "<leader>lay", "A # noqa yaml[line-length]<esc>")
    map(
      "v",
      "<leader>la{",
      [[:s/{{\(\w\+\)}}/{{ \1 }}/gc<cr>]],
      { desc = "reformat put in space in ansible variable templates" }
    )
    map("n", "<leader>laf", "<cmd>AnsibleLintFix<cr>", { desc = "Ansible Lint Fix" })
    vim.opt_local.makeprg = "uv run ansible-lint -p --nocolor --strict"
    vim.opt_local.keywordprg = "ansible-doc"
    map("n", "<leader>/t", "", {
      desc = "Search for ansible task",
      callback = function()
        Snacks.picker.grep({ search = "- name: " })
      end,
    })
    -- 1. Disable the jumpy indent functions (like GetAnsibleIndent)
    vim.opt_local.indentexpr = ""

    -- 2. Disable old-school smartindent which fights with YAML
    vim.opt_local.smartindent = false

    -- 3. Ensure we don't trigger re-indent on '-' or ':'
    vim.opt_local.indentkeys:remove({ "-", ":" })
    vim.treesitter.start(e.buf)
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*/playbooks/*.yml", "*/tasks/*.yml" },
  callback = function()
    vim.opt_local.ft = "yaml.ansible"
    -- vim.treesitter.language.register('yaml.ansible', { 'yaml' })
  end,
})

-- cloud init user-data is a yaml file
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "user-data", "meta-data" },
  callback = function()
    vim.opt_local.ft = "yaml"
  end,
})

-- Put in the jira tag in to the commit automatically
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "gitcommit" },
  callback = function()
    vim.cmd([[:InsertJiraTag]])
  end,
})

-- Put in the jira tag in to the commit automatically
vim.api.nvim_create_autocmd({ "BufNewFile" }, {
  pattern = { "*.sh" },
  callback = function()
    local file = vim.fn.expand("%")
    local perms = vim.fn.getfperm(file)
    local owner_permissions = perms:sub(1, 3)
    if owner_permissions ~= "rwx" then
      vim.schedule(function()
        vim.ui.select({
          "Yes",
          "No",
        }, {
          prompt = "Add executable permission to this script on write?",
        }, function(choice)
          if choice == "Yes" then
            vim.api.nvim_create_autocmd({ "BufWritePost" }, {
              pattern = { file },
              callback = function(writePostAutoCmd)
                vim.system({ "chmod", "+x", file })
                vim.notify("Added executable permissions to: " .. file)
                vim.api.nvim_del_autocmd(writePostAutoCmd.id)
              end,
            })
          end
        end)
      end)
    end
  end,
})

-- set nginx conf type base on search match
vim.api.nvim_create_autocmd({ "BufRead" }, {
  pattern = { "*.conf", "*.conf.*" },
  callback = function()
    if vim.fn.search([[http {\|server {]], "nw") > 0 then
      vim.opt_local.ft = "nginx"
    end
  end,
})

-- python
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "python" },
  callback = function()
    local pyproject_file = SearchUp("pyproject.toml")
    if not pyproject_file then
      vim.opt_local.makeprg = "ruff check --output-format=concise ."
    else
      vim.opt_local.makeprg = "ruff check --config=" .. pyproject_file .. " --output-format=concise ."
    end
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "typescript", "typescriptreact", "javascript" },
  callback = function()
    vim.opt_local.makeprg = "npm run lint"
    vim.cmd.compiler("eslint")
  end,
})

-- groovy, jenkins pipelines
vim.api.nvim_create_autocmd({ "BufRead" }, {
  pattern = { "*.groovy" },
  callback = function()
    if vim.fn.search("pipeline {", "nw") > 0 then
      vim.opt_local.ft = "Jenkinsfile"
      vim.opt_local.indentexpr = "GetJavascriptIndent()"
      vim.opt_local.makeprg = "jenkins-lint %"
    end
  end,
})

-- json
vim.api.nvim_create_autocmd({ "BufRead" }, {
  pattern = { "*.json", "*.jsonc" },
  callback = function()
    vim.opt_local.winbar = "%{%v:lua.require'jsonpath'.get()%}"
  end,
})

-- yaml
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "yaml", "yaml.ansible" },
  callback = function()
    vim.opt_local.winbar = "%{%v:lua.require'yaml_nvim'.get_yaml_key()%}"
  end,
})

---@type table<number, {token:lsp.ProgressToken, msg:string, done:boolean}[]>
local progress = vim.defaulttable()
vim.api.nvim_create_autocmd("LspProgress", {
  ---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local value = ev.data.params.value --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
    if not client or type(value) ~= "table" then
      return
    end
    local p = progress[client.id]

    for i = 1, #p + 1 do
      if i == #p + 1 or p[i].token == ev.data.params.token then
        p[i] = {
          token = ev.data.params.token,
          msg = ("[%3d%%] %s%s"):format(
            value.kind == "end" and 100 or value.percentage or 100,
            value.title or "",
            value.message and (" **%s**"):format(value.message) or ""
          ),
          done = value.kind == "end",
        }
        break
      end
    end

    local msg = {} ---@type string[]
    progress[client.id] = vim.tbl_filter(function(v)
      return table.insert(msg, v.msg) or not v.done
    end, p)

    local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
    vim.notify(table.concat(msg, "\n"), "info", {
      id = "lsp_progress",
      title = client.name,
      opts = function(notif)
        notif.icon = #progress[client.id] == 0 and " "
          or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
      end,
    })
  end,
})
