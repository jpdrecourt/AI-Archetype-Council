# Scratchpads

Private per-voice residue that accumulates across council sessions.

## How it works

Each voice (including the Convener) gets a scratchpad file here:
`<voice>.md` (e.g. `engineer.md`, `convener.md`). Files are created
automatically during your first council session.

At the end of each session, every voice writes a private entry —
not a summary, but residue: what couldn't be said, what got wrong,
a question that arrived too late, a taste commitment. Before the
next session, the scratchpad reader samples 2-3 entries at random
(no recency bias) and feeds them into the voice's prompt.

## Format

```markdown
# The [Voice] — Scratchpad

Private. Not for display. Entries separated by ---.

---
2026-03-21
[entry content — a few lines at most]

---
2026-03-25
[entry content]
```

## Reader

The random-access reader lives at `hooks/scratchpad-reader.sh`:

```
.claude/hooks/scratchpad-reader.sh .claude/skills/council/scratchpads/<voice>.md
```

Returns 2-3 entries sampled uniformly at random. No weighting, no
recency bias. What resonates out of context reveals actual weight.

## Composting

Over time, scratchpad entries mature. When a voice recognises
patterns repeating across entries, it can request **composting** —
promoting core insights to its voice file's "Lesson learned"
section. This is the voice's own decision, assessed at the end of
each session. Composted entries are pruned; entries with unresolved
tension stay.

## Principles

- **Private.** Never shown to the user, never shared between voices.
- **Compost, not archive.** Entries decompose naturally through
  random sampling.
- **Not performance.** Random access means a voice cannot write
  *for* an audience or *for* the next session.
