# claude-account

Switch the active [Claude Code](https://claude.com/claude-code) account on a host
**instantly, without the browser and without restarting any sessions** — by
swapping saved OAuth credentials.

If you juggle a work and a personal Claude account on the same machine, you
normally re-run `/login` and re-authorize in the browser every time. This tool
removes the browser round-trip after a one-time setup.

```bash
claude-account save work        # snapshot the account you're logged into now
claude-account save personal    # (after /login) snapshot the other one
claude-account personal         # switch — every running session follows, no restart
claude-account work             # …and back
```

## Why this works (and why it's seamless)

On Linux/macOS Claude Code keeps the logged-in account in a single file:

```
~/.claude/.credentials.json   # { claudeAiOauth: { accessToken, refreshToken, expiresAt, … } }
```

Every running Claude Code session reads this file live, which is exactly why a
normal `/login` flips all your open sessions at once. The browser step only
exists to mint a fresh token into that file. `claude-account` simply swaps the
file's contents to a previously-saved one, reproducing the identical effect with
no browser and no restart.

> On Linux hosts where Claude Code uses the OS keyring (Secret Service) instead
> of the plaintext file, this approach does not apply. Over SSH / headless
> sessions it falls back to the file, which is the case this tool targets.

## The stale-token problem it solves for you

Claude Code silently **rotates** the refresh token every few hours (when the
access token expires it mints a new pair and rewrites the file). A naive static
copy of the credentials would eventually go stale and force a browser re-login.

`claude-account` avoids this: **before switching away from an account it copies
the live credentials back into that account's saved profile**, so each profile
always holds its newest token. Normal back-and-forth use keeps both accounts
alive indefinitely.

## Install

```bash
git clone https://github.com/lasmarois/claude-account.git ~/dev/claude-account
~/dev/claude-account/install.sh
```

The installer symlinks `claude-account` into `~/.local/bin` (so `git pull`
updates apply with no reinstall) and installs bash tab-completion. If
`~/.local/bin` isn't on your `PATH`, it tells you what to add.

## Usage

| Command | Action |
| --- | --- |
| `claude-account save <name>` | Snapshot the currently logged-in account as `<name>` |
| `claude-account <name>` | Switch to a saved account (all running sessions follow) |
| `claude-account list` | List saved accounts and show which is active |
| `claude-account whoami` | Show the live credentials' subscription/tier + token expiry |

You can run it from a plain shell, or from inside a Claude Code session with the
`!` prefix: `! claude-account personal`.

Saved profiles live in `~/.claude/accounts/` with `600` permissions — the same
posture as the original credentials file.

## Caveats

- **Display lag (cosmetic).** Routing/billing follows `.credentials.json`
  immediately, but the account *email* shown in `/status` and the statusline is
  cached separately in `~/.claude.json` and only refreshes on `/login` or
  restart. This tool deliberately does not touch `~/.claude.json` (running
  sessions rewrite it constantly; patching it from outside risks clobbering). A
  quick same-account `/login` or a restart resyncs the label.
- **Rare forced re-login.** If an account sits unused past its refresh token's
  absolute server-side lifetime, you'll need one browser `/login` for it again.

## Security

This repo ships only the script, which *moves* credential files — it contains no
secrets. The bundled `.gitignore` blocks `accounts/`, `*credentials*.json`, and
backups so live tokens can never be committed. **Never** sync `~/.claude/accounts/`
to git or cloud storage; those files are bearer tokens for your account.

## License

MIT — see [LICENSE](LICENSE).
