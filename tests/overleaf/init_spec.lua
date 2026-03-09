local config = require('overleaf.config')
local overleaf = require('overleaf')

describe('init', function()
  local orig_cmd = vim.cmd
  local orig_has = vim.fn.has
  local orig_system = vim.fn.system

  before_each(function()
    -- reset config to defaults between tests
    config.setup({})
  end)

  after_each(function()
    vim.cmd = orig_cmd
    vim.fn.has = orig_has
    vim.fn.system = orig_system
  end)

  it('opens viewer in a split terminal with ++close when pdf_viewer is set', function()
    config.setup({ pdf_viewer = 'myviewer' })

    local called = nil
    -- stub vim.cmd to capture the command
    vim.cmd = function(cmd) called = cmd end

    overleaf._open_file('/path/to/file.pdf')

    assert.are.equal(
      "split | terminal ++close myviewer /path/to/file.pdf",
      called
    )
  end)

  it('uses the platform launcher when pdf_viewer is nil', function()
    config.setup({ pdf_viewer = nil })

    local executed = nil
    vim.fn.has = function(feature)
      if feature == 'mac' then return 0 end
      if feature == 'wsl' then return 0 end
      return 0
    end
    vim.fn.system = function(cmd) executed = cmd end

    overleaf._open_file('/tmp/foo.pdf')

    assert.are.equal({ 'xdg-open', '/tmp/foo.pdf' }, executed)
  end)
end)
