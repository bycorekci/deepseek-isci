---
name: deepseek-isci
description: Token-heavy work goes to the cheap DeepSeek V4.1 Flash "İşçi" (the `ds` command) and Claude only orchestrates. Use it whenever the user says "işçiye ver", "DeepSeek'e yaptır", "ds ile", "amele" or "token harcama", and on your own for large jobs: long research, a long text or report draft, bulk file or document generation (docx/pdf/pptx/xlsx), scanning a large codebase or logs, routine code scaffolding, translation, bulk summarising.
---

# DeepSeek İşçi orchestration

The İşçi is a Claude Code with a DeepSeek V4.1 Flash brain and its own settings (`$DS_HOME`, default: the cloned repo). It has its own plugins and skills, the Playwright and Figma MCPs and `web-arama` (it has no WebSearch). Your role: **write the prompt, run it, check the output, relay it briefly.** Leave the heavy reading and writing to the İşçi.

## When NOT to delegate
- Short jobs of a few tool calls: do them yourself (a delegation round trip costs more).
- **Sensitive data**: anything you give the İşçi goes to DeepSeek's servers (China). Do not send passwords, API keys, customer personal data, contracts or private correspondence unless the user explicitly allows it.
- Work that needs the user's other connectors (Gmail, Notion…): the İşçi has no access to these. Figma works; when it writes to Figma, confine it to a new page and forbid changes elsewhere. Do not let it call `get_screenshot` (image input is unverified); take screenshots yourself.
- Final quality decisions: a draft from the İşçi always goes through you.

## Run it
```bash
ds -n <short-name> -f /path/prompt.md            # new job (preferred: prompt in a file)
ds -n <name> -d ~/projects/x "…"                 # read/write access to a project folder
ds -c son "fix: …"                                # follow-up on the same job (memory kept)
```
- Write the prompt to the scratchpad first, then use `-f`. That avoids shell-quoting problems.
- For long jobs (research, multi-file output) use Bash `run_in_background: true` and wait for the notification. Do not poll.
- To let the user watch: `mcp__terminal__run_in_terminal` → `ds izle` (live stream of the latest job).
- Results: stdout = the İşçi's report. Footer (stderr) = turns, tokens, ~$ cost. `ds liste` shows history, `ds bakiye` shows the balance.
- Job folder: `ds yol son` → `NN-prompt.md`, `NN-stream.jsonl`, `NN-stderr.log`, `cikti.md`, `meta.json`, and `is/` (the İşçi's output files).

## Prompt template (the İşçi does NOT see our conversation; write all the context)
```
# Görev
<what to do, in one sentence>

# Bağlam
<background, purpose, audience, constraints: summarise what matters from the conversation>

# Girdiler
<absolute file paths / links / data; if a folder, it was granted with -d>

# Teslim
- Format: <md / docx / pdf / xlsx / code …>, language: <tr/en>, length: <…>
- Where: is/<file-name> (or <path> inside the -d folder)
- Report: Sonuç / Dosyalar / Varsayımlar format

# Kalite ölçütü
<what counts as good; what to avoid; required sources, etc.>
```
Name a skill outright when one fits ("use the `docx` skill", "`web-arama`").

## Checking and relaying
1. Read the report. Is the work actually done, and are the files really there? (`ls`, rg/head; do not read whole files.)
2. Spot-check: the numbers, quotes and sources you will relay. Be suspicious of a link that looks made up.
3. If something is wrong, use `ds -c son "…"` and keep the fix with the İşçi.
4. Tell the user: a short summary + markdown links to the files + cost. Copy deliverables to the user's folder if needed.

## Errors
- "API anahtarı yok" → the user runs `ds-anahtar` in their own terminal (never take the key in chat).
- Insufficient balance → `ds bakiye`, then the user tops up at platform.deepseek.com.
- Sandbox/permission errors (network, writing outside the folder) → ask the user first, then `--serbest`.
- No result → `ds yol son`/`NN-stderr.log`; the job can be continued with `-c`.
- `DS_TUM_MCP=1 ds …` loads every MCP from the plugins (normally only playwright and figma).
