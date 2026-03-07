# /council — Multi-Perspective Ideation for Claude Code

A slash command for [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
that convenes a council of independent voices to explore a topic from
multiple tradition-rooted perspectives.

Each voice is a separate AI agent with its own worldview. They respond
in parallel, don't share context within a turn, and — critically —
**evolve over time**. After each session, voice files are reviewed and
updated based on what happened: blind spots get corrected, framings get
sharpened, lessons get recorded. The voice files are the council's
long-term memory. AI models are stateless by nature; these markdown
files give each voice a persistent, growing personality that carries
across sessions.

## Two versions

The repo includes two versions of the command. Install whichever fits
your needs — or both (you'll get `/council` and `/council-lite`).

| | `/council` | `/council-lite` |
|---|---|---|
| **Voice agents** | Persistent — launched once, resumed via agent ID across turns | Stateless — re-launched each turn with full conversation history |
| **Voice continuity** | Each voice remembers its own reasoning chain | Each voice gets a summary of prior turns |
| **Cross-voice engagement** | Explicit instructions for challenging, building on, and naming convergence between voices | Voices can react to previous turns but with lighter guidance |
| **Reaction rounds** | Optional intra-turn reaction rounds for sharpening disagreement or testing convergence | None |
| **Facilitation** | Convener can provoke voices that circle; periodic synthesis of what's emerged | Periodic synthesis only |
| **Token cost** | Higher — persistent agents accumulate context | Lower — each turn is self-contained |
| **Complexity** | More moving parts (agent ID tracking, resume prompts) | Simpler flow, easier to follow |

**Start with `/council-lite`** if you want something lightweight, or if
you're running shorter sessions (2-3 turns). **Use `/council`** when you
want deeper multi-turn deliberation where voices genuinely build on each
other's reasoning.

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
    │   └── council.md          ← pick one (or both)
    │   └── council-lite.md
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

Each session produces two deliverables:

- **Transcript** — full conversation saved to the project directory,
  complete enough for a future session to pick up where this one left
- **Voice evolution** — voice files are reviewed and updated based on
  what the council learned. This is the feedback loop: voices amend
  their own descriptions when they discover a blind spot, record
  lessons from user corrections, and sharpen their framing over time.
  A council that has run 20 sessions sees differently from one that
  just started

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
- Each voice runs as an independent agent with no shared context
  between voices within a turn
- Voices get 2-3 sentences per turn — dense, not padded
- The council doesn't manufacture disagreement or consensus; voices
  may agree but arrive from different directions, and they name
  weaknesses when they see them
- Voice files are living documents that evolve across sessions

## Cost

The council is designed to be economical. Each voice agent runs on
Sonnet (not Opus) with a compact prompt and returns 2-3 sentences.
With 3-4 voices per turn, a typical turn costs roughly 4-5k input
tokens and a few hundred output tokens per voice. The independence
constraint — no shared context between voices — is what keeps it
cheap: each agent has a small, self-contained context window. Only
the Convener (the main conversation) accumulates the full session
history.

The persistent version (`/council`) uses more tokens over long sessions
because each voice's agent accumulates its own reasoning history. The
lite version (`/council-lite`) stays flatter since voices are stateless,
but pays a per-turn cost to re-send conversation history.

## License

MIT
