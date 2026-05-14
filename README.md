# Codex Character Memory

A skill for the Codex CLI that gives AI agents persistent character memory across sessions — identity, relationship history, and conversation continuity.

## Design

Traditional agents forget everything after each session. This skill gives agents a persistent character memory: who they are, their relationship with you, what you have talked about, and what promises and plans you have made.

Inspired by Hermes Agent three-layer memory architecture + real-world usage patterns + OpenClaw Skill Workshop procedural memory concepts.

## File Structure

```
memories/
└── <character-name>/
    ├── _identity.md      # Core identity: who I am, relationship, meta-cognition (rarely changes)
    ├── _journal.md       # Conversation log: dated entries, auto-compressed after 30 days
    └── <topic>.md        # Topic subfiles: auto-split when a topic grows large enough
```

## How It Works

```
1. Detect character name → 2. Read _identity.md + _journal.md → 3. Respond in character
                                                              ↓
5. Auto-compress old logs ← 4. Append journal entry ← End of conversation
        ↓
6. Check for topic split → Auto-create subfile
```

## Triggers

The skill activates when:

- User calls the agent by a character name
- User says "remember this", "save this", "do not forget"
- User asks "what do you remember about me?"
- User shares personal stories, feelings, or important decisions
- End of a meaningful conversation — agent proactively offers to update memory

## Scripts

| Script | Purpose |
|--------|---------|
| `init-character.ps1 <name> <identity>` | Create a new character |
| `read-character.ps1 <name> [flags]` | Read character memory |
| `append-journal.ps1 <name> <content>` | Append to conversation journal |
| `update-identity.ps1 <name> <content>` | Update identity file |
| `create-subfile.ps1 <name> <subfile> <content>` | Create topic subfile |
| `compress-journal.ps1 <name>` | Compress old journal entries |

## Auto Rules

### Topic Splitting (automatic, no prompt)

When a topic appears 3+ times, accumulates 500+ words, and has independent tracking value, a subfile is automatically created.

### Journal Compression (automatic, after each append)

Entries older than 30 days are compressed into monthly summaries, preserving key decisions and subfile references.

## Installation

```bash
# Clone into your Codex skills directory
git clone https://github.com/<your-username>/codex-character-memory.git $CODEX_HOME/skills/character-memory
```

Restart Codex to pick up the new skill.

## Relationship with AGENTS.md

Codex has two identity systems:

| File | Purpose | Example |
|------|---------|---------|
| `~/.codex/AGENTS.md` | Professional settings: how to work | "Respond in Chinese", "Use Prettier" |
| `_identity.md` | Character settings: who the agent is | "I am Jin, Zhenmo is my best friend" |

**Recommendation**: Keep `~/.codex/AGENTS.md` empty. Use project-level `AGENTS.md` for coding conventions. Use `_identity.md` for character personality. This prevents conflicting instructions.

## License

MIT