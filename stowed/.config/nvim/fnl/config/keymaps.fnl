(local {: autoload} (require "nfnl.module"))
(local core (autoload "nfnl.core"))

(fn set-mapping [mode from to ...]
  (let [opts (if (= (length [...]) 0) {:noremap true :silent true}
               (. [...] 1))]
    (vim.keymap.set mode from to opts)))

(fn yank-for-quickfix
  []
  "Копирует ссылку на текущую позицию в виде строки для quickfix буфера."
  (let [filename (vim.fn.expand "%:.")
        [_ row column _ _] (vim.fn.getcurpos)]
    (vim.fn.setreg "" (.. filename ":" row ":" column ":" (vim.api.nvim_get_current_line)))))

(vim.keymap.set "n" "yq" yank-for-quickfix {:silent true :desc "Link for quickfix"})

(local mappings 
  [;; сохранить файл
   ["n" "<F2>" ":<C-u>update<CR>"]
   ["i" "<F2>" "<C-o>:update<CR>"]
   ["n" "<F8>" ":<C-u>AerialToggle<CR>"]

   ;; вызов файлового браузера в каталоге с текущим файлом
   ;; ["n" "<F9>" ":Oil --float<CR>"]
   ["n" "<F9>" ":Telescope file_browser path=%:h<CR>"]

   ;; терминал
   ["n" "<F10>" ":ToggleTerm<CR>"]

   ;; включить режим без лишних панелей
   ["n" "<F11>" ":ZenMode<CR>"]
   ["n" "<F11>" "<C-o>:ZenMode<CR>"]

   ;; убрать подсветку поиска, переменных, диагностики
   ["n" "<BS>" (fn []
                 (tset vim.v "hlsearch" 0)
                 (vim.diagnostic.hide)
                 (vim.lsp.buf.clear_references))]

   ;; комбинация для открытия файла из текущего каталога
   ["n" "<Leader>e" ":e <C-R>=expand(\"%:p:h\") . \"/\"<CR>" {:noremap true}]

   ;; комбинация для смены текущего каталога на каталог в котором лежит файл из
   ;; открытого буфера
   ["n" "<Leader>cd" ":lcd %:p:h<CR>:pwd<CR>" {:noremap true}]

   ;; следующее переназначение позволяет оставаться в визуальном режими при
   ;; интендации выделенного блока с помощью < и >
   ["v" "<" "<gv"]
   ["v" ">" ">gv"]

   ;; если еще нет окна со списоком вариантов - Tab, если показываются варианты -
   ;; ходим по этому списку
   ["i" "<Tab>"   "pumvisible() ? \"<Down>\" : \"<Tab>\"" {:noremap true :silent true :expr true}]
   ["i" "<S-Tab>" "pumvisible() ? \"<Up>\"   : \"\""      {:noremap true :silent true :expr true}]

   ;; открываем окно с вариантами дополнения по C-n/C-p, по умолчанию эти сочетания открывают
   ;; окно с дополнением по ключевым словам - им я не пользуюсь
   ["i" "<C-n>"   "pumvisible() ? \"<Down>\" : \"<C-x><C-o>\"" {:noremap true :silent true :expr true}]
   ["i" "<C-p>"   "pumvisible() ? \"<Up\"    : \"<C-x><C-o>\"" {:noremap true :silent true :expr true}]

   ;; при дополнении по-умолчанию при выборе первого пункта с помощью кнопки Enter,
   ;; будет вставлен первый пункт и перевод строки, а при выборе любых других - только
   ;; вставлен пункт; чтобы сделать поведение всегда одинаковым нужно использовать
   ;; сочетание Ctrl+Y (см. :help popupmenu-keys); мы переназначим Enter таким образом,
   ;; чтобы, если открыто всплывающее меню, он посылал Ctrl+Y
   ["i" "<CR>" "pumvisible() ? \"<c-y>\" : \"<cr>\"" {:noremap true :silent true :expr true}]

   ;; копирует в буфер обмена от положения курсора до конца строки (по аналогии с
   ;; командами С и D)
   ["n" "Y" "y$"]

   ;; Перемещение между окнами по Ctrl+Tab и Ctrl+Shift+Tab. Для того, чтобы это работало,
   ;; нужно сделать биндинги в терминале (например, alacrirry поддерживает это).
   ["n" "<C-Tab>"   ":wincmd w<CR>"]
   ["n" "<C-S-Tab>" ":wincmd W<CR>"]

   ;; дополнительные сочетания для нормального режима
   ["n" "gh" "^"]
   ["n" "gl" "$"]
   ["n" "<m-x>" ":" {:noremap true :silent false}]

   ;; сочетания клавиш для режима вставки
   ["i" "<c-e>" "<c-o>$"]
   ["i" "<c-a>" "<c-o>^"]

   ;; сочетания клавиш для режима команд
   ["c" "<c-a>" "<home>"    {:noremap true}]
   ["c" "<c-e>" "<end>"     {:noremap true}]
   ["c" "<c-p>" "<up>"      {:noremap true}]
   ["c" "<c-n>" "<down>"    {:noremap true}]
   ["c" "<c-b>" "<left>"    {:noremap true}]
   ["c" "<c-f>" "<right>"   {:noremap true}]
   ["c" "<m-b>" "<s-left>"  {:noremap true}]
   ["c" "<m-f>" "<s-right>" {:noremap true}]

   ;; навигация по ошибкам
   ["n" "<c-j>" ":cn<CR>"]
   ["n" "<c-k>" ":cp<CR>"]

   ;; поиск слова под курсором по исходникам
   ["n" "<F3>" "yiw:vimgrep /<c-r>0/ **/*" {:noremap true}]

   ;; Открытие файла под курсором.
   ["n" "gx" ":silent execute '!xdg-open ' . shellescape(expand('<cfile>'), 1)<CR>"]
   ["v" "gx" "y | :silent execute '!xdg-open ' . shellescape(expand(@\"), 1)<CR>"]

   ;; горячие клавиши для некоторых команд telescope
   ["n" "<space>f" ":Telescope find_files<CR>"]
   ["n" "<space>F" ":Telescope find_files no_ignore=true hidden=true<CR>"]
   ["n" "<space>b" ":Telescope buffers<CR>"]
   ["n" "<space>/" ":Telescope live_grep<CR>"]
   ["n" "<space>g" ":Telescope current_buffer_fuzzy_find fuzzy=false case_mode=ignore_case<CR>"]
   ["n" "<space>d" ":Telescope diagnostics bufnr=0<CR>"]
   ["n" "<space>D" ":Telescope diagnostics<CR>"]
   ["n" "<space>s" ":Telescope lsp_document_symbols<CR>"]
   ["n" "<space>r" ":Telescope lsp_references<CR>"]
   ["n" "<space>j" ":Telescope jumplist<CR>"]
   ["n" "<space>m" ":Telescope marks<CR>"]
   ["n" "<space>u" ":Telescope undo<CR>"]
   ["n" "<space>a" ":Telescope ast_grep<CR>"]

   ; ["n" "<space>f"   ":FzfLua files<CR>"]
   ; ["n" "<space>b"   ":FzfLua buffers<CR>"]
   ; ["n" "<space>/"   ":FzfLua live_grep<CR>"]
   ; ["n" "<space>g"   ":FzfLua lgrep_curbuf<CR>"]
   ; ["n" "<space>d"   ":FzfLua diagnostics_document<CR>"]
   ; ["n" "<space>s"   ":FzfLua lsp_document_symbols<CR>"]
   ; ["n" "<space>r"   ":FzfLua lsp_references<CR>"]
   ; ["n" "<space>j"   ":FzfLua jumps<CR>"]
   ; ["n" "<space>u"   ":FzfLua undotree<CR>"]
   ; ["n" "<Leader>fh" ":FzfLua helptags<CR>"]
   ; ["n" "<Leader>fd" ":FzfLua lsp_definitions<CR>"]
   ; ["n" "<space>a"
   ;  (fn []
   ;    (let [fzf (require "fzf-lua")]
   ;      (fzf.fzf_live
   ;        "ast-grep run --color never --heading never --pattern <query> . 2> /dev/null"
   ;        {:exec_empty_query false
   ;         :actions fzf.defaults.actions.files
   ;         :fzf_opts {"--multi" true}
   ;         :keymap {:fzf {"ctrl-q" "select-all+accept"}}
   ;         :previewer :builtin})))
   ;  {:noremap true :silent true :desc "FzfLua ast-grep"}]

   ;; горячие клавиши для Slime
   ["x" "<Leader>s" "<Plug>SlimeRegionSend" {:noremap false :silent true}]
   ["n" "<Leader>s" "<Plug>SlimeParagraphSend" {:noremap false :silent true}]

   ;; выход из режима вставки в терминале по Esc
   ["t" "<Esc>" "<C-\\><C-n>"]

   ;; yank
   ["n" "<space>y" "\"+y" {:noremap false :silent false}]
   ["v" "<space>y" "\"+y" {:noremap false :silent false}]

   ;; copy as html
   ["n" "<space>h" ":silent w !xclip -selection clipboard -t text/html<CR>" {:noremap false :silent true}]
   ["v" "<space>h" ":silent w !xclip -selection clipboard -t text/html<CR>" {:noremap false :silent true}]

   ;; paste from system clipboard
   ["n" "<space>p" "\"+p"]
   ["n" "<space>P" "\"+P"]

   ;; navigator
   ["n" "<A-h>" "<CMD>NavigatorLeft<CR>"]
   ["n" "<A-l>" "<CMD>NavigatorRight<CR>"]
   ["n" "<A-k>" "<CMD>NavigatorUp<CR>"]
   ["n" "<A-j>" "<CMD>NavigatorDown<CR>"]
])


(each [_ mapping (ipairs mappings)]
  (set-mapping (unpack mapping)))
