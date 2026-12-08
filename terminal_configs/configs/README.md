# configs

My terminal setup: Ghostty, tmux, zsh, starship, Neovim, git.

## Layout

| Repo path | Installs to |
|---|---|
| `config/ghostty/` | `~/.config/ghostty/` |
| `config/tmux/` | `~/.config/tmux/` |
| `config/nvim/` | `~/.config/nvim/` |
| `config/zsh/fzf-git.sh` | `~/.config/zsh/fzf-git.sh` |
| `config/git/ignore` | `~/.config/git/ignore` |
| `config/starship.toml` | `~/.config/starship.toml` |
| `home/.zshrc` | `~/.zshrc` |
| `home/.gitconfig` | `~/.gitconfig` |

## Machine-local files (not tracked)

- `~/.zshrc.local` — sourced at the end of `.zshrc`. Put work env vars, tokens, and machine-specific aliases here.
- `~/.gitconfig.local` — included by `.gitconfig`. Holds `[user]` name, email, and `signingkey`.

## Install

Back up any existing files first, then symlink:

```sh
cd ~/path/to/configs && for d in ghostty tmux nvim; do ln -sfn "$PWD/config/$d" ~/.config/$d; done && mkdir -p ~/.config/zsh ~/.config/git && ln -sf "$PWD/config/zsh/fzf-git.sh" ~/.config/zsh/fzf-git.sh && ln -sf "$PWD/config/git/ignore" ~/.config/git/ignore && ln -sf "$PWD/config/starship.toml" ~/.config/starship.toml && ln -sf "$PWD/home/.zshrc" ~/.zshrc && ln -sf "$PWD/home/.gitconfig" ~/.gitconfig
```

tmux plugins: install [TPM](https://github.com/tmux-plugins/tpm) to `~/.config/tmux/plugins/tpm`, then press `prefix + I` (prefix is `C-a`).

## Dependencies

Homebrew: `ghostty tmux neovim starship zoxide fzf fd bat eza git-delta lazygit pyenv`, plus the VictorMono and Symbols Nerd Fonts.

`config/zsh/fzf-git.sh` is [junegunn/fzf-git.sh](https://github.com/junegunn/fzf-git.sh) (MIT).
