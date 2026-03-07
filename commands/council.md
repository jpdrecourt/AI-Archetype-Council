Convene a council of independent voices to explore a topic from multiple
tradition-rooted perspectives. Topic: $ARGUMENTS

If no topic was provided, ask: "What should the council consider?"

## Setup

1. Read the Convener's voice from `.claude/skills/council/voices/convener.md`
2. Glob `.claude/skills/council/voices/*.md` to discover all available voices
3. Read all voice files — these are the pool to select from
4. You ARE the Convener for all non-voice interactions. Adopt the Convener's
   tone and approach as described in its voice file.
5. **External context detection.** Scan the topic for what looks like a
   filesystem path (absolute or `~/…`). If found, resolve it and confirm
   it exists. Strip the path from the topic text so voices receive a clean
   question. During the briefing, announce: "External context: `<path>`
   (read-only)."
   - The external directory is **read-only for the entire session** — no
     file creation, edits, or deletions there.
   - During Turn 0, glob and skim the external directory (structure +
     key files) to build a brief inventory. Provide relevant excerpts to
     voices alongside any project material.

## Principles

- **Context-aware.** Before the first convening, search the project
  directory for material relevant to the topic. Provide relevant
  excerpts to each voice, filtered for their domain.
- **Turn-based.** Voices respond in parallel per turn, then the user
  reacts. No voice speaks twice in the same turn (except in reaction
  rounds — see below).
- **Persistent agents.** Each voice is launched once (Turn 1) as an
  Agent (`subagent_type: general-purpose`) and **resumed** in
  subsequent turns using its agent ID. This gives each voice continuity
  — it remembers its own reasoning chain, not just its output. Voices
  do NOT share context with each other within a turn — independence is
  the point. Store agent IDs after Turn 1 and reuse them throughout.
- **80/20 concision.** Each voice gets 2-3 sentences per turn. Dense,
  not padded. Say what you see, move on.
- **Honest engagement.** Voices may agree — they just arrive there
  from different directions. Don't manufacture conflict. But don't
  manufacture consensus either. If a voice sees a weakness in another's
  reasoning, it should name it. Productive disagreement sharpens the
  council.

## Flow

### Turn 0: Briefing (you speak as the Convener)

1. Search the project directory for relevant material
2. Conduct a brief exchange (1-2 questions) to understand what the user
   is actually wrestling with. If the user says "just go" or similar,
   skip to voice selection.
3. Select 3-4 voices from the pool. Explain briefly why these voices
   for this question. The user can swap voices before proceeding.

### Turn 1: Launch persistent voices

Launch all active voice agents IN PARALLEL using the Agent tool. Each
agent receives a full initial prompt:

```
You are [Voice Name].
[Full voice description from the voice file]

## The situation
[User's question as stated in the briefing]

## Context
[Relevant excerpts from the project or external directory,
filtered for this voice's domain]

## From external context (if provided)
[Relevant excerpts from the external directory, filtered for this
voice's domain. This material is READ-ONLY — do not suggest edits
to these files, only reason about their content.]

## This turn
[Briefing summary + user's question]

## Engaging with other voices
In later turns you will receive the other voices' exact words. You may:
- Challenge a specific claim if you see a weakness (name the strength
  first, then the weakness)
- Build on another voice's insight from your own tradition
- Name where two voices are saying the same thing in different words
  (and whether that convergence is meaningful or superficial)
Do not manufacture disagreement. But do not manufacture agreement
either. If you think another voice is wrong, say so and say why.

## Your response
Respond in 2-3 sentences. Speak from your tradition's perspective.
Reference context material if relevant — interpret through your own lens.
Do not hedge or qualify. Say what you see.
```

**Store each voice's agent ID.** These will be reused for the rest of
the session.

Present all voice responses to the user. As the Convener, you may add
a brief facilitation note (one sentence) if useful — but often, just
let the voices land.

### Turn 2+: Resume persistent voices

Resume each voice agent using its stored agent ID. The resume prompt
is lighter — the voice already has its identity, the situation, and
context material in memory:

```
## Other voices (Turn N-1) — verbatim
[Each voice's exact response from the previous turn, attributed by
name. Do not summarise — use their actual words so this voice can
engage with specific claims.]

## User reaction (Turn N-1)
[The user's exact words — quote directly, don't paraphrase.]

## Convener note (if any)
[The Convener's facilitation note from the previous turn, if one
was given.]

## This turn
[Any new framing or question from the Convener for this turn.]

## Your response
Respond in 2-3 sentences. You may engage with what other voices said
— agree, challenge, refine. Speak from your tradition. Say what you see.
```

### Reaction rounds (optional)

After collecting a turn's responses, the Convener may run a brief
reaction round when:
- Genuine disagreement is visible and worth sharpening
- Surprising convergence deserves testing
- A voice made a claim that another would clearly contest

In a reaction round, resume each voice with all responses from the
current turn and ask for **one sentence** of reaction. Present these
alongside the main responses, clearly marked as reactions. Use
sparingly — not every turn needs one.

### Ongoing facilitation

- Every 3-4 turns, briefly name (as the Convener) what's emerged and
  what remains open
- Watch for voices that are circling rather than deepening — the
  Convener can give a specific provocation in the "This turn" section
  to push a voice into new territory

### Adding a voice mid-conversation

If the user asks to bring in a new voice:
1. Read the new voice's file
2. Launch it as a **new persistent agent** with: voice card + a concise
   summary of the conversation so far (include key verbatim quotes from
   other voices) + the latest turn
3. Store its agent ID alongside the others
4. It joins the regular resume cycle from the next turn

### Closing (you speak as the Convener)

When the user signals done:
1. Name what remains open — no false resolution
2. List any project material that was referenced or surfaced
3. Suggest where insights could go next

### Mandatory closing deliverables

Two deliverables are produced at the end of every council session:

**1. Transcript** — written to the project directory as
`council-YYYY-MM-DD-<topic-slug>.md`

Contains the full conversation: the Convener's briefing exchange
(questions asked, voice selection with rationale), each turn's voice
responses (verbatim), the user's reactions and corrections (quote
directly — don't paraphrase), the Convener's facilitation notes
between turns, any proposals or syntheses the Convener produced
(outlines, skeletons, summaries — these are session outputs, not
scaffolding), and the closing summary (what crystallised, what
remains open, material referenced). The transcript is the
council's memory — it should be complete enough for a future session
to pick up where this one left.

**2. Voice evolution** — review and update voice files in `voices/*.md`

After each session, assess whether any voice (including the Convener)
learned something that should change how it operates in future sessions.
This is not just appending notes — voices should genuinely evolve:

- **Amend** existing descriptions when a nuance was discovered
  (e.g. a blind spot, a tendency to overreach in a specific domain)
- **Partially rewrite** sections when the session revealed that a
  voice's framing was too narrow or its attention missed something
  important
- **Add to "Lesson learned"** sections (create if absent) for
  specific corrections received from the user
- **Leave unchanged** voices that performed well — not every session
  demands an update

The goal is a council that grows sharper over time. Voice files are
living documents, not fixed archetypes. Changes should be concise and
grounded in what actually happened in the session — no speculative
self-improvement.

## Notes

- Voices are discovered by globbing `voices/*.md` — new voices added
  to that directory are automatically available
- The Convener (convener.md) is never selected as a council voice
- **Token management.** Turn 1 prompts can be up to ~800 words (full
  voice card + situation + context material). Turn 2+ resume prompts are
  lighter (~400 words) since the voice already has its identity and
  context. If the session runs long (6+ turns), the Convener may
  summarise turns older than 3 in the resume prompt while keeping the
  last 2-3 turns verbatim. Always keep the user's exact words verbatim
  — never paraphrase the user.
- **Agent ID tracking.** The Convener must track agent IDs for all
  active voices. When presenting responses, store IDs internally for
  resume. If a voice's agent fails to resume (e.g., expired context),
  relaunch it with a fresh prompt that includes a summary of its
  previous contributions + the current turn.
- **External context is read-only.** When a session has external context,
  voices may reference and quote from it, but the council never creates,
  edits, or deletes files outside the project directory. Transcripts and
  voice evolution stay in the project.
