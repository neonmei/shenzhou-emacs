;;; sz-llm.el --- AI agent tooling -*- lexical-binding: t; -*-
;;; Commentary:
;; agent-shell (ACP-based agent client).
;;; Code:

;;;; --- AI agent shell ----------------------------------------------------------

;; agent-shell needs shell-maker >= 0.90.1, newer than stable MELPA, so install
;; shell-maker + acp + agent-shell from VC.  The Claude Code ACP agent CLI it
;; drives is provided on PATH via Nix.
;; Everything here is deferred: agent-shell requires the other two itself, and
;; loading it pulls in org.
(use-package shell-maker
  :ensure (:host github :repo "xenodium/shell-maker")
  :defer t)

(use-package acp
  :ensure (:host github :repo "xenodium/acp.el")
  :defer t)

(use-package agent-shell
  :ensure (:host github :repo "xenodium/agent-shell")
  ;; Ships no autoload cookie of its own, unlike the other agents' commands.
  :commands (agent-shell-anthropic-start-claude-code)
  :custom
    (agent-shell-preferred-agent-config '(preselect . claude-code))
    (agent-shell-kimi-default-model-id "kimi-code/k3")
    (agent-shell-anthropic-default-model-id "opus")
    (agent-shell-opencode-acp-command '("opencode2" "acp"))
    (agent-shell-session-restore-verbosity 'full)
    (agent-shell-show-cost-indicator t)
;   (agent-shell-prefer-viewport-interaction t)
  :config
  (setopt agent-shell-anthropic-authentication
          (agent-shell-anthropic-make-authentication :login t)))

;; Sidebar add-on (bindings live in sz-keys: SPC p a / C-c p a).
(declare-function agent-shell-select-config "agent-shell")
(defvar agent-shell-sidebar-default-config)

(defun sz/agent-shell--sidebar-select-config ()
  "Select a sidebar agent, honoring any explicitly configured default."
  (or agent-shell-sidebar-default-config
      (agent-shell-select-config :prompt "Select sidebar agent: ")))

(use-package agent-shell-sidebar
  :ensure (:host github :repo "cmacrae/agent-shell-sidebar")
  :defer t
  :custom
  (agent-shell-sidebar-default-config nil)
  (agent-shell-sidebar-locked nil)
  (agent-shell-sidebar-width "40%")
  :config
  ;; The sidebar's own picker predates agent-shell's config-maker functions.
  (advice-add 'agent-shell-sidebar--select-config :override
              #'sz/agent-shell--sidebar-select-config))

(use-package agent-recall
  :ensure t
  :defer t
  :config
  (setq agent-recall-search-paths '("~/gongzuo" "~/kaifa/shenzhou")))

(provide 'sz-llm)
;;; sz-llm.el ends here
