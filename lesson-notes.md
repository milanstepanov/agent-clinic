## Notes on Claude Code

- The goal of these lessons is to understand principles and trade-offs between different agent architectures
- Running Claude Code give great results and higher costs and no control on how the work is done, how many agents are used, etc. 
- Increased context, messier input and drop in the task accuracy (Hong et al., Chroma Research, 2025). Not an issue for frontier (big) models but for smaller ones it is! 
- We can explicitly say to the main agent (terminal prompt) to spawn an agent
- We can chose a cheaper model to run simple tasks and use a bigger model for planning

### Comparison
![alt text](lesson-notes-data/image-cloud.png)

![alt text](lesson-notes-data/image-hybrid.png)

### Promps

```
Look in @specs/mission.md and @specs/tech-stack.md for project details.
Look at the @specs/roadmap.md and:
- Implement each task one at a time from Phase 1 and Phase 2.

Do not fix anything after the subagent. Do a review and provide a list of critical mistakes.
```

```
Look in @specs/mission.md and @specs/tech-stack.md for project details.
Look at the @specs/roadmap.md and:
- Implement Phase 1 using a **new spawned** @general subagent.
- Implement Phase 2 using a **new spawned** @general subagent.

Do not fix anything after the subagent. Do a review and provide a list of critical mistakes.
```

```
Look in @specs/mission.md and @specs/tech-stack.md for project details.
Look at the @specs/roadmap.md and:
- Implement Phase 1 using a **new spawned** Haiku subagent.
- Implement Phase 2 using a **new spawned** Haiku subagent.

Do not fix anything after the subagent. Do a review and provide a list of critical mistakes.
```



### Subagent specialist

```
Read @specs/mission.md, @specs/tech-stack.md, and @specs/roadmap.md. Run only Phase 3.

Read the phase's target files, then delegate this phase exactly once to a fresh `@implementer` subagent with a compact, self-contained packet: repo-relative writable paths, complete required final state, and exact behavior/tests to preserve. Do not refer the child to specification files or include file contents. Do not provide complete files, complete functions, code blocks, pseudocode, or line-by-line implementations. Include exact literals, imports, route signatures, API constraints, test semantics, and preserved behavior when they are contract requirements.

Include this exact instruction: "For every writable file, use `write` with its complete final content; never use `edit`." Do not modify phase files or use another agent.

Tell the child this is its final tool call and it must stop whether it passes or fails: `"docker compose run --rm app uv run pytest`.

After it returns, use only `read` on the reported changed files. Do not use Bash, glob, task, edit, or write. Report the exact validation result, files changed, and only critical contract violations: missing required strings, routes, imports, or unexpected files.
```


### Advice on small computers

- Experiment with small models
- Judge the quality tradeoff
- Lood for new agents harnesses