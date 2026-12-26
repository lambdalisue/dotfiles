# Call gh as `gh as -q gh …`

Several GitHub accounts are logged in here, and a bare `gh` speaks as one active
account: a repository that account cannot see is reported as nonexistent
(`Could not resolve to a Repository`, 404, 403). `gh as` picks the account from
the current directory's remote:

```sh
gh as -q gh pr list
gh as -q gh api repos/{owner}/{repo}/issues
```

- Never `gh auth switch`: the active account is global to the machine, so it
  breaks concurrent sessions.
- Only `gh auth …` runs bare; `gh as` refuses it.
- In a skill's `` !`…` `` line write `gh as -q gh …` too, with `Bash(gh as:*)`
  in `allowed-tools`: the harness runs it before any rule can apply.
