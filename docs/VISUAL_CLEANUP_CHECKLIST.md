> Historical development record. Later entries supersede earlier milestones. References to temporary tests/reports describe the original development workspace; the selected shareable checks are in ../tests/. Computer-specific home paths have been removed.

# Visual cleanup checklist — current December 3 status

Keep working controls, values, collisions, dialogue choices, purchases, rewards, checkpoints and progression. Small groups are implemented; manual approval is still required before marking visual tests passed.

## Implemented and automatically checked

- [x] One progress-derived objective and one contextual E target in every room.
- [x] Hide competing overhead paragraphs; preserve friendly diamonds and hostile symbols.
- [x] Compact enemy health bars and urgent attack-warning strip.
- [x] Consistent Recovered total / Available to spend, health, stamina, gun and keys.
- [x] Bottom dialogue with identified speaker; Begin night only for opening, Continue for later introductions.
- [x] Player draws above furniture and enemies; no collision or usable-route changes.
- [x] Restrained purple nightclub palette and room differences; no outside artwork.
- [x] Development shortcuts retained in editor/debug; release hides development buttons and test damage.
- [x] Hit flash brightens enemy body without changing manager arrival fade.
- [x] Defeat has short decorative supernatural burst; no delay, collision, extra damage or reward.

## Manual checks still pending

- [ ] Stop/rerun, shoot bouncer: obvious brief hit, shrinking health bar, visible warning, defeat burst and immediate key.
- [ ] Dialogue reading is safe; closing restores movement/shooting.
- [ ] Single prompt identifies actual E interaction at nearby bar/customer/door/reward.
- [ ] Suite2 four captors remain readable and Nia/friendly dancers unharmed by bullets.
- [ ] Player remains visible at bar/tables, combat and final dance.
- [ ] Office closet/bag updates money once; Nia acknowledgement precedes duet; exit totals/replay correct.
- [ ] Actual hosted release from normal beginning through all rooms/ending; purchases, doors, death and checkpoint retry included.

## Deferred

- [ ] Full separate help screen. Current concise controls remain visible; do not add a feature before submission.
- [ ] Human playtesting with3–5 people and measured5–10minute balance.

Automated scripts use accelerated movement/direct damage for progression checks. They cannot establish difficulty, visual quality or a human completion time. The full game/manager/ending are now built; earlier November notes saying otherwise are historical.
