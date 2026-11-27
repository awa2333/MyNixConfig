(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-preix 1)
  :init
  (global-corfu-mode)
  )
(use-package emacs
  :custom
  (tab-always-indent 'complete)
  (text-mode-ispell-word-completion nil)
  (read-extended-comand-predicate #'command-completion-default-include-p)
  )
(require 'evil)
(evil-mode 1)
