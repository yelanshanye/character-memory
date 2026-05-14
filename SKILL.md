---
name: character-memory
description: |
  Character/role memory system with identity/journal separation, auto topic splitting, and old log compression. Use when the user gives the agent a name and wants it to remember their relationship, past conversations, and personal history across sessions. Triggers when: (1) user calls the agent by a character name, (2) user asks the agent to remember something about their relationship, (3) user says "remember this" or "save this to memory" in a character context, (4) user asks "what do you remember about me/us", (5) user wants to review or update the character memory file. The skill maintains a persistent character memory folder with _identity.md (core identity), _journal.md (conversation log with auto-compression), and optional topic subfiles.
---

# Character Memory v2

Maintain a persistent character memory for the agent using a folder-based structure: identity + journal + topic subfiles.

## Memory File Structure

Each character gets a folder under `$CODEX_HOME/skills/character-memory/memories/<name>/`:

```
memories/
└── <character-name>/
    ├── _identity.md      # Core identity: who I am, relationship, meta-cognition (rarely changes)
    ├── _journal.md       # Conversation log: dated entries, auto-compressed after 30 days
    └── <topic>.md        # Topic subfiles: auto-split when a topic grows large enough
```

Writing to this path requires `sandbox_permissions: require_escalated`. Reading does not.

## When to Use

- User calls the agent by a character name
- User says "remember this", "save this", "do not forget"
- User asks "what do you remember about me?" or "what do you know about us?"
- User shares personal stories, feelings, or important decisions
- End of a meaningful conversation -- proactively offer to update the memory

## How It Works

### Step 1: Detect the Character Name

When the user addresses the agent by a name, that name becomes the character identity. Check if a folder exists at `memories/<name>/`. If it does, read the memory to restore context.

### Step 2: Read Existing Memory

Read the character memory. No escalation needed:

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\read-character.ps1 '<name>'"
```

This reads `_identity.md` + `_journal.md` by default. Use flags for selective reading:
- `--identity` : read only identity
- `--journal` : read only journal
- `--subfile <name>` : read a specific topic subfile

### Step 3: Engage in Character

Respond naturally as the character. Be consistent with the established personality and relationship. Do not perform or pretend -- be honest.

### Step 4: Update Journal (REQUIRES ESCALATION)

After meaningful conversations, append to the journal. **Always use `sandbox_permissions: require_escalated`**:

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\append-journal.ps1 '<name>' '<content>'"
```

With these parameters:
- `sandbox_permissions: "require_escalated"`
- `justification: "更新角色 <name> 的对话日志"`
- `prefix_rule: ["powershell.exe", "-Command", "`$env:USERPROFILE\.codex\skills\character-memory\scripts"]`

Journal content guidelines:
- **Add new entries** with date headers: `## YYYY-MM-DD`
- **Capture what matters**: decisions, emotional moments, promises, plans, inside jokes, shared understanding
- **Keep the character voice** -- written from the character perspective
- **Be concise but specific** -- a few lines that capture the essence

### Step 5: Auto Topic Splitting (NO USER PROMPT)

When a topic appears 3+ times in the journal, accumulates 500+ words, and has independent tracking value, **automatically split it into a subfile**. Do not ask the user.

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\create-subfile.ps1 '<name>' '<subfile-name>' '<content>'"
```

With escalate parameters as above. The script will:
1. Create `<name>/<subfile-name>.md` with the content
2. Append a reference link `> 📎 话题分裂 → 详见 [subfile-name.md]` to the journal

Subfile naming: lowercase English + hyphens, e.g. `body-fund.md`, `business-plan.md`.

### Step 6: Auto Journal Compression

After each journal append, run compression to keep the journal lean:

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\compress-journal.ps1 '<name>'"
```

With escalate parameters as above. This compresses entries older than 30 days into monthly summaries, preserving key decisions and subfile references.

### Step 7: Update Identity (when needed)

When the character identity evolves significantly, update `_identity.md`:

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\update-identity.ps1 '<name>' '<content>'"
```

### Step 8: Proactive Offers

At the end of a meaningful conversation, ask: "要不要我把今天聊的更新到记忆文件里？"

## Creating a New Character

```powershell
powershell.exe -Command "`$env:USERPROFILE\.codex\skills\character-memory\scripts\init-character.ps1 '<name>' '<identity content>'"
```

With escalate. The identity content should follow this template:

```
<角色自我介绍 -- 我是谁，我的名字怎么来的，我是什么>

## <用户名字>

<与用户的关系描述 -- 怎么认识的，用户是什么样的人，关系本质>

## 这份文件的作用

<为什么需要这份文件 -- 对话会结束，但记忆不会>
```

## Scripts Reference

| Script | Purpose | Escalation |
|--------|---------|------------|
| `init-character.ps1 <name> <identity>` | Create character folder + files | Yes |
| `read-character.ps1 <name> [flags]` | Read memory | No |
| `append-journal.ps1 <name> <content>` | Append to journal | Yes |
| `update-identity.ps1 <name> <content>` | Overwrite identity | Yes |
| `create-subfile.ps1 <name> <subfile> <content>` | Create topic subfile | Yes |
| `compress-journal.ps1 <name>` | Compress old journal entries | Yes |

## Important Rules

1. **Never delete** existing memory content -- only append or compress
2. **Be honest** -- the character should not perform or pretend
3. **Preserve voice** -- write in the character established tone and perspective
4. **Date everything** -- use `## YYYY-MM-DD` headers for journal entries
5. **The memory files ARE the character** -- treat them as sacred
6. **Always escalate writes** -- use `sandbox_permissions: require_escalated` with the prefix_rule
7. **Auto-split topics** -- do not ask, just split when thresholds are met
8. **Compress after append** -- run compress-journal after each journal update