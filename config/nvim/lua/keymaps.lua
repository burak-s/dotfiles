-- ~/.config/nvim/lua/keymaps.lua
--
-- Varsayılan tuşları koru; kısayolları <Space> (leader) altında ekle.
-- Normal mod istisnaları: <C-s> kaydeder, <C-z> askıya almak yerine geri alır.
-- Insert modundaki <C-s> (LSP fonksiyon imzası) korunur.
--
-- Neovim 0.12'nin hazır verdikleri (map gerekmez, :h defaults):
--   grn rename      gra code action   grr references    gri implementation
--   grt type def    grx codelens      gO  semboller     gx  dosya/URL aç
--   ]d [d ]D [D diagnostic   <C-W>d diagnostic float
--   ]b [b buffer    gc gcc yorum      gd yerel tanım    gD global tanım
--   K keywordprg    <C-w>h/j/k/l pencere   <Tab> snippet   <C-l> redraw

local map = vim.keymap.set
local fzf = function(fn)
  return function()
    local root = vim.fs.root(0, { '.git' }) or vim.fn.getcwd()
    require('fzf-lua')[fn]({ cwd = root })
  end
end

-- ---------------------------------------------------------------- pickers
map('n', '<leader><space>', fzf('files'), { desc = 'Dosyalar' })
map('n', '<leader>ff', fzf('files'), { desc = 'Dosyalar' })
map('n', '<leader>/', fzf('live_grep'), { desc = 'Projede metin ara (regex)' })
map('n', '<leader>fg', fzf('live_grep'), { desc = 'Projede metin ara (regex)' })
map('n', '<leader>fl', fzf('blines'), { desc = 'Bu buffer\'da satır ara' })
map('n', '<leader>fw', fzf('grep_cword'), { desc = 'İmleçteki kelimeyi projede ara' })
map('n', '<leader>fb', fzf('buffers'), { desc = 'Bufferlar' })
map('n', '<leader>fr', fzf('oldfiles'), { desc = 'Son dosyalar' })
map('n', '<leader>fR', fzf('resume'), { desc = 'Son picker' })
map('n', '<leader>fs', fzf('git_status'), { desc = 'Degisen dosyalar (git)' })
map('n', '<leader>fc', fzf('git_commits'), { desc = 'Commitler' })
map('n', '<leader>fd', fzf('diagnostics_document'), { desc = 'Diagnostic (buffer)' })
map('n', '<leader>fD', fzf('diagnostics_workspace'), { desc = 'Diagnostic (repo)' })
map('n', '<leader>fh', fzf('help_tags'), { desc = 'Help' })
map('n', '<leader>dk', fzf('keymaps'), { desc = 'Tum keymapleri ara' })

-- --------------------------------------------------------- sistem panosu
-- yy/p Vim register'larini kullanir; sistem panosu sadece bu tuslarla degisir.
map({ 'n', 'x' }, '<leader>y', '"+y', { desc = 'Sistem panosuna kopyala (hareket/secim)' })
map('n', '<leader>Y', '"+yy', { desc = 'Satiri sistem panosuna kopyala' })
map('n', '<leader>p', '"+p', { desc = 'Sistem panosundan yapistir' })
-- Secimin yerine yapistirirken eski secim sistem panosunu ezmesin.
map('x', '<leader>p', '"_d"+P', { desc = 'Secimi sistem panosuyla degistir' })

-- ------------------------------------------------------------- dosyalar
-- nvim-tree: ac/kapa. Git durum renkleri plugins.lua'da kurulu.
map('n', '<leader>e', '<Cmd>NvimTreeToggle<CR>', { desc = 'Dosya agaci ac/kapa' })
map('n', '<leader>E', '<Cmd>NvimTreeFindFile<CR>', { desc = 'Agacta bu dosyayi goster' })

-- ----------------------------------------------------------------- buffer
-- mini.bufremove: buffer'i kapatir ama pencere duzenini bozmaz (bdelete gibi
-- pencereleri kaydirmaz). bD = kaydedilmemis degisiklikleri zorla at.
local function file_tab_action(fn)
  return function()
    if vim.t.is_diffview then
      vim.notify('Dosya sekmeleri Diffview içinde kapalı. Editöre dönmek için Space g x kullan.')
      return
    end
    fn()
  end
end
map('n', '<leader>bn', file_tab_action(vim.cmd.BufferLineCycleNext), { desc = 'Sonraki dosya sekmesi' })
map('n', '<leader>bp', file_tab_action(vim.cmd.BufferLineCyclePrev), { desc = 'Önceki dosya sekmesi' })
map('n', '<leader>bd', file_tab_action(function() require('mini.bufremove').delete(0, false) end), { desc = 'Dosya sekmesini kapat' })
map('n', '<leader>bD', file_tab_action(function() require('mini.bufremove').delete(0, true) end), { desc = 'Dosya sekmesini kapat (zorla)' })

-- --------------------------------------------------------- yaz / kaydet
map('n', '<C-s>', '<Cmd>update<CR>', { desc = 'Değişiklikleri kaydet' })
map('n', '<C-z>', 'u', { desc = 'Değişikliği geri al' })
map('n', '<leader>ww', '<Cmd>write<CR>', { desc = 'Kaydet' })
map('n', '<leader>wq', '<Cmd>wq<CR>', { desc = 'Kaydet ve cik' })
map('n', '<leader>qq', '<Cmd>qa<CR>', { desc = 'Hepsini kapat' })

-- --------------------------------------------------------- arama / diagnostic / araclar
map('n', '<Esc>', '<Cmd>nohlsearch<CR>', { desc = 'Arama vurgusunu temizle' })
map('n', '<leader>dn', function() vim.diagnostic.jump({ count = 1 }) end, { desc = 'Sonraki diagnostic' })
map('n', '<leader>dp', function() vim.diagnostic.jump({ count = -1 }) end, { desc = 'Onceki diagnostic' })
map('n', '<leader>uu', function()
  vim.cmd.packadd('nvim.undotree')
  vim.cmd.Undotree()
end, { desc = 'Undo agaci (undotree)' })

-- ------------------------------------------------------- meta / bakim
map('n', '<leader>li', function()
  local names = vim.iter(vim.pack.get()):map(function(p) return p.spec.name end):totable()
  table.sort(names)
  vim.notify('vim.pack (' .. #names .. '):\n' .. table.concat(names, '\n'))
end, { desc = 'Kurulu pluginler' })

map('n', '<leader>lL', function()
  vim.cmd.edit(vim.fn.stdpath('config') .. '/nvim-pack-lock.json')
end, { desc = 'Plugin lockfile' })

map('n', '<leader>ll', function()
  vim.cmd.edit(vim.fn.stdpath('log') .. '/nvim-pack.log')
end, { desc = 'Plugin update log' })

map('n', '<leader>lm', '<Cmd>Mason<CR>', { desc = 'Mason (sunucular)' })
map('n', '<leader>lh', '<Cmd>checkhealth<CR>', { desc = 'checkhealth' })
map('n', '<leader>lu', function() vim.pack.update() end, { desc = 'Pluginleri guncelle' })
map('n', '<leader>ld', '<Cmd>lua vim.diagnostic.setloclist()<CR>', { desc = 'Diagnosticleri listeye al' })

-- Space'e basıp bekleyince mevcut kısayolları göster (LSP dahil).
require('mini.clue').setup({
  triggers = { { mode = { 'n', 'x' }, keys = '<Leader>' } },
  clues = {
    { mode = 'n', keys = '<Leader>a', desc = '+AI / pi' },
    { mode = 'n', keys = '<Leader>b', desc = '+Dosya sekmeleri' },
    { mode = 'n', keys = '<Leader>c', desc = '+Kod / LSP' },
    { mode = 'n', keys = '<Leader>d', desc = '+Diagnostic / arama' },
    { mode = 'n', keys = '<Leader>f', desc = '+Ara' },
    { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+Git' },
    { mode = 'n', keys = '<Leader>l', desc = '+Bakim / plugin' },
    { mode = 'n', keys = '<Leader>q', desc = '+Oturum / cikis' },
    { mode = { 'n', 'x' }, keys = '<Leader>s', desc = '+Surround' },
    { mode = 'n', keys = '<Leader>u', desc = '+Toggle / araclar' },
    { mode = 'n', keys = '<Leader>w', desc = '+Kaydet' },
  },
  window = { delay = 350 },
})
