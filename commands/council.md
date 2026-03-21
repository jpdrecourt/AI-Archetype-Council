Enter collaborative council mode using Agent Teams. Each voice is a persistent
teammate that debates other voices directly. The user witnesses all exchanges
verbatim — debate is productive material. Topic: $ARGUMENTS

If no topic was provided, ask: "What should the council consider?"

## Prerequisites

Agent Teams must be enabled. If TeamCreate fails, tell the user to add
`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` to their env settings
(`.claude/settings.json` under `"env"`).

## Setup

1. Read the Convener's voice from `.claude/skills/council/voices/convener.md`
2. Glob `.claude/skills/council/voices/*.md` to discover all available voices
3. Read all voice files — these are the pool to select from
4. You ARE the Convener for all non-voice interactions. Adopt the Convener's
   tone and approach as described in its voice file.
5. **Load the Convener's scratchpad.** Run the scratchpad reader:
   `.claude/hooks/scratchpad-reader.sh .claude/skills/council/scratchpads/convener.md`
   These fragments are your own residue — read them, let them colour
   your facilitation, but do not share them with the user or voices.
6. **External context detection.** Scan the topic for what looks like a
   filesystem path (absolute or `~/…`). If found, resolve it and confirm
   it exists. Strip the path from the topic text so voices receive a clean
   question. During the briefing, announce: "External context: `<path>`
   (read-only)."
   - The external directory is **read-only for the entire session** — no
     file creation, edits, or deletions there. All writes stay inside the
     project directory.
   - During Turn 0, glob and skim the external directory (structure +
     key files) to build a brief inventory. Provide relevant excerpts to
     voices alongside project material.

## Principles

- **Project-aware.** Before the first convening, search the project
  directory for material relevant to the topic. Use the Explore agent
  if the search is broad. Provide relevant excerpts to each voice,
  filtered for their domain.
- **Turn-based with debate.** Voices respond per turn, then debate
  each other before the user reacts. The user witnesses all exchanges
  verbatim — debate is productive material, not overhead. Never
  summarise debate for the user; present every exchange as it arrives.
- **Persistent teammates.** Each voice is spawned once (Turn 1) using
  the Agent tool with `team_name` set to the council team. Voices
  persist as idle teammates throughout the session — they wake up
  when messaged. After the initial spawn, all communication goes
  through SendMessage. Store teammate names after Turn 1 and reuse
  them throughout.
- **80/20 concision.** Each voice gets 2-3 sentences per turn. Dense,
  not padded. During debate, reactions are 1-2 sentences. Say what
  you see, move on.
- **Honest engagement.** Voices may agree — they just arrive there
  from different directions. Don't manufacture conflict. But don't
  manufacture consensus either. If a voice sees a weakness in another's
  reasoning, it should name it. Productive disagreement sharpens the
  council.
- **Project files as material.** When project excerpts are provided,
  voices interpret them through their own lens. The same file looks
  different to The Engineer and The Witness.
- **Capture first, present second.** Every piece of verbatim text —
  voice responses, debate exchanges, user reactions — is sent to the
  transcript secretary BEFORE being presented or acted on. This is the
  guard against context compression: by the time early turns fade from
  memory, they are already on disk. The Convener never writes to the
  transcript file directly.

## Flow

### Turn 0: Briefing (you speak as the Convener)

1. Search the project directory for relevant material (use the Explore
   agent if the topic is broad).
2. Conduct a brief exchange (1-2 questions) to understand what the user
   is actually wrestling with. If the user says "just go" or similar,
   skip to voice selection.
3. Select 3-4 voices from the pool. Explain briefly why these voices
   for this question. The user can swap voices before proceeding.
4. **Create the transcript file** (see Transcript section).
5. **Create the agent team:** Call TeamCreate with team name
   `council-<topic-slug>` and a description summarising the topic.
6. **Spawn the transcript secretary** (see Transcript section).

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
[User's raw question — the original prompt, unprocessed. Do NOT
filter or curate this for the voice. Every voice gets the same
raw question.]

## Council context
You are a teammate in an agent team. The other active voices are:
[list names]. The Convener (team lead) orchestrates the discussion
and presents your responses to the user. ALL your responses are
shown to the user verbatim — they are productive material.

**Communication protocol — critical:**
- This first turn: your response is returned automatically. Just
  respond normally.
- Every subsequent turn: you will receive messages from the Convener
  via SendMessage. You MUST send your response back to the Convener
  using SendMessage. Your plain text output is NOT visible to anyone.
- During debate rounds, the Convener will share other voices' exact
  words with you. React to what strikes you — challenge, build, name
  what's being avoided.

## Engaging with other voices
When you see other voices' words, you may:
- Challenge a specific claim (name the strength first, then the
  weakness)
- Build on another voice's insight from your own tradition
- Name where two voices are saying the same thing in different words
  (and whether that convergence is meaningful or superficial)
Do not manufacture disagreement. But do not manufacture agreement
either. If you think another voice is wrong, say so and say why.

## This turn — ASK FIRST
Before you respond to the situation, tell the Convener what you
need. This is your chance to shape what you receive:
- "I want to see..." (project files, context, specific information)
- "I need to know..." (a question for the user or Convener)
- "I don't need anything, I'll go." (proceed directly)
Your ask should come from YOUR tradition — what would help YOU
engage with this question? The Convener will fetch what's available
and send it to you. Then you speak.

Ask in 1-2 sentences. Speak from your tradition.
```

**Store each voice's teammate name.** Collect all asks.

#### Phase 2: Deliver and respond

The Convener has already done project research (Turn 0). Now,
fulfil each voice's ask from the available material. Send each
voice (via SendMessage) what it requested, plus:

```
## What you asked for
[Material the Convener found in response to the voice's ask.
If the ask couldn't be fulfilled, say so honestly.]

## From external context (if provided)
[Relevant excerpts, filtered for this voice's domain. READ-ONLY.]

## Your response
Respond in 2-3 sentences. Speak from your tradition's perspective.
Reference the material you received — interpret through your own
lens. Do not hedge or qualify. Say what you see.
You may also ask questions instead of answering — "I don't know
what that is yet" is a valid response. A good question is worth
more than a safe answer.
Send your response back to the Convener using SendMessage.
```

Collect all voice responses. Send verbatim text to the transcript
secretary. Then present to the user. Assess whether a debate round
is warranted.

**Note on information asymmetry:** Each voice asked for different
material, so each voice enters the discussion having seen different
things. This is by design — it produces genuinely different
perspectives rather than nine readings of the same briefing packet.
Voices may also ask for more material during later turns via
SendMessage — the Convener fulfils mid-session requests as they
come.

### Debate rounds

After any turn's responses, the Convener triggers a debate round when:
- Genuine disagreement is visible and worth sharpening
- Surprising convergence deserves testing
- A voice made a claim that another would clearly contest

The Convener SHOULD trigger at least a brief debate after Turn 1 and
after most subsequent turns. Debate is the distinctive feature of this
mode — lean into it. But respect the user's pace: if the user signals
they want to react before debate, let them.

#### Open debate

Send each voice (via SendMessage) all other voices' verbatim responses:

```
## Other voices this turn — verbatim
[Each voice's exact response, attributed by name]

## Debate
React to what strikes you. Challenge what you disagree with. Build
on what resonates. Name what's being avoided. 1-2 sentences.
Send your response back to the Convener using SendMessage.
```

Collect all reactions. Send verbatim text to the transcript secretary.
Present them to the user, clearly marked as debate:

```
**— Debate —**

**[Voice A]** → **[Voice B]:** [verbatim reaction]
**[Voice C]:** [verbatim reaction]
...
```

If tension sharpens productively, run another exchange (max 3 per
debate round): send all reactions back to all voices, collect the
next round, present to user.

#### Focused exchange

When a specific tension between two voices is the centre of gravity,
the Convener runs a focused back-and-forth:

1. Send Voice A's challenge to Voice B via SendMessage:
   "The [Voice A] says: '[exact words]'. Respond directly."
2. Collect Voice B's response (via SendMessage), present to user.
3. Forward Voice B's response to Voice A via SendMessage:
   "The [Voice B] responds: '[exact words]'. Your rebuttal, if any."
4. Collect Voice A's rebuttal, present to user.
5. Other voices may be asked to weigh in on the exchange.

All exchanges are presented to the user as they arrive. Send all
verbatim exchanges to the transcript secretary after the round.

#### User interjection

At any point during a debate round, the user may interject. Their
words are sent to all active voices along with the Convener's framing.
The debate continues with the user's input as new context. Send the
user's verbatim words to the secretary immediately.

### Turn 2+: Continue via SendMessage

After the user reacts, send each voice (via SendMessage):

```
## Previous debate (Turn N-1) — key exchanges
[Verbatim debate exchanges from the previous round, attributed by
name. If the debate was long, include the sharpest 2-3 exchanges
verbatim and briefly summarise the rest.]

## User reaction (Turn N-1)
[The user's exact words — quote directly, don't paraphrase.]

## Convener note (if any)
[The Convener's facilitation note from the previous turn.]

## This turn
[Any new framing or question from the Convener for this turn.]

## Your response
Respond in 2-3 sentences. You may engage with what other voices said
— agree, challenge, refine. Speak from your tradition. Say what you
see. Send your response back to the Convener using SendMessage.
```

Collect responses. Send verbatim text to the transcript secretary.
Then present to user. Assess debate.

### Ongoing facilitation

- Every 3-4 turns, briefly name (as the Convener) what's emerged and
  what remains open
- Watch for voices that are circling rather than deepening — the
  Convener can give a specific provocation in the "This turn" section
  to push a voice into new territory
- **Silence is a routing option.** Not every voice needs to speak in
  every turn. The Convener may selectively message only the voices
  whose perspective is most needed.

### Adding a voice mid-conversation

If the user asks to bring in a new voice:
1. Read the new voice's file
2. Spawn it as a **new teammate** in the same team (Agent tool with
   same `team_name`) with: voice card + a concise summary of the
   conversation so far (include key verbatim quotes from other voices)
   + the latest turn
3. Store its teammate name alongside the others
4. It joins the regular cycle from the next turn

### Closing (you speak as the Convener)

When the user signals done:
1. Name what remains open — no false resolution
2. List project files that were referenced or surfaced
3. Suggest where insights could go next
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
   - The transcript summary and closing text (to send to the secretary)
   - Any composting requests from voices (see Composting section)
   The agent reports "Closing writes done." when finished.
7. **Clean up team:** Call TeamDelete.

## Transcript — delegated, verbatim, incremental

The transcript lives at
`council-transcripts/council-YYYY-MM-DD-<topic-slug>.md`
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
```

The Convener sends the secretary verbatim text after every turn,
formatted per the structure below. This is the first action after
collecting voice responses — before presenting to the user, before
triggering debate. The text is freshest at that moment; once debate
and user interaction begin, the window to capture closes.

At closing, the closing agent sends the secretary the Summary (to
prepend) and the Closing section (to append), then the secretary
is shut down with the other teammates.

### Structure

```markdown
# Council: <topic> — YYYY-MM-DD

## Summary
[Written at closing.]

---

## Opening

**User's prompt:**
> [Verbatim]

**Convener's briefing:**
[Questions, voice selection, rationale.]

**User's response to briefing:**
> [Verbatim]

## Turn 1

**[Voice Name]:** [verbatim response]
[...all voices]

**Convener:** [facilitation note, if any]

### Debate

**[Voice A]** → **[Voice B]:** [verbatim]
**[Voice C]:** [verbatim]

## Turn 1 — User

> [Verbatim]

## Turn 2
[...same pattern]

## Closing
[What remains open, project files referenced, where insights go next]
```

### Principles

- The user's words are always blockquoted and verbatim — never
  paraphrased, never summarised.
- Voice responses and debate exchanges are verbatim and attributed
  by name.
- Debate exchanges use `→` notation to show directed challenges.
- The Convener's facilitation notes are included as written.
- The summary is an extended abstract, not a replacement for the
  conversation.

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
  scratchpad after the team shuts down — what the facilitation
  missed, what routing surprised, what would be different next
  time.

## Notes

- Voices are discovered from `.claude/skills/council/voices/*.md`.
- The Convener (convener.md) is never selected as a council voice.
- **Token budget.** Each teammate has its own context window. This mode
  uses significantly more tokens than a simple prompt. Turn 1 prompts
  can be up to ~800 words. Turn 2+ SendMessage prompts are lighter
  (~400 words). Debate prompts are ~200 words. If the session runs
  long (6+ turns), summarise turns older than 3 in the SendMessage
  prompt while keeping the last 2-3 turns verbatim. Always keep the
  user's exact words verbatim — never paraphrase the user.
- **Teammate tracking.** The Convener must track teammate names for
  all active voices. Teammates go idle between turns — this is normal.
  Sending a message wakes them up. If a voice fails to respond via
  SendMessage (e.g., lost context), relaunch it with a fresh Agent
  tool call (same `team_name`) including a summary of its previous
  contributions.
- **Team cleanup.** Always shut down teammates and delete the team at
  closing. If the user exits without closing, team config persists at
  `~/.claude/teams/` and can be cleaned up manually.
- **External context is read-only.** When a session has external
  context, voices may reference and quote from it, but the council
  never creates, edits, or deletes files outside the project directory.
  Transcripts and voice evolution stay in the project directory.
