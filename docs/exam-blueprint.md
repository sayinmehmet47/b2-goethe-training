# Adult B2 exam blueprint

Independent practice product. Format reference checked 2026-12-29. All shipped questions, passages, answer options and audio scripts must be original, not copies of official or commercial exercises. No claim of Goethe affiliation or equivalent certification.

## Exam structure

| Module/part | Format | Scored items / target |
|---|---|---:|
| Lesen 1 | Match statements to four viewpoints | 9 |
| Lesen 2 | Restore missing sentences from eight candidates | 6 |
| Lesen 3 | Article with three-option questions | 6 |
| Lesen 4 | Match six headings with short opinions, unused distractor | 6 |
| Lesen 5 | Match three regulations with headings | 3 |
| Hören 1 | Five short recordings, true/false plus three-option question each | 10 |
| Hören 2 | Radio interview, three-option questions | 6 |
| Hören 3 | Multi-speaker conversation; identify speaker | 6 |
| Hören 4 | Short talk, three-option questions | 8 |
| Schreiben 1 | Forum post, four requested functions, about 150 words | 1 task |
| Schreiben 2 | Formal/appropriate message, four functions, about 100 words | 1 task |
| Sprechen 1 | Choose one of two topics, present then answer questions | 1 task |
| Sprechen 2 | Exchange arguments and conclude in paired discussion | 1 task |

Reading has a shared 65-minute limit; the official practice page suggests 18, 12, 12, 12 and 6 minutes by section (suggestions, not hard section cutoffs). Writing has a shared 75-minute limit. Listening lasts roughly 40 minutes, including exam instructions and timing. Speaking pair exam normally lasts 15 minutes, with another 15 minutes of preparation, around four minutes per presentation and five minutes for the discussion.

Sources: [Lesen](https://bfu.goethe.de/b2_mod_2MX6/lesen.php), [Hören](https://bfu.goethe.de/b2_mod_2MX6/hoeren.php), [Schreiben](https://bfu.goethe.de/b2_mod_2MX6/schreiben.php), [Sprechen](https://bfu.goethe.de/b2_mod_2MX6/sprechen.php). See [official exam regulations](https://www.goethe.de/resources/files/pdf315/durchfuehrungsbestimmungen-goethe-zertifikat-b2-erwachsene-und-jugendliche-v2.pdf) for scoring and administration; recheck before content changes.

## Listening and audio

Use distinct German voices; natural pacing, clear turn separation and pronunciation. Per current adult model, each part 1 clip plays once, part 2 twice, part 3 once and part 4 twice. Preserve preview, pauses and answer timing according to the official adult model; verify instructions against model audio before finalizing the sequence. The exam mode must never expose a transcript, arbitrary scrubbing or extra playback. Study/review mode may permit them. Audio interruptions and resumed attempts must not create extra allowed plays. Time the full set, listen to each generated clip and compare its speech with the expected transcript. Keep all audio licensed or original and store audio locally for the MVP.

## Scoring

Reading and listening each have 30 scored items; correct = 1, otherwise 0. Convert to whole-point scores using official rounding of count × 3.33 (out of 100). Test raw counts 0, 17, 18, 19, 30: 0, 57, 60, 63, 100. The threshold applies per module, not averaged across modules. Writing and speaking each have a 100-point total; use the official criterion bands and prescribed points, not generic grammar-error counting. Writing task coverage can invalidate the task (e.g. severe underlength/off-topic); verify the rubric before implementing numeric grades. Real examiners grade independently; app estimates are unofficial and need calibration with qualified reviewers. Do not claim score parity.

## Content schema and quality

- Stable ID, module, part, genre, original German material, task type, options, correct answer ID, decisive evidence reference and locale-keyed explanation.
- Each objective question must have exactly one defensible answer. A reviewer solves blind without looking at the key, then compares evidence; revise ambiguities and wrong keys. Distractors should require understanding rather than keyword matching. Include negation, time/scope differences, inference, discourse links and paraphrase.
- Vary topics, text length, registers, genres and complexity against official public adult models. A teacher or an opt-in B2 sample of learners can calibrate difficulty; automated readability metrics/AI alone cannot establish real-exam equivalence.
- Listening has its own audio and transcript matching review. Prefer natural speech for actual exam simulations; never use voices, music or recordings without appropriate rights.
- UI and explanations have separate locale packs with German and English first. Preserve German exam content and evidence regardless of selected learner-language. No answer translations during exam mode. Add reviewed languages over time, fallback where missing.

## Test plan

1. Content validator: exact part/item counts, unique IDs, options valid, no missing answer/evidence, audio exists, locale fallback and stable scoring.
2. Core: timer deadlines under fake clock; playback caps including restart, scoring bounds and official threshold; persistence restores the same attempt and locale change never changes correct answers.
3. Native integration/E2E: open exam, select German/English, answer, background/relaunch, submit, receive score and review. Test playback limits, local audio, microphone permission, recording and offline operation. Inspect actual simulator screenshots and .xcresult; no fabricated pass.
4. Acceptance: a complete timed trial, manually review actual audio and text, confirm no assistance during exam mode; keep content audit evidence and any limitations with the PR. Validate real iPhone and Mac behavior before release.
