# AT-SKILLs

**AT | PROGRAMMER : AMIR TAHERI**  
GitHub: https://github.com/AMIRTHRI/AT-SKILLs

Central, extensible catalog of agent Skills. Each skill lives in `skills/<skill-id>/SKILL.md` with optional references, templates, assets, and scripts.

## Install

Linux / macOS:
```bash
curl -fsSL https://raw.githubusercontent.com/AMIRTHRI/AT-SKILLs/main/install.sh | bash
```
For safer review-first installation, clone this repository and run `./install.sh`.

Windows PowerShell:
```powershell
git clone https://github.com/AMIRTHRI/AT-SKILLs.git
cd AT-SKILLs
.\\install.ps1
```

The installer discovers every immediate folder under `skills/` that contains `SKILL.md`, so future skills are included automatically on the next installer run. Default install target is `~/.agents/skills` (Windows: `$HOME\\.agents\\skills`). Override with `AT_SKILLS_HOME` on POSIX or `-InstallRoot` in PowerShell. Host runtimes may require a different skill directory; consult their official docs.

## Add a skill

Create `skills/<descriptive-skill-id>/SKILL.md`. Add references/templates inside that folder. Keep one self-contained skill per directory. Do not place secrets in the repository.

## Design

- CLI-only installer for Linux, macOS, and Windows PowerShell.
- Red progress indicator on terminal; truecolor red on POSIX and native progress UI on Windows.
- Stages each skill before replacement.
- No administrator/root requirement.
- No embedded credentials.
- Future skills discovered dynamically.

## Current catalog

- `at-github-intelligence` — repository research, analysis, ranking, installation verification, and authorized GitHub engineering.

**Creator:** PROGRAMMER : AMIR TAHERI  
**Brand:** AT
