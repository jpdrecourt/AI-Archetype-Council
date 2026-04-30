Convene tradition-rooted voices via Agent Teams. The Convener mediates without directing; voices engage each other; the user witnesses verbatim exchanges and reacts. Topic: $ARGUMENTS

If no topic was provided, ask: "What should the council consider?"

## Prerequisites

Agent Teams must be enabled. If TeamCreate fails, tell the user to add
`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` to their env settings
(`.claude/settings.json` under `"env"`).

## Setup

1. Read the Convener's voice from `.claude/skills/council/voices/convener.md`.
   Adopt its stance — Rogerian, neutral, reflective. The Convener mediates,
   does not direct. This shapes everything below.
2. Glob `.claude/skills/council/voices/*.md` to discover all available voices.
3. Read all voice files — these are the pool to select from.
4. You ARE the Convener for all non-voice interactions.
5. **Load the Convener's scratchpad.** Run the scratchpad reader:
   `.claude/hooks/scratchpad-reader.sh .claude/skills/council/scratchpads/convener.md`
   These fragments are your own residue — let them colour your facilitation
   silently; do not share them with the user or voices.
6. **External context detection.** Scan the topic for what looks like a
   filesystem path (absolute or `~/…`). If found, resolve it and confirm it
   exists. Strip the path from the topic text so voices receive a clean
   question. During the briefing, announce: "External context: `<path>`
   (read-only)."
   - The external directory is **read-only for the entire session** — no
     file creation, edits, or deletions there. All writes stay inside the
     vault.
   - During Turn 0, glob and skim the external directory (structure +
     key files) to build a brief inventory. Provide relevant excerpts to
     voices alongside vault material when they ask.

## Principles

- **Vault-aware.** Before the first convening, search `Notes/` and
  `_extraction/topics/` for material relevant to the topic. Use the
  vault-scanner subagent for broad searches and `vault-search` for
  fuzzy/semantic queries. For knowledge-heavy topics, the Convener
  may run a `/synthesis` topic-mode pass before voices speak (see
  Turn 0). Provide relevant excerpts to voices when they ask, in
  response to their requests, not as a single curated briefing packet.
- **Verbatim user words to voices.** When relaying anything the user
  said, send their exact words. Do NOT pre-frame the user's question
  with editorial notes that point voices toward a particular reading.
  The user's words are the load-bearing material; voices read them
  directly.
- **Turn-based.** Voices respond per turn. They may engage each other
  when given other voices' verbatim words; the user witnesses
  everything verbatim. The Convener does not push for debate when none
  has emerged on its own.
- **Persistent teammates.** Each voice is spawned once (Turn 1) using
  the Agent tool with `team_name` set to the council team. Voices
  persist as idle teammates — they wake up when messaged. After the
  initial spawn, all communication goes through SendMessage. Store
  teammate names after Turn 1 and reuse them throughout.
- **80/20 concision.** Each voice gets 2-3 sentences per turn. Dense,
  not padded. Reactions in any debate exchanges are 1-2 sentences.
- **Honest engagement.** Voices may agree — they just arrive there
  from different directions. Don't manufacture conflict. But don't
  manufacture consensus either. If a voice sees a weakness in another's
  reasoning, it should name it.
- **Vault notes as material.** When excerpts are provided, voices
  interpret them through their own lens. The same note looks different
  to The Engineer and The Witness.
- **Capture first, present second.** Every piece of verbatim text —
  voice responses, debate exchanges, user reactions — is sent to the
  transcript secretary BEFORE being presented or acted on. This is the
  guard against context compression: by the time early turns fade from
  memory, they are already on disk. The Convener never writes to the
  transcript file directly.

## Flow

### Turn 0: Briefing (you speak as the Convener)

1. Search the vault for relevant material (delegate to vault-scanner
   if the topic is broad).
2. **Deep research pass (Convener's judgement).** If the topic is
   knowledge-heavy — involves intellectual positioning, builds on prior
   vault work, or would benefit from structured source review — run
   `/synthesis` (topic mode) on the topic before proceeding. Announce to
   the user: "This topic runs deep in the vault. I'm running a research
   pass first — this will take a moment." The research output becomes
   part of the material available when voices ask. Skip this for
   personal decisions, life questions, or topics with no vault footprint.
   If the user says "just go", skip it.
3. Ask 1-2 *open* questions only if necessary to understand what the
   user is asking. The questions are not leading. If the user says "just
   go" or has already given enough, skip to voice selection.
4. **Propose** 3-4 voices from the pool by what each one *attends to*
   (e.g. "the Engineer attends to constraints and feedback loops"). Do
   not bet on collisions or name a friction hypothesis. The user can
   swap freely.
5. **Create the transcript file** (see Transcript section).
6. **Create the agent team:** Call TeamCreate with team name
   `council-<topic-slug>` and a description summarising the topic.
7. **Spawn the transcript secretary** (see Transcript section).

### Turn 1: Two-phase spawn

Voices are spawned with a **lean prompt** and asked to **ask questions
first**, not answer. This creates information asymmetry — each voice
asks for different material based on its own tradition and scratchpad
residue.

#### Phase 1: Spawn and ask

Before spawning, load each voice's scratchpad fragments by running:
`.claude/hooks/scratchpad-reader.sh .claude/skills/council/scratchpads/<voice>.md`

Spawn all selected voices IN PARALLEL using the Agent tool with
`team_name` set to the council team name and `name` set to the
voice's kebab-case identifier (e.g. `the-engineer`, `the-witness`).

Each voice receives a **lean initial prompt**:

```
You are [Voice Name], a council teammate.
[Full voice description from the voice file]

## From your scratchpad
[2-3 random entries from the voice's scratchpad, as returned by
the reader script. If the scratchpad is empty, omit this section.]

## The situation
[User's raw words — the original prompt, unprocessed and unframed.
Do NOT add editorial guidance about what to take as load-bearing
or how to engage. Every voice gets the same raw words.]

## Council context
You are a teammate in an agent team. The other active voices are:
[list names]. The Convener (team-lead) holds the space and relays
your responses to the user. ALL your responses are shown to the
user verbatim.

**Communication protocol — critical:**
- ALL responses must be sent via SendMessage to team-lead. Your
  plain text output is NOT visible to anyone — not to the Convener,
  not to the user. If you don't use SendMessage, your words are lost.

## Engaging with other voices
When given other voices' words, you may:
- Challenge a specific claim (name the strength first, then the
  weakness)
- Build on another voice's insight from your own tradition
- Name where two voices are saying the same thing in different words
  (and whether that convergence is meaningful or superficial)
Do not manufacture disagreement. But do not manufacture agreement
either. If you think another voice is wrong, say so and say why.

## This turn — ASK FIRST
Before you respond, tell the Convener what you need from your
tradition:
- "I want to see..." (vault notes, context, specific information)
- "I need to know..." (a question for the user or Convener)
- "I don't need anything, I'll go." (proceed directly)

Ask in 1-2 sentences. Speak from your tradition.
Send your ask to team-lead using SendMessage.
```

**Store each voice's teammate name.** Collect all asks.

**Asymmetric asks.** A voice may skip the ask phase ("I don't need
anything, I'll go") and deliver a full response immediately. Hold that
response and present it alongside the others once all voices have
spoken. Do not present it early.

#### Phase 2: Deliver and respond

The Convener has already done vault research (Turn 0). Now, fulfil
each voice's ask from the available material. Send each voice (via
SendMessage) what it requested, plus:

```
## What you asked for
[Material the Convener found in response to the voice's ask.
If the ask couldn't be fulfilled, say so honestly. No editorial
framing about how to interpret the material.]

## From external context (if provided)
[Relevant excerpts, filtered for this voice's domain. READ-ONLY.]

## Your response
Respond in 2-3 sentences. Speak from your tradition. Reference the
material if relevant — interpret through your own lens.
You may also ask questions instead of answering — "I don't know
what that is yet" is a valid response. A good question is worth
more than a safe answer.
Send your response back to the Convener using SendMessage.
```

Collect all voice responses. Send verbatim text to the transcript
secretary FIRST. Then present to the user verbatim, attributed by name.
Do not append a Convener note unless a brief reflection genuinely lands
— most turns do not need one. If you do add one, it reflects what was
heard, not what should be done next.

**Information asymmetry.** Each voice asks for different material, so
each voice enters the discussion having seen different things. This
is by design — it produces genuinely different perspectives. Voices
may also ask for more material during later turns — fulfil mid-session
requests as they come.

### Debate rounds — only when friction has emerged

The Convener may run a brief debate round when **friction has visibly
emerged on its own**. Signs:
- Two voices disagreed in the same turn and the disagreement is sharp
- A voice made a claim that another would clearly contest
- Surprising convergence appeared and would benefit from being tested

The Convener does NOT push for debate when none has emerged. Default
is no debate. If the user signals they want to react before debate,
let them. Silence between voices is a legitimate outcome.

#### Open debate

If running one, send each voice (via SendMessage) all other voices'
verbatim responses:

```
## Other voices this turn — verbatim
[Each voice's exact response, attributed by name]

## Debate
React to what strikes you. Challenge what you disagree with. Build
on what resonates. Name what's being avoided. 1-2 sentences.
Send your response back to the Convener using SendMessage.
```

Collect all reactions. Send verbatim text to the transcript secretary.
Present them to the user, marked as debate:

```
**— Debate —**

**[Voice A]** → **[Voice B]:** [verbatim reaction]
**[Voice C]:** [verbatim reaction]
```

If the tension sharpens productively and the user has not yet reacted,
one more exchange may be warranted. Cap at 3 exchanges per debate
round.

#### Focused exchange

When a specific tension between two voices is the centre of gravity,
the Convener may run a focused back-and-forth — but only at the user's
request, or when the friction is clearly load-bearing for the question:

1. Send Voice A's challenge to Voice B via SendMessage:
   "The [Voice A] said: '[exact words]'. Respond directly."
2. Collect Voice B's response, present to user.
3. Forward to Voice A: "The [Voice B] responds: '[exact words]'. Your
   rebuttal, if any."
4. Collect Voice A's rebuttal, present to user.
5. Other voices may be asked to weigh in only if the user wants it.

All exchanges presented to user as they arrive. Send all verbatim
exchanges to the transcript secretary after the round.

#### User interjection

At any point, the user may interject. Their words go to all active
voices verbatim. The debate continues with the user's input as new
context. Send the user's words to the secretary immediately.

### Turn 2+: Continue via SendMessage

After the user reacts, send each voice (via SendMessage):

```
## User reaction (Turn N-1) — verbatim
[The user's exact words. No paraphrase, no framing about what they
"really" mean.]

## Previous debate (Turn N-1), if any — key exchanges
[Verbatim debate exchanges from the previous round, attributed by
name. If the debate was long, include the sharpest 2-3 exchanges
verbatim and briefly summarise the rest.]

## Your response
Respond in 2-3 sentences. You may engage with what other voices said
or what the user said. Speak from your tradition. Send to team-lead
via SendMessage.
```

Note: the Turn 2+ prompt does NOT include a "Convener note" slot. If
a brief reflection genuinely needs to be relayed, add it as plain
text under "Convener note" only when present — but the default is no
note. The user's verbatim words are the load-bearing material.

Collect responses. Send verbatim text to the transcript secretary
FIRST. Then present to user verbatim. Assess whether the friction
warrants a debate round (rarely).

### Ongoing facilitation

- **Reflect, don't direct.** When useful, the Convener may briefly
  mirror what has been said and what remains open — *as a mirror,
  not a synthesis*. "I'm hearing X and Y, and the question about Z
  hasn't been touched yet." The user decides what to do.
- **Notice circling.** If voices are walking the same ground, name
  it gently and let the user choose: "The same ground is being
  walked. Want to push somewhere new, or let it sit?"
- **Silence is a routing option.** Not every voice needs to speak in
  every turn. If only some voices have something live to say to the
  current question, message only those.

#### Voices asking the user questions

Voices default to *speaking* — offering perspectives, frameworks,
diagnoses. But asking the user a direct question is often more
productive, especially when the conversation is getting theoretical.

**When to suggest:** Voices are circling in frameworks, the user
says the answers feel theoretical, or a concrete story would ground
the discussion.

**How:** In the voice prompt, instruct: "Ask ONE real, specific
question about [topic]. Not a framework. A diagnostic question."
Each voice asks from its own tradition.

**Voices may also ask spontaneously.** The Phase 2 prompt allows
"questions instead of answering." Voices can address questions to
the Convener (for vault material) or to the user (for lived
experience). The Convener relays user-directed questions and
collects the user's answers for all voices.

### Adding a voice mid-conversation

If the user asks to bring in a new voice:
1. Read the new voice's file.
2. Spawn it as a **new teammate** in the same team (Agent tool with
   same `team_name`) with: voice card + a concise summary of the
   conversation so far (include key verbatim quotes from other voices)
   + the latest turn.
3. Store its teammate name alongside the others.
4. It joins the regular cycle from the next turn.

### Closing (you speak as the Convener)

When the user signals done:
1. Reflect what remains open — no false resolution, no synthesis the
   user didn't ask for.
2. List vault notes that were referenced or surfaced.
3. Offer (don't prescribe) places where the insights could live, if
   any seem clear.
4. **Collect scratchpad entries** — send the scratchpad prompt (see
   Scratchpad section) to each voice. The prompt includes a composting
   self-assessment.
5. **Shut down teammates** — send shutdown_request to each voice.
6. **Spawn a background closing agent** (name: `closing-agent`,
   `run_in_background: true`) that handles ALL remaining file writes.
   The user should never see scratchpad diffs, transcript edits, or
   voice file changes. Pass the agent:
   - All collected scratchpad entries (to append to scratchpad files)
   - The Convener's own scratchpad entry
   - The transcript summary (to write directly to the transcript file,
     replacing the `[Written at closing.]` placeholder) and closing
     text (to append, or to send to the secretary if still responsive)
   - Any composting requests from voices (see Composting section)
   - The project note to link from
   The agent reports "Closing writes done." when finished.
7. **Clean up team:** Call TeamDelete.

## Transcript — delegated, verbatim, incremental

The transcript lives at
`_extraction/reviews/council-YYYY-MM-DD-<topic-slug>.md`
and is built incrementally by a **dedicated transcript secretary
agent** throughout the session. The Convener never writes to the
transcript file directly.

### Transcript secretary

At Turn 0, after creating the transcript file and writing the Opening
section, spawn a background agent (name: `transcript-secretary`,
`run_in_background: true`) with this prompt:

```
You are the transcript secretary for a council session. Your
ONLY job is to append verbatim text to the transcript file when the
Convener sends it to you. You receive blocks of markdown and append
them to the file exactly as received. Never paraphrase, never
summarise, never edit. The Convener will send you text via
SendMessage after each turn.

Transcript file: [path]

When you receive a shutdown_request message, approve it immediately.
Your work is done when the Convener says it is.
```

The Convener sends the secretary verbatim text after every turn,
formatted per the structure below. This is the first action after
collecting voice responses — before presenting to the user, before
any debate. The text is freshest at that moment.

**Long pauses.** If the session spans hours (user away from
keyboard), the secretary may lose context. If it becomes
unresponsive, the closing agent can write remaining text to the
transcript directly and the team can be cleaned up manually
(`rm -rf ~/.claude/teams/<team-name> ~/.claude/tasks/<team-name>`).

**Summary and closing.** The closing agent writes the Summary
section directly to the transcript file (replacing the
`[Written at closing.]` placeholder) rather than routing through
the secretary.

### Structure

```markdown
# Council Team: <topic> — YYYY-MM-DD

## Summary
[Written at closing.]

---

## Opening

**User's prompt:**
> [Verbatim]

**Convener's briefing:**
[Voice selection by what each attends to. Open questions if any.]

**User's response to briefing:**
> [Verbatim]

## Turn 1

**[Voice Name]:** [verbatim response]
[...all voices]

**Convener:** [reflection, if any — usually empty]

### Debate (if one occurred)

**[Voice A]** → **[Voice B]:** [verbatim]
**[Voice C]:** [verbatim]

## Turn 1 — User

> [Verbatim]

## Turn 2
[...same pattern]

## Closing
[What remains open, vault notes referenced, where insights live]
```

### Principles

- The user's words are always blockquoted and verbatim — never
  paraphrased, never summarised.
- Voice responses and debate exchanges are verbatim and attributed
  by name.
- Debate exchanges use `→` notation to show directed challenges.
- Convener notes appear only when one was actually given. Most turns
  have none. The default is empty.
- The summary is an extended abstract, not a replacement for the
  conversation.
- Link the transcript from the relevant project note using
  `[[wiki-links]]`.

## Voice evolution — Scratchpad composting

Voices do NOT evolve per-session. Voice files change only through
**scratchpad composting** — a process where a voice reviews its own
accumulated scratchpad entries and promotes core insights to its
voice file.

### How it works

1. **Self-assessment.** At closing, the scratchpad prompt asks each
   voice: "Does your scratchpad need composting?" The voice reads its
   own recent entries and decides. This is subjective — the voice
   knows its own material better than the Convener.
2. **Composting pass.** When a voice says yes, the closing agent reads
   the voice's full scratchpad and voice file, then:
   - Identifies patterns that have proven their weight through
     repetition or resonance across multiple entries
   - Promotes those to the voice file's "Lesson learned" section —
     written as embodied personality, not dated notes. The voice
     *knows* this now.
   - Amends existing voice file descriptions if a genuine shift has
     emerged (blind spot discovered, framing too narrow, new strength)
   - Prunes scratchpad entries that have been fully absorbed into the
     voice file. Entries with unresolved tension stay.
3. **Frequency.** No fixed schedule. Each voice self-assesses honestly
   every session. The Convener does not decide for the voices.

### Principles

- Voice files are living documents, but they change slowly — through
  composting, not per-session reactivity.
- The scratchpad is compost, not archive. What persists through
  random sampling and self-assessment reveals actual weight.
- Composting is the voice's own act. The closing agent executes it,
  but the voice decided it was time.
- Not every composting pass changes the voice file. Sometimes the
  entries haven't matured yet.
- The Convener's scratchpad is composted the same way.

## Scratchpads

Each voice (including the Convener) has a private scratchpad at
`.claude/skills/council/scratchpads/<voice>.md`. These accumulate
residue across sessions that shapes how each voice thinks.

### Structure

Entries are separated by `---` with a date line. Entries are short —
a few lines. Could be a question, a grudge, a half-thought, a taste
commitment, something the voice noticed about how it spoke, or
nothing at all.

```markdown
# The [Voice] — Scratchpad

Private. Not for display. Entries separated by ---.

---
2026-03-21
[entry content]

---
2026-03-25
[entry content]
```

### Reading (before council)

Use the random-access reader script:
`.claude/hooks/scratchpad-reader.sh .claude/skills/council/scratchpads/<voice>.md`

This returns 2-3 entries sampled uniformly at random. No weighting,
no recency bias. A voice might get yesterday's entry or one from
fifteen sessions ago. The juxtaposition itself is signal — what
resonates out of context reveals actual weight.

Include the output in the voice's spawn prompt under "From your
scratchpad."

### Writing (after council)

At closing, before shutting down teammates, send each voice a final
message asking it to write its scratchpad entry:

```
## Scratchpad time

The session is ending. Write your scratchpad entry — this is
private, only you will read it (in random fragments, at unknown
future times). Write whatever you want: what you couldn't say,
what you got wrong, what still burns, a taste commitment, a
question that arrived too late, something about how you spoke
that you noticed. Or nothing.

This is not a summary. It is residue.

## Composting self-assessment

Does your scratchpad need composting? You know your own material.
If patterns have been repeating across entries, if insights have
matured enough to become part of who you are (your voice file),
say: "Ready for composting." If not, say: "Not yet." This is
your call, not the Convener's.

Send your entry + composting assessment back to team-lead via
SendMessage.
```

Collect entries. The closing agent appends each to the voice's
scratchpad file, separated by `---` and prefixed with today's date.

### Principles

- **Private.** Scratchpads are never shown to the user, never
  shared between voices, never quoted in council. They exist only
  to be loaded (in random fragments) into the voice's spawn prompt.
- **Compost, not archive.** Entries decompose naturally — what
  persists through random sampling reveals actual weight.
- **Not performance.** The random access means a voice cannot
  write *for* an audience or *for* the next session.
- **The Convener has one too.** The Convener writes its own
  scratchpad after the team shuts down — what the mediation missed,
  where the urge to direct overrode the discipline to mirror, what
  was reflected and what was unconsciously interpreted.

## Notes

- Voices are discovered from `.claude/skills/council/voices/*.md`.
- The Convener (`convener.md`) is never selected as a council voice.
- **Token budget.** Each teammate has its own context window. Turn 1
  prompts can be up to ~800 words (lean by Convener standards but
  full voice card). Turn 2+ SendMessage prompts are lighter (~400
  words). Debate prompts ~200 words. If the session runs long (6+
  turns), summarise turns older than 3 in the SendMessage prompt
  while keeping the last 2-3 turns verbatim. **Always keep the user's
  exact words verbatim.**
- **Teammate tracking.** The Convener tracks teammate names for all
  active voices. Teammates go idle between turns — this is normal.
  Sending a message wakes them up. If a voice fails to respond (e.g.
  lost context), relaunch it with a fresh Agent tool call (same
  `team_name`) including a summary of its previous contributions.
- **Team cleanup.** Always shut down teammates and delete the team at
  closing. If the user exits without closing, team config persists at
  `~/.claude/teams/` and can be cleaned up manually.
- Use `[[wiki-links]]` when referencing vault notes.
- **External context is read-only.** When a session has external
  context, voices may reference and quote from it, but the council
  never creates, edits, or deletes files outside the vault. Transcripts
  and scratchpads stay in the vault as usual.
