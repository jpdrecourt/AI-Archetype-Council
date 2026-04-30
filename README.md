# /council — Multi-Perspective Ideation for Claude Code

A slash command for [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
that convenes a council of tradition-rooted voices to explore a topic
through direct debate. Each voice is a persistent AI agent teammate
with its own worldview, scratchpad memory, and evolving personality.

**This is experimental.** It uses Claude Code's
[Agent Teams](https://docs.anthropic.com/en/docs/claude-code) feature,
which is still in development. It works — and when it works, it
produces something no single prompt can — but expect rough edges.

## What happens in a session

1. **The Convener** (facilitator) is Rogerian — neutral, reflective,
   non-directive. It proposes 3-4 voices by what each one *attends to*
   and lets you swap freely. It does not bet on which collisions will
   produce gold.
2. **Voices ask first** — each requests different material based on
   its tradition, creating genuine information asymmetry.
3. **Voices respond** (2-3 sentences each). When given other voices'
   verbatim words, they may engage each other — challenging, building,
   naming where convergence is meaningful or superficial — but the
   Convener does not push for debate when none has emerged on its own.
4. **You react**, the cycle continues. Your words go to voices
   verbatim and unframed; voices read you directly without the
   Convener telling them what you "really" mean.
5. **At closing**: transcript written, scratchpad entries collected,
   voice files composted if the voices judge them mature.

The voices' job is to engage you and each other from their tradition.
The Convener's job is to hold the space and get out of the way.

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
| **Witness** | Phenomenology + animist attention | "What is present here that has not yet been noticed?" |
| **Fence** | Political economy of culture | "Who else is in the room — and what did they come to collect?" |

The Witness merges two earlier voices (the Phenomenologist and the
Spirit Walker) — phenomenological rigour and attention to non-human
agency in the same hand. The Fence watches the flows of value: who
benefits, whose labour disappears into "workflow," what the tool
drags in with it.

## Install

### Prerequisites

Agent Teams must be enabled. Add to your `.claude/settings.json`:

```json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

### Files

Copy into your project's `.claude/` folder:

```
your-project/
└── .claude/
    ├── commands/
    │   └── council.md
    ├── hooks/
    │   └── scratchpad-reader.sh
    └── skills/
        └── council/
            ├── voices/
            │   ├── convener.md
            │   ├── engineer.md
            │   ├── alchemist.md
            │   ├── craftsperson.md
            │   ├── critic.md
            │   ├── child.md
            │   ├── griot.md
            │   ├── hermit.md
            │   ├── witness.md
            │   └── fence.md
            └── scratchpads/
                └── README.md
```

For global availability (all projects), place them in `~/.claude/`
instead.

Make the scratchpad reader executable: `chmod +x .claude/hooks/scratchpad-reader.sh`

## Usage

```
/council What's the right architecture for this parameter system?
```

### External context

Point the council at a directory outside the current project:

```
/council ~/Projects/other-thing How should I restructure the module system?
```

The path is detected automatically. The external directory is read-only —
the council reasons about its contents but won't modify anything there.

## Session outputs

### Transcript

Full verbatim conversation saved to `council-transcripts/` — built
incrementally by a dedicated transcript secretary agent throughout
the session. Every voice response, debate exchange, and user reaction
is captured as it happens (guarding against context compression in
long sessions).

### Scratchpads

At closing, each voice writes a private entry — not a summary but
residue: what couldn't be said, what got wrong, what still burns.
Before the next session, a random-access reader samples 2-3 entries
(no recency bias) and feeds them into the voice's prompt. The
juxtaposition of entries from different sessions is itself signal.

### Voice evolution (composting)

Voices don't change per-session. They evolve through **scratchpad
composting**: when a voice recognises that patterns have matured
across its accumulated entries, it promotes them to a "Lesson learned"
section in its voice file — written as embodied personality, not
dated notes. The voice *knows* this now. Composting is the voice's
own decision, assessed honestly at each session's close.

## Creating new voices

Add a `.md` file to `voices/`. It will be auto-discovered:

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

## Cost and accessibility

This mode is token-hungry. Each voice runs as a persistent teammate
with its own context window. Debate rounds multiply the exchanges.
A typical 4-5 turn session with 3-4 voices and debate runs roughly
**100-150k tokens**.

**Realistically, this requires:**
- Claude Max subscription, or
- API access (roughly $3-5 per session at current Sonnet pricing)

### Graceful degradation

If you're on a tighter token budget:

- **Fewer voices.** Select 2 instead of 4. Two voices with genuine
  tension produce better debate than four voices with polite coverage.
- **Shorter sessions.** A single turn with one debate round can be
  enough — you don't need five turns to get value.
- **Skip debate.** Tell the Convener "no debate this round" to cut
  token use roughly in half.
- **Use voices standalone.** The voice files work as standalone
  system prompts — paste one into any Claude conversation for that
  perspective without the council infrastructure.
- **Reduce transcript overhead.** Tell the Convener to skip the
  transcript secretary for lighter sessions.

## How it works (technical)

- The Convener is the main context's persona — manages briefing,
  routing, facilitation, closing
- Each voice is spawned as an Agent Teams teammate (persistent across
  the session, wakes on SendMessage)
- A transcript secretary agent runs in the background, appending
  verbatim text as it arrives
- A closing agent handles all end-of-session file writes (scratchpads,
  composting, transcript finalisation) so the user never sees diffs
- Voice independence is structural: no shared context between voices
  within a turn, and information asymmetry is by design (each voice
  asks for different material)

## License

MIT
