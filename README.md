# deepseek-isci

`ds` runs a second, sandboxed Claude Code whose model is DeepSeek, through DeepSeek's Anthropic-compatible API. Your main Claude session acts as the orchestrator: it writes the brief and checks the result. The cheap "İşçi" (Turkish for *worker*) does the token-heavy part, such as long drafts, bulk document generation, log scanning or research.

- **Isolated.** It has its own `CLAUDE_CONFIG_DIR`, settings, plugins and history, and never touches your `~/.claude`. It runs in a clean environment, so none of your session's Anthropic variables leak into it.
- **Safe by default.**
  - The worker writes only to its job folder and to folders you pass with `-d`.
  - Bash runs in the macOS sandbox, and its network access is limited to a search allowlist.
  - `sudo`, `git push`, `security` and `osascript` are denied.
  - It cannot read `~/.ssh`, `~/.aws`, `.env` files or the Keychain.
- **Key in the Keychain.** The API key is stored in the macOS Keychain, never in a file.
- **Jobs you can audit and resume.** Every job gets a folder with the prompt, the stream-json log, the final report and a `meta.json` with token usage and cost. You can continue a job with its memory intact.
- **Web search without WebSearch.** A small `web-arama` skill gets Bing or DuckDuckGo results that the worker then reads with WebFetch.

The CLI and the worker's prompts are in Turkish. The worker answers in the language of the task.

## Requirements

- macOS (it uses the Keychain and the Claude Code sandbox). On Linux, set `DEEPSEEK_API_KEY` and skip `ds-anahtar`; expect rough edges.
- [Claude Code](https://claude.com/claude-code): the `claude` command on your PATH, the desktop app's bundled binary, or `DS_CLAUDE=/path/to/claude`.
- `jq`, `python3`. `npm` is optional.
- A DeepSeek API key with balance: <https://platform.deepseek.com/api_keys>

## Install

```bash
git clone https://github.com/Bycorekci/deepseek-isci ~/DeepSeek-Isci
```
```bash
~/DeepSeek-Isci/install.sh
```
```bash
ds-anahtar
```

`install.sh` does the following:
- copies `templates/` to `config/` (it never overwrites existing files)
- creates a Python venv and installs the document libraries
- installs the Node packages
- symlinks `ds` and `ds-anahtar` into `/opt/homebrew/bin`, `/usr/local/bin` or `~/.local/bin`
- optionally installs the orchestrator skill into `~/.claude/skills/`

`ds-anahtar` reads the key without echoing it, saves it to the Keychain and shows your balance.

## Usage

```bash
ds "görev"                  # start a job, print the report
ds -f prompt.md             # read the task from a file (- = stdin)
ds -c son "düzelt: …"       # continue the last job (same memory)
ds -d ~/projects/x "…"      # grant read/write to a folder (repeatable)
ds -n rapor -v "…"          # name the job folder, stream progress live
ds --json "…"               # print a JSON summary instead of the report
ds --serbest "…"            # no sandbox, no permission rules: use with care

ds izle [job]               # follow a running job
ds goster [job]             # print a job's last output
ds liste [N]                # recent jobs with cost
ds yol [job]                # path of a job folder
ds sohbet                   # interactive worker in the current folder
ds bakiye                   # DeepSeek balance
ds plugin …                 # the worker's plugin manager
ds claude …                 # raw claude with the worker's config
```

A footer on stderr shows turns, tokens and the estimated cost. Prices are in `bin/ds` (`P_IN`, `P_CACHE`, `P_OUT`); adjust them if DeepSeek's pricing changes.

### Using it from Claude Code

`claude-skill/deepseek-isci/SKILL.md` teaches your main Claude how to work with the worker:
- when to delegate and when not to
- a prompt template (the worker does not see your conversation)
- how to check the output before relaying it

## Layout

| Path | |
|---|---|
| `bin/ds`, `bin/ds-anahtar` | The CLI and the key helper (bash 3.2 compatible) |
| `templates/settings.json` | Model mapping, permissions, sandbox, plugins |
| `templates/CLAUDE.md` | The worker's rules and report format |
| `templates/mcp.json` | MCP servers the worker loads (Playwright, Figma) |
| `templates/skills/web-arama/` | Search skill + `ara.py` |
| `claude-skill/deepseek-isci/` | Orchestrator skill for your main Claude Code |
| `config/`, `sessions/`, `venv/`, `node/node_modules/` | Created at install/run time, git-ignored |

Environment overrides:
- `DS_HOME`: root folder. Defaults to the repo that contains `bin/ds`.
- `DS_CLAUDE`: path to the claude binary.
- `DEEPSEEK_API_KEY`: used when there is no Keychain entry.
- `DS_TUM_MCP=1`: load every MCP from plugins, not only `mcp.json`.

## Privacy

Everything you give the worker is sent to DeepSeek's API. Do not hand it credentials, customer personal data or anything you would not paste into a third-party service. The worker's output is a draft: review it before you use it.

## Uninstall

```bash
rm "$(command -v ds)" "$(command -v ds-anahtar)"
```
```bash
security delete-generic-password -s deepseek-isci
```
```bash
rm -rf ~/DeepSeek-Isci ~/.claude/skills/deepseek-isci
```

---

## Türkçe özet

`ds`, beyni DeepSeek olan ayrı bir Claude Code çalıştırır. Ana Claude oturumun emri yazar ve sonucu kontrol eder; token yiyen işi ucuz işçi yapar. Ayarları `config/` klasöründedir, `~/.claude`'a dokunmaz. API anahtarı Keychain'de durur. Kurulum için yukarıdaki üç komutu çalıştır, sonra `ds "görev"` yaz. İşçiye verdiğin her şey DeepSeek sunucularına gider; hassas veri verme.

## License

[MIT](LICENSE) © 2026 Bycorekci, VEFK Media and 3ON
