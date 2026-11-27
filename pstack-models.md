# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# `inherit-parent` or `auto` as a value: the role runs on the parent chat model (omit the subagent `model`). Alias entries in a panel list still count toward its fan-out.
# defaults: 2
# budget: high (opc-default, off_peak_cst)
feature, refactoring: workbuddy-cn/deepseek-v4.1-flash-high
bug-fix: workbuddy-cn/deepseek-v4.1-flash-high
perf-issue: workbuddy-cn/glm-5.3-flash-high
hillclimb: workbuddy-cn/kimi-k3.1-pro-high
judgment and prose: antigravity/gemini-4-hydrogen-high
hardest tasks: antigravity/claude-opus-5-5-high
reflect tooling: workbuddy-cn/deepseek-v4.1-flash-high
reflect judgment, divergent, synthesizer: antigravity/gemini-4-argon-high
arena runners: antigravity/claude-sonnet-5-5-high, antigravity/gemini-4-argon-high, workbuddy-cn/kimi-k3.1-pro-high, workbuddy-ai/glm-5.3-flash-high
arena cross-judge pool: antigravity/claude-opus-5-5-high, antigravity/gemini-4-argon-high, antigravity/gemini-4-hydrogen-high
swarm workers: workbuddy-cn/deepseek-v4.1-flash-high
architect runners: antigravity/claude-sonnet-5-5-high, antigravity/gemini-4-argon-high, antigravity/gemini-4-hydrogen-high
interrogate reviewers: antigravity/claude-sonnet-5-5-high, antigravity/gemini-4-argon-high, workbuddy-cn/glm-5.3-max, workbuddy-ai/glm-5.3-flash-high
