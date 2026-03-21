# Council

An experimental multi-perspective ideation system for Claude Code using
Agent Teams. Each voice is a tradition-rooted archetype that debates
other voices directly — the user witnesses all exchanges verbatim.

**Status:** Experimental. Requires Agent Teams
(`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`).

## Command

`/council` — the single entry point. Spawns persistent voice teammates,
runs debate rounds, writes incremental transcripts, and evolves voices
through scratchpad composting.

## Voice files

See `voices/*.md` — each file IS a voice definition.
The Convener (`convener.md`) is the facilitator, not a council voice.
All others are available for selection during a council session.
Add new voices by creating a new `.md` file in `voices/`.

## Scratchpads

See `scratchpads/README.md`. Private per-voice residue that accumulates
across sessions. Read by a random-access reader (`hooks/scratchpad-reader.sh`)
before each session — no recency bias, no weighting.

## Voice evolution

Voices are living documents. They change through **scratchpad composting**:
a voice reviews its accumulated entries, identifies mature patterns, and
promotes them to its voice file. This happens at the voice's own pace,
not on a fixed schedule.
