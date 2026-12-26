# Code Overview: prefer `zat` over `cat` / Read

To see what a source or Markdown file offers before reading its body, run
`zat <FILE>...`: it prints exported signatures (headings for Markdown) with
`L<start>-L<end>` ranges to feed into Read's `offset` / `limit`.

Private symbols are not shown. It exits 1 on directories and on unsupported
types (`.nix`, JSON, YAML, TOML, shell, Lua, Vim script); use Read there instead
of retrying.
