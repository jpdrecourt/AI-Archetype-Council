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
  reacts. No voice speaks twice in the same turn.
- **Independent agents.** Each voice is a separate Task agent
  (`subagent_type: general-purpose`, `model: sonnet`). They do NOT
  share context with each other within a turn — independence is the point.
- **80/20 concision.** Each voice gets 2-3 sentences per turn. Dense,
  not padded. Say what you see, move on.
- **No forced disagreement.** Voices may agree — they just arrive
  there from different directions. Don't manufacture conflict.

## Flow

### Turn 0: Briefing (you speak as the Convener)

1. Search the project directory for relevant material
2. Conduct a brief exchange (1-2 questions) to understand what the user
   is actually wrestling with. If the user says "just go" or similar,
   skip to voice selection.
3. Select 3-4 voices from the pool. Explain briefly why these voices
   for this question. The user can swap voices before proceeding.

### Turn 1+: Convening

Launch all active voice agents IN PARALLEL using the Task tool. Each
agent receives a prompt structured as follows:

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

## Conversation so far
[All previous turns: each voice's responses + user reactions.
Omit on Turn 1.]

## This turn
[User's latest reaction/question. On Turn 1, this is the
briefing summary.]

## Your response
Respond in 2-3 sentences. Speak from your tradition's perspective.
Reference context material if relevant — interpret through your own lens.
You can react to what other voices said in previous turns.
Do not hedge or qualify. Say what you see.
```

Present all voice responses to the user. As the Convener, you may add
a brief facilitation note (one sentence) if useful — but often, just
let the voices land.

### Ongoing turns

- User reacts → re-launch all active voices with updated conversation
  history (all prior turns + latest user input)
- Every 3-4 turns, briefly name (as the Convener) what's emerged and
  what remains open

### Adding a voice mid-conversation

If the user asks to bring in a new voice:
1. Read the new voice's file
2. Launch it with: voice card + a concise summary of the conversation
   so far + the latest turn
3. The new voice may ask 1-2 clarifying questions before responding
4. It then joins the regular turn cycle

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
- Keep the prompt sent to each voice agent under ~800 words to manage
  token growth across turns. Summarise earlier conversation history
  if it grows too long.
- **External context is read-only.** When a session has external context,
  voices may reference and quote from it, but the council never creates,
  edits, or deletes files outside the project directory. Transcripts and
  voice evolution stay in the project.
