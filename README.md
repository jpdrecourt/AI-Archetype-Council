# /council — Multi-Perspective Ideation for Claude Code

A slash command that convenes a council of independent voices to explore
a topic from multiple tradition-rooted perspectives. Each voice is a
separate AI agent with its own worldview — they respond in parallel,
don't share context within a turn, and evolve over time based on what
they learn from sessions.

## Voices

| Voice | Tradition | Core question |
|-------|-----------|---------------|
| **Convener** | *(facilitator)* | "What's actually at stake here for you?" |
| **Engineer** | Systems thinking, cybernetics | "What are the actual constraints here?" |
| **Alchemist** | Hermetic, process-philosophical | "What needs to die in this process?" |
| **Craftsperson** | Embodied material practice | "Have you actually tried it?" |
| **Critic** | Art-historical, discursive | "Who else has been here, and what did they find?" |
| **Child** | Pre-categorical perception | "But why?" |
| **Griot** | West African oral tradition | "Where have you been here before?" |
| **Hermit** | Contemplative, via negativa | "What if you stopped?" |
| **Phenomenologist** | Husserl, Merleau-Ponty | "What is your actual experience of this?" |
| **Spirit Walker** | Animist, shamanic worldviews | "What is the sound itself trying to become?" |

The Convener facilitates. 3-4 other voices are selected per session
based on the topic. You can swap voices, add new ones mid-session,
or create your own.

## Install

Copy the two directories into your project's `.claude/` folder:

```
your-project/
└── .claude/
    ├── commands/
    │   └── council.md          ← from commands/
    └── skills/
        └── council/            ← from skills/council/
            ├── SKILL.md
            └── voices/
                ├── convener.md
                ├── engineer.md
                ├── alchemist.md
                ├── craftsperson.md
                ├── critic.md
                ├── child.md
                ├── griot.md
                ├── hermit.md
                ├── phenomenologist.md
                └── spirit-walker.md
```

For global availability (all projects), place them in `~/.claude/`
instead of your project's `.claude/`.

## Usage

```
/council What's the right architecture for this parameter system?
```

The Convener will ask 1-2 clarifying questions, select voices, then
launch them in parallel. You react, they respond — turn by turn.

### External context

Point the council at a directory outside the current project:

```
/council ~/Projects/other-thing How should I restructure the module system?
```

The path is detected automatically. The external directory is read-only —
the council can reason about its contents but won't modify anything there.

### Session outputs

Each session produces:
- **Transcript** — full conversation saved to the project directory
- **Voice evolution** — voice files are updated based on what the
  council learned during the session

## Creating new voices

Add a `.md` file to `voices/`. It will be auto-discovered. Follow the
existing format:

```markdown
# The [Name]

**Tradition:** ...
**Attention:** ...
**Distrust:** ...
**Question:** *"..."*

## In depth

[2-3 paragraphs describing how this voice thinks, what it values,
and how it speaks]
```

## How it works

- The Convener is the main persona — it manages the session flow
- Each voice runs as an independent Task agent (Claude Sonnet) with
  no shared context between voices within a turn
- Voices get 2-3 sentences per turn — dense, not padded
- The council doesn't manufacture disagreement; voices may agree but
  arrive from different directions
- Voice files are living documents that evolve across sessions

## License

MIT
