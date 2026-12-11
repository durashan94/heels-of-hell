> Historical development record. Later entries supersede earlier milestones. References to temporary tests/reports describe the original development workspace; the selected shareable checks are in ../tests/. Computer-specific home paths have been removed.

# Heels of Hell — small playtest guide

For 3–5 adult volunteers, labeled P1–P5. This is a small formative study: it helps find problems and improve the prototype; it does not establish that all players will have the same experience. Test unfinished systems only when implemented and mark unavailable tasks “not tested.” No results have been collected here.

## Before each session

Record date, build/file revision label, game settings, participant code and prior keyboard-game experience. Explain that the game is being tested, not the person. Ask permission before recording voice/video; written observations need no names. Use the same starting settings for each initial comparison. Let them stop whenever they wish. Record assistance rather than silently correcting them. Never publish identifying participant details.

Give only this opening instruction: “Escape the nightclub by meeting the displayed earnings goal and reaching the exit. Play as you normally would. Tell me what you are trying to do.” Let in-game instructions teach controls and spending. Stop any misleading task when its system is not yet implemented.

## Observe before asking leading questions

| Task | Observe | Neutral question afterward |
| --- | --- | --- |
| Meet a customer and monster | First classification; mistaken shots; marker noticed | Which characters seemed safe or dangerous, and why? |
| Read a dance offer | Reads amount before acceptance; accepts or declines intentionally | What did you expect to receive? Could you choose not to do it? |
| Earn and spend money | Predicts both counters; knows why exit remains locked/open | What does each money number mean? What changed when you bought something? |
| Buy healing | Understands cost, amount and refusal at full health | Why did you buy it or save your money? Was the result what you expected? |
| Try fictional power drink | Notices countdown; understands no active-boost repurchase | What changed, for how long, and how could you tell? |
| Fight regular monsters/boss | Notices warnings; avoids attacks; uses cover | Which attacks felt fair or unfair? What warning did you notice? |
| Reach escape/ending | Understands goal, boss gate, and take-home balance | How was the money taken home calculated? |

After a natural run, use a separate controlled test to compare combat with/without each drink. Keep the encounter and other settings the same, alternate which condition is tried first across participants, and record practice effects. Ask “What difference did this make?” rather than “Was this helpful?” Do not call an item balanced from preferences alone: inspect damage taken, defeats, money spent and whether attacks still require avoidance.

## End-of-session questions

1. How would you explain the escape goal to a new player?
2. How could you distinguish friendly customers from monsters?
3. Were payments and purchase prices/effects clear before you committed?
4. Did either drink feel unnecessary, useful, or so strong that fights lost their challenge? What happened that made you think so?
5. Did you prefer saving money or buying supplies? Why?
6. What confused or frustrated you most? Where did you need help?
7. Did movement, directional shooting and the dance interaction feel comfortable? Which button combinations caused trouble?
8. Could you see the character's silhouette, skin tone, outfit and platform heels at normal size?

## One participant record (copy for P1–P5)

- Participant code / date / build / settings:
- Prior experience:
- Finished, defeated, or stopped; reason:
- Active completion time (from game's timer); total session time separately:
- Attempts/deaths and help given (with timestamps):
- Friendly vs monster identification: correct / mistaken / unclear; evidence:
- Money explanation before purchase and after purchase, in their words:
- Dance: offered amount / accepted or declined / completed or retried / payout:
- Healing/power bought; observed benefit and remaining challenge:
- Final recovered / spent / taken home:
- Confusing or frustrating moment; observation and short quote:
- Bug vs unclear instruction vs difficulty issue (tentative interpretation):
- Proposed fix and what a retest should show:

## Interpreting results

Count issues with denominators, such as “2 of 4 tested players confused the counters”; report unfinished/untested sessions separately. Report each successful completion time and attempts, not just an average. Aim for most successful runs around 5–10 minutes, while noting experience and assistance. If runs are short, improve encounter progression before adding waiting. If long, check confusion/retries before lowering difficulty. Prioritize crashes, lost money, reward duplication and impossible progression first; then unclear markers/prompts; then balance. Change one major factor at a time and record retest conditions. Do not generalize from 3–5 volunteers to a whole population.

## Creator learning reflection

After each milestone, answer in your own words before looking at the code:

- What did I ask Codex to do? What did it suggest or change?
- What can I now explain without help? What still needs a hint or walkthrough?
- Can I predict recovered/available/spent after earning $100 and spending $20?
- Where would I change one price/heal amount, and how would I verify the effect?
- Why should a failed purchase leave money unchanged?
- What failed, how was it corrected, and what evidence supports the fix?

Mark explanations as unaided / after hint / after walkthrough. Record actual answers; leave blank until answered. This distinguishes completed code from demonstrated understanding.

## Development shortcuts vs full-run evaluation — November15

The TEST LEVELS button/F2 menu prepares earlier progress and labels the run TEST RUN. Use those presets for isolated feature checks (e.g. Suite2 warnings, house-mom choices or Honey celebration). Record the preset and any assistance used. Do not combine prepared-run times or seeded money with natural completion-time/economy results. For a normal run, stop and rerun from the main floor; for participant sessions consider disabling testing.level_menu_enabled in settings so shortcuts don't confuse players. Current prototype still lacks final office/boss/ending; don't report successful full escapes until built and tested.

## Checkpoint and upgrade observations — November15

Record which enemies were defeated before death, retry room, money/recovered/spent values and whether rewards could repeat. Current Level2 retries keep progress and restore health/stamina at the room entrance; surviving enemies regain full health. Ask whether this feels fair or removes too much tension. Verify all four captor defeats remain separate.

Record whether gun upgrade is locked/earned/claimed and current damage20/30. It is free at VIP bar after VIP bouncer, host and4 captors, with house mom optional. Observe whether players notice objective/menu effect before claiming, understand that it is once/run and can use the same controls. Compare final encounters with20 and30 damage once built, not only subjective preference. Prepared testing runs must stay separate from natural completion-time results.
