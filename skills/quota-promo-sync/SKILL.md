---
name: quota-promo-sync
description: On-demand (manual trigger only) unified AI quota refresh, WorkBuddy expiring credit alert check, and official free/promo API + vendor check-in sync for agent-matrix.
---

# Quota & Promo Sync (Manual-Trigger Only)

Use this skill ONLY when the user explicitly asks to sync AI quotas, discover new free LLM API tiers, or inspect expiring credits/promos. Never attach a Playwright/browser scraper or `*2api` wrapper to this workflow.

## Step 1: Refresh Live Quota & Usage Telemetry
Run inside `/Users/kucia/Documents/Playground/agent-matrix`:
```bash
python3 scripts/maintenance/probe-quota-ledger.py --apply
python3 scripts/maintenance/model-drift --json
```
Check:
- `workbuddy_cn.credits.expiring_within_7d` — prioritize burning expiring credits on `glm-5.3-flash` / `deepseek-v4.1-flash` (`task_capability > expiring_credits > efficiency_and_preservation`).
- `telemetry.wb_shim.rate_limited_429` — inspect whether `hy4free` or flash tiers are hitting upstream caps.
- `openrouter.free_daily_remaining` and `magpie_antigravity` 7d/5h windows.

## Step 2: Audit Phase 3 Official Free API Keys & Fetch OSS Tracker
```bash
python3 scripts/maintenance/sync-free-promos.py --fetch-oss --check-social
```
This reports (without printing secrets):
- Which Phase 3 official keys exist in `~/.hermes/.env` (`DASHSCOPE_API_KEY`, `ARK_API_KEY` / `VOLCENGINE_ARK_API_KEY`, `GROQ_API_KEY`, `CLOUDFLARE_API_TOKEN`, `SCNET_API_KEY`, `NVIDIA_API_KEY`, `GOOGLE_API_KEY`, `OPENROUTER_API_KEY`).
- Fresh provider sections parsed from `mnfst/awesome-free-llm-apis` (fallback `open-free-llm-api/awesome-freellm-apis`).
- Human-only desktop/app promo reminders (`Doubao.app`, `QoderWork CN`, `Qianwen.app`, `WorkBuddy` daily bonus packs).

## Step 3: Optional Web / Social Discovery
If the user asks for the latest vendor promos (e.g., 豆包 / 通义千问 / 阿里云百炼 / 火山方舟 / CodeBuddy):
- Run targeted `search_web` queries or `agent-reach` CLI channels explicitly approved for the user.
- Update `configs/quota-ledger.yaml` `monitor_only` / official pool notes via reviewed change, and validate with:
```bash
python3 -m pytest tests/test_routing_policy.py tests/test_quota_probe.py -q
python3 tests/mdvk/run_mdvk.py
```
