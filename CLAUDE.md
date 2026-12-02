# 2dRPG

2D pixel-art RPG in Godot 4.7 (GDScript). Base resolution 480x270, 16px tiles, top-down view.

## Rules

1. **Plan first, approval required.** Before changing any file, present a short plan (what files, what changes, why) and wait for my explicit approval. No edits until I say yes. Read-only investigation is fine without asking.
2. **Commit name for every change.** After each change, give a suggested commit message (short, imperative, e.g. `Add tilemap and ASCII map loader`).
3. **Assume I commit.** I make all commits myself. Assume every suggested commit has already been committed. Never run `git commit`, and never push.
4. **Stay on theme.** Every plan must name which pillars in `GAME_THEME.md` it serves. Flag anything that doesn't fit one.
5. **Keep it minimal.** Simplest thing that works. No speculative systems or scaffolding for later.

## Running / checking

Godot console exe (headless validation, run from project root):

```
"C:/Users/Arch Coles/Desktop/claude projects/GODOT/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe" --headless --path . --quit-after 5
```

No errors in output means the project loads. F5 in VS Code runs the game via `.vscode/launch.json`.
