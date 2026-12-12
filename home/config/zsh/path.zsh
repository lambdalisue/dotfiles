# ignore duplicated path
typeset -U path
# (N-/): do not register if the directory is not exists
#  N: NULL_GLOB option (ignore path if the path does not match the glob)
#  -: follow the symbol links
#  /: ignore files
local -a extra_path=(
    # nix profile bins (nix itself + home-manager's home.packages). macOS gets
    # these from nix-darwin; a single-user Linux install needs them here.
    $HOME/.nix-profile/bin(N-/)
    /nix/var/nix/profiles/default/bin(N-/)
    $HOME/go/bin(N-/)
    $HOME/.bun/bin(N-/)
    $HOME/.deno/bin(N-/)
    $HOME/.cabal/bin(N-/)
    $HOME/.cargo/bin(N-/)
    $HOME/.poetry/bin(N-/)
    $HOME/.krew/bin(N-/)
    $HOME/.local/bin(N-/)
    $HOME/.local/share/aquaproj-aqua/bin(N-/)
    $HOME/.local/share/nvim/site/pack/jetpack/opt/vim-themis/bin(N-/)
    /Applications/Wireshark.app/Contents/MacOS(N-/)
    /opt/homebrew/opt/llvm/bin(N-/)
    /opt/homebrew/opt/libpq/bin(N-/)
    /opt/homebrew/bin(N-/)
    /home/linuxbrew/.linuxbrew/bin(N-/)
    /usr/local/bin(N-/)
    /usr/bin(N-/)
    /bin(N-/)
    /opt/homebrew/sbin(N-/)
    /home/linuxbrew/.linuxbrew/sbin(N-/)
    /usr/local/sbin(N-/)
    /usr/sbin(N-/)
    /sbin(N-/)
)

if [[ -n "${IN_NIX_SHELL:-}" ]]; then
    # Keep PATH order provided by nix/direnv in interactive shells.
    path=(
        $path
        $extra_path
    )
else
    path=(
        $extra_path
        $path
    )
fi

# -x: do export SUDO_PATH same time
# -T: connect SUDO_PATH and sudo_path
typeset -xT SUDO_PATH sudo_path
typeset -U sudo_path
sudo_path=(
    $sudo_path
    /opt/homebrew/sbin(N-/)
    /usr/local/sbin(N-/)
    /usr/sbin(N-/)
    /sbin(N-/)
)

# Add completion path
typeset -U fpath
fpath=(
    $HOME/.zfunc(N-/)
    $ZDOTDIR/zfunc(N-/)
    $fpath
    /opt/homebrew/share/zsh/site-functions(N-/)
    /opt/homebrew/share/zsh/functions(N-/)
    /usr/local/share/zsh/site-functions(N-/)
    /usr/local/share/zsh/functions(N-/)
)

typeset -U manpath
manpath=(
    $HOME/.local/share/man(N-/)
    $manpath
    /opt/homebrew/share/man(N-/)
    /usr/local/share/man(N-/)
    /usr/share/man(N-/)
)
