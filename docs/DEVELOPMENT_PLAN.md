> Historical development record. Later entries supersede earlier milestones. References to temporary tests/reports describe the original development workspace; the selected shareable checks are in ../tests/. Computer-specific home paths have been removed.


## Latest earnings rule — 2026-11-15

User now requires some customer interaction to meet money target. Current goal150, fixed unpaid pickup100, offers A50/B20/C35/D25. Need at least50 customer income, not every customer. $100+$50=150, or $100+$20+$35=155. Maximum230 provides surplus. Spending cannot lower Recovered or invalidate progress. Customer objective displays remaining earnings. Individual declines stay free and every offer can be revisited until paid. Base pay remains upfront once; no perfect timing score required.

This supersedes earlier “all dances optional/non-dance money alone guarantees goal” and deferred500 proposals. For future rooms, budget non-dance wages below final goal while enough alternative customer offers remain to reach it without accepting every offer. No specific unwanted customer/evil-customer answer is required. VIP key door is unchanged; actual escape gate remains future work. Do not present goal completion as an implemented ending.

# Heels of Hell — current development plan

Updated 2026-11-14. This plan supersedes earlier milestone ordering; preserve existing game systems. Story additions below are planned; existing code is preserved. See PROJECT_CHECKLIST.md for latest implementation status.

## What exists and what still needs checking

PROJECT_CHECKLIST.md is the current status tracker. Built: one room, arrows movement, WASD directional firing, mouse/Space/click alternatives, upright geometric character, friendly $50 offer, repaired $100 pickup, shared recovered/available/spent money records, health/H test damage, and top-center healing bar. User reports movement/shooting/customer/pickup/health work. Healing rules pass automated tests; the user's exact successful purchase numbers and latest sign readability remain to confirm. No enemies, connected rooms, keys, dialogue choices, power drink, bosses, defeat or ending yet.

Next: complete checklist healing test (60 health + $100 → purchase → 90 health, recovered $100, available $80). Then add pursuit-only bouncer and enforce interaction safety before adding attacks. Do not restart working systems.

## Character and presentation

Adult, tall, dark-skinned Black femme pole dancer. Purple thong, purple top with opaque stars fully covering her breasts, tall platform heels, distinctive fictional gun. Preserve readable skin tone, stature, outfit and heels at actual gameplay scale. Placeholders only; no generated images. Current upright shapes are temporary. Later sort overlapping bodies/objects by foot position and ensure bullet height agrees with enemy hit locations. Keep working movement/aiming/shooting while improving presentation.

## One money system for the whole run

A run is one attempt from start until defeat, restart, or escape. Keep these two visible counters:

| Counter | On earning | On buying | Purpose |
| --- | --- | --- | --- |
| Total earnings recovered | Increases by reward | Never decreases | Escape progress, shown as total / goal |
| Available money | Increases by same reward | Decreases by successful cost | What can be spent and eventually taken home |

Both collectibles and completed customer payments count toward total earnings recovered, per the user's requested game rule. Track reward source internally to distinguish reclaimed wages from new dance income in research notes; do not add a third required gameplay counter.

Start both at zero. Also record total spent for the ending. With no other money losses: available = total recovered − total spent. Use whole dollar values initially. All rewards use one shared award operation; all purchases use one shared purchase operation. An operation means a small group of instructions that either completes successfully or leaves values unchanged. Never spend from total recovered.

Example: recover $100, then buy a $20 drink → recovered $100, available $80, spent $20. If goal is $100, money condition remains met. A boss defeat is a separate exit condition. Display which condition remains when exit is locked.

Give every pickup/customer offer a stable identifier, meaning a unique name retained when switching rooms. Award each once per run; revisiting rooms cannot repeat rewards. Store run values outside any one room so room changes do not reset money, health, timers or used rewards. R restarts the whole run and clears them; defeat/restart also starts a fresh attempt.

Guarantee total collectible earnings available on the intended route are at least the escape goal, with a small surplus. Dances and perfect timing must never be required. Verify reachability, not just arithmetic: no required money behind the locked exit, consumable purchase, or optional perfect performance. Avoid deleting money on damage or defeat within an ongoing run. Exact goal/reward values remain adjustable and unimplemented.

## Customers and dance flow

Friendly customers never attack and have no player-bullet collision or damage handling. FRIENDLY label plus diamond must stay distinct from monster shapes/attack warnings; do not rely on color alone. Some customers offer dances; not every friendly character needs an offer.

Current immediate-payment test is preserved. New story supersedes completion-based base pay: approach → choices → agreed price shown → confirmation and upfront payment once → optional short dance interaction. Declining has no penalty or charge. Walking away before acceptance remains a valid decline; include an explicit decline option in the finished prompt. Use a fresh button press for timing so acceptance cannot accidentally complete it.

Use one short, forgiving timing pattern with a broad success window. Agreed base pay is already received upfront and never removed for failure, cancellation, or declining further interaction. Default to no performance bonus for the first version. If added later, display bonus amount and condition before acceptance; award that separate bonus at most once. A retry cannot trigger another base payment. Optional rewards supplement money, never gate escape.

Bar and dance interactions belong in a visibly marked safe lounge. Current lab is safe only because no monsters exist. Interaction circles are range markers, not shields. Before combat shares a level with these interactions, separate the lounge or enforce enemy and hostile-projectile exclusion. Test entry boundaries, cross-boundary attacks and player safety for the entire interaction. Do not let customers or safe zones become targets or sources of accidental damage.

## Safe bar: exactly two purchases

Show name, price, exact effect, current funds, and unavailability reason before confirmation. E opens a choice; opening a menu must not buy. Cancel/leave costs nothing. Use the same interaction system as customer prompts, allowing only one nearby interaction to own input at a time.

- Healing drink: restore a specified amount, capped at maximum health. Refuse at full health with “Health is full — no purchase made.” Refuse insufficient money. Deduct price and increase spent only after a valid heal succeeds. Display actual restoration if near the cap. No money changes on failed, canceled, or repeated input.
- Fictional power drink: temporarily multiply weapon damage by a specified factor. Present it as supernatural fictional energy with no claims about real alcohol/drugs. Refuse while a boost is active with “Boost already active — wait until it ends.” Refuse insufficient funds. Show multiplier and seconds before buying; display remaining seconds during play. Apply multiplier once, never repeatedly multiply stored damage. On expiration restore base damage exactly. Recommended rule: damage is determined when a bullet is fired; existing bullets keep their original damage. Expire based on gameplay elapsed time; timers pause consistently with game pause and clear on restart.

Purchase steps: validate item, funds, health/boost condition → apply effect → change available/spent once → refresh display. Guard duplicate input. Failed application leaves all state unchanged. Retain these rules across room changes. Keeping purchases repeatable is acceptable; finite funds limit them, with no restock system.

Planned editable records (not added to runtime settings yet):

| Record | Fields |
| --- | --- |
| economy | escape_goal, starting_amount, collectible values and unique IDs |
| bar.healing | price, heal_amount |
| bar.power | price, damage_multiplier, duration_seconds |
| customer offers | unique ID, fixed payment, position, timing window/duration |
| run values | total_recovered, available_money, total_spent, earned IDs, health, boost time, elapsed time |

Keep configuration (designer-chosen values) separate from run values (what changes while playing). Validate nonnegative prices/rewards, positive duration, multiplier above one, and reasonable healing. All numbers are tuning decisions to test, not promises of balance.

## Development order — one tested feature at a time

1. Finish current customer transaction and outstanding weapon checks with the user. Fix only failures. Preserve the customer demo; postpone timing expansion.
2. Add a single collectible using existing movement. Make it collectible exactly once. Then introduce shared run money values and both counters, routing the existing customer reward through the same award operation. Test collectible/customer awards, duplicate prevention and R reset.
3. Add player health and a controlled test method for reducing it, without monsters yet. Add safe bar healing only. Test full health, low health, insufficient funds, exact funds, capped heal, cancellation, and duplicate input. Complete collect → both counters → heal purchase → unchanged escape progress before expanding.
4. Add a slow bouncer to make health and healing meaningful: chase only, then bullet damage/death, then clearly warned attack and recovery. Add brief protection after a hit and defeat/restart. A warning is a readable pause or shape change before damage; recovery is a delay before the next attack. Guard earnings with this enemy. Finish basic combat before judging damage boosts.
5. Add fictional power purchase and countdown, test activation/refusal/expiration, then test with bouncer. No new weapons.
6. Expand the existing customer demo into Accept/Decline and a short timing challenge, using the same money system and a genuinely safe area. Test one payout, retry/cancel and no perfect-score requirement. Keep one or at most two offers.
7. Add ranged phantom with visible wind-up, avoidable projectile and cover. Test alone before combining with bouncer. Add simple obstacles; ensure enemies can route around them rather than becoming stuck. Show monster warning markers distinct from friendliness.
8. Connect three compact rooms. Room 1 introduces recovery/goal and bouncer; a safe lounge/bar area permits optional healing/dance after earning. Room 2 adds ranged pressure and cover. Room 3 contains exit boss. Preserve used rewards and purchases between rooms; check safe boundaries against both monster types.
9. Add one boss after ordinary combat works: two warned attacks and recovery windows, reuse existing enemy code. Defeating boss plus recovered total ≥ goal permits escape. Make required earnings available before this gate.
10. Add simple ending and completion timer; test complete attempts. Tune prices, warnings, reward amounts, health and encounter combinations using 3–5 playtesters. Target observed 5–10 minute successful runs. A rough design budget is room 1: 1–2 minutes; room 2: 2–3; room 3/boss: 1–2; transitions/optional interactions: 1–2. These are estimates, not test results.

## Ending and time

On escape show total recovered, total spent on supplies, money taken home (= available money), completion time. No moral ranking or invented ending outcome. Freeze values and timer at escape; avoid duplicate victory triggers. Start timer when player gains control, count active gameplay including optional interactions, exclude paused time and loading. Restart clears elapsed time; a failed attempt is recorded separately in playtest notes. Explain this rule when comparing runs.

## Scope and tradeoffs

Three compact rooms, two regular monsters, one small VIP miniboss plus one two-attack manager boss, one gun, two bar products, one reusable dance challenge and one/two customers is the upper bound for this beginner prototype. Additions increase testing needs, so stop expanding after these.

Keep placeholder art and a small safe alcove on the main floor and a safe lounge/bar in VIP. No dialogue trees, shopping inventory, item carrying, multiple drink varieties, complex boss phases, random levels or mandatory score ranking. Defer dodge unless ordinary movement demonstrably cannot avoid fair attacks. Use clear layouts and a small enemy count before complex pathfinding. Difficulty rises through warned behaviors, combinations, cover and limited money/healing, not unavoidable damage or padding. The bar replaces the earlier planned healing-pickup system for the first complete version; reconsider free healing only if playtests show it is needed. This avoids maintaining two healing reward systems at once.

## Research and evidence

See PLAYTEST_GUIDE.md for 3–5-person evaluation. Append user prompts (verbatim short quotations or explicitly labeled summaries), Codex suggestions/contributions, decisions, code changes, mistakes, fixes, command results and pending checks to DEVELOPMENT_LOG.md. Record what the creator explains unaided versus with hints; do not infer understanding or fabricate participant results. Distinguish automated engine assertions from interactive user reports. Ask immediately before deletions, commits or publishing. No history operation is authorized by this document.

## Current money milestone

Implemented one $100 pickup and a provisional $100 goal, optional $50 customer payment, shared RunState autoload, recovered/available displays, unique reward records and R reset. Healing spending is now implemented; successful purchases reduce Available only. Settings use earnings.escape_goal and earnings.pickup records. New room loads preserve RunState; R explicitly resets it. Runtime setting starting_amount was removed in favor of planned zero start; earlier pickup_value replaced by pickup.amount. Full escape and combat guarding remain later work.

## Authoritative story/progression revision — latest user request

This section supersedes older room assignments and completion-based dance payment wording. It is a plan, not implemented content.

She escapes a supernatural nightclub, recovering withheld earnings. Regular customers and other dancers are safe people, not enemies. Monsters trap people and guard money. Keep the agreed adult protagonist and angled full-body view.

| Area | Friendly interactions | Combat and progression |
| --- | --- | --- |
| Main floor | Safe alcove introduces optional dance and simple dialogue; other dancers safe | Possessed bouncer follows, visibly prepares before attack; defeat awards VIP key once |
| VIP lounge | Higher-paying offers; safe bar sells healing and fictional power drink | Bouncer plus shadow host (the planned ranged phantom, renamed conceptually) firing slow supernatural shots; distinct evil customer becomes miniboss; defeating him unlocks office |
| Manager office / exit | No new customer system | Manager final boss: warned heavy charge and ground slam; defeat releases withheld earnings once; exit requires manager defeated and recovered total ≥ goal |

No extra fourth room. Put safe spaces within the first two areas, with enforced enemy/projectile exclusion before interactions coexist with attacks. Current lab remains a safe test space.

### Three customer choices, data-driven

Organize dialogue and prices in named data records rather than embedding every line in scripts. Example opening: “Hey, lil mama, can I get a dance? I’ve got twenty.” Choices:

- Accept: “Pay first, then we can talk.” Show offered $20 and confirm before receiving base pay.
- Name rate: “My rate is fifty.” Customer accepts $50, politely declines, or leaves according to its record. If rate accepted, show $50 and confirm before payment.
- Decline: “No, baby. Not tonight.” No penalty or money loss; move on.

Low offers or refusing her rate do not make regular customers evil. Friendly customers never attack and bullets pass through them. Keep one friendly offer first, then reuse the flow with a higher VIP rate. Pay agreed base amount upfront once per encounter; accepting, reopening, canceling, retrying or revisiting cannot duplicate it. Current $50 demo remains until choices are built. Skip performance bonuses initially; if introduced, explain exact bonus and conditions before acceptance and keep base payment intact.

### Separate VIP evil customer

A specifically authored character, distinct from manager and friendly customers. Each dialogue route converges on her ending the conversation, his boundary-violating response (example “You think you can tell me no?”), and visible supernatural transformation. No route requires an unwanted dance or a specific answer. Never subtract earnings on refusal. Do not award a repeated payment through dialogue routes.

Provide a non-damaging transformation delay and room to retreat; change friendly/neutral presentation to an unmistakable hostile warning before enabling attacks. This is not the reward for a low offer or polite refusal. All regular customers remain safe. Keep this encounter outside the protected bar/dance alcove; relocate or stage it so transformation cannot violate safe-area rules. Reuse bouncer pursuit/attack code, add just one distinct attack, and award office unlock once on defeat.

### Doors, keys and withheld money

RunState will hold unique flags (true/false records) such as vip_key, office_unlocked and manager_defeated. Main bouncer awards VIP key once; only VIP door checks it. Evil customer defeat unlocks office only. Manager defeat releases its earnings record once and enables final exit condition; it does not substitute for other keys. Retain flags/reward IDs across area changes, clear on R/new attempt. Backtracking must not respawn rewards or lock already opened doors.

Ensure main-floor/VIP collectible money plus manager's released wages meet goal with surplus, even with all dances declined. Required money cannot be beyond exit. Keep bosses/keys independent of wallet so supplies cannot block progression. Ending remains recovered, spent, taken home, completion time.

### Updated staged order and scope control

1. Repair/retest current unpaid pickup and both counters before anything else.
2. Health and safe healing purchase tests, then bouncer pursuit, damage, warned attack and defeat. Existing controls remain unchanged.
3. VIP key and one door transition; test correct unlock and reset.
4. Basic three-choice friendly dialogue with upfront payment/no duplicates, without timing yet. Prioritize choices and combat over presentation effects.
5. Ranged shadow host and safe VIP bar; add power countdown after base combat. Test safe boundaries and purchases.
6. Add VIP evil customer branching/convergence, transformation delay, reused bouncer fight plus one distinct attack, and office unlock.
7. Manager's two warned attacks, one-time withheld wages, goal gate and simple ending/time.
8. Add one short optional timing interaction only after the complete route works; base payment remains upfront. Tune toward 5–10 minutes with 3–5 testers.

This latest story adds a second boss encounter. Keep it short by reusing bouncer logic; no additional enemy type, large dialogue tree, elaborate phases, branching endings, or extra gun. Defer dodge, bonuses, detailed art and extra effects. Suggested successful-run budget: main 1–2 min; VIP including miniboss 2–3 min; office 1–2 min; transitions/optional interactions 1–2 min. Measure real runs rather than padding with waiting.

### Required later checks

Every customer route (accept/rate accepted/rate refused/decline) preserves correct one-time upfront payment. Low offer stays friendly. Friendly customers/dancers cannot be shot. Every evil-customer route allows back-away time and reaches same boss/unlock without compulsory acceptance or earnings loss. VIP key never opens office; office flag never opens final escape alone. Boss rewards once, no dance required for goal, purchases change wallet only, safe areas block enemies/projectiles, room revisit preserves state, R resets keys/doors/rewards/health/boost/timer. Mark tests pending until systems exist.

## Current next step — health foundation

User reports pickup now works. Added shared current/maximum health and a display. H applies configured test damage once per press; R resets health and money. H is development-only and must be disabled via testing.damage_key_enabled before release. At zero health this lab still permits movement; defeat screen and combat are not yet implemented. Test before adding safe healing purchases. Existing test-room customer interaction remains unchanged.

## Current step — healing purchase lab

User confirms health works. Added one safe test bar, now relocated to top-center: E shows $20/up to 30 health before purchase, Enter confirms, Esc or walking away cancels. Shared buy_healing validates settings, full health and funds before changing values. Actual restoration capped at max health. Recovered total untouched; Available decreases, total_spent increases. One success per menu opening prevents repeated confirmation spending. R clears money/spent and restores health. No power drink/combat yet. Safe currently means no monsters exist; enforce safe boundaries before combat coexists. Test this loop before bouncer.

## Current step — pursuit-only bouncer

User confirmed healing test. Added hostile bouncer restricted to orange lower-left practice zone (floor positions). It follows only while player's feet are inside and stays inset by its radius. Bar and customer outside remain safe from pursuit. No attacks or hostile projectiles exist yet; no claim of complete future safe-area protection. No enemy health/bullet damage/key in this step; player bullets pass through enemy layer until damage milestone. Test follow/stop/reentry/reset, then add bullet hits separately.

## Current update — bouncer target damage

Pursuit confirmed by user. Player bullets now hit bouncer for weapon.damage (20); bouncer uses enemies.bouncer.health (60), flashes on hit and disappears at zero. Shared defeated_enemies remembers defeat across room instances; R clears it. No enemy attacks or key reward yet. Align feet left/right for a straightforward keyboard aim test; drawn bullets travel above their floor collision path at the shared weapon height. This supersedes the earlier bullets-pass-through-bouncer instruction.

## Expanded room layout — latest

View now 1280×800 with default window 1152×720; overrides earlier 960×640 framing. Character remains 112 pixels tall. Floor expands, bar is at back-center, customer farther right, money left, and practice zone wider. Interface placement uses current view size; purchase menu stays centered. Stop/relaunch for new window settings. Godot embedded/fitted preview may retain its own window size; enlarge it manually for comparison. Movement speed, weapon, rewards/prices and enemy behavior unchanged.

## Current step — warned bouncer attack

Bouncer now stops to warn for 0.9 seconds with a floor circle, strikes once for 15 if feet remain within 72 pixels and inside practice zone, then recovers for 1.2 seconds. Player has 0.75 seconds of protection from further enemy damage. Config values are in bouncer/player records. Leaving zone protects bar/customer interactions. Shoot during warning/recovery; defeat still takes three hits. At zero player health, enemy stops but defeat screen remains next. H is still test-only and bypasses enemy protection. Prior “no enemy attacks” notes describe earlier builds.

## Current milestone — defeat and fresh attempt

At zero health, DEFEATED overlay freezes game objects, blocks rewards/purchases, and offers Restart button or R. Both clear money/spent, used rewards, enemy defeats and hit protection; full health and original room return. Existing bullets disappear with old room. Temporary H can reach zero for fast testing; disable before final release. Earlier notes allowing movement/healing at zero are superseded. No VIP key/door yet; those follow this reset test.

## Current step — VIP key drop

Defeat/restart confirmed by user. Bouncer now drops gold VIP key at its death position. Walk heels into key ring to collect; top-left key status confirms it. Shared collected_keys/pending_key_drops retain key/drop across room loads, independently of money. R clears keys/drops and restores bouncer. No key price or earnings reward. Door/transition are next; do not claim VIP is playable yet. Key ID/name/range stored in progression.vip_key settings.

## Current dialogue frame milestone

User confirms key collection. E near unpaid customer now opens framed dialogue instead of paying immediately. 1/Enter or Accept confirms displayed $50 upfront payment once; 2/Esc or Decline costs nothing and permits talking again. Player movement/aim/shoot are locked while talking; customer is in safe area. Speaker/text/choices in customer.dialogue settings. Original drawn border/emblem inspired by reference, no image assets generated/imported. This is only the two-choice frame; rate negotiation and dance timing remain later. Locked VIP door still pending.

## Friendly population and possible energy — 2026-11-15 clarification

Current world has only one customer. Friendly safety has automated evidence for that customer, not dancers; player recognition needs external playtesting. Keep broad checklist item open. Suggested incremental addition: one friendly dancer with FRIENDLY label/diamond, different silhouette from customer, no attack/damage/collision against player bullets. Test before duplicating. Main floor and VIP can each later have a few safe people using shared templates; office can remain focused on boss. Avoid elaborate crowds and unique dialogue trees in 5–10 minute prototype.

User proposes talking/dancing draining energy. This is an unresolved design idea, not an implemented requirement. Codex recommends talking and declining remain free, no health loss for dance, and no new energy meter yet. Time spent is already a cost; a later separate stamina/energy system would require recovery, HUD explanations, cost display, cancellation/refund rules and preventing deadlocks. If selected later, base payment stays upfront once, cost disclosed before consent, rest is free/safe, and no mandatory dance/energy purchase can block escape. Do not conflate energy with health. Clarify user intent before implementing a cost.

VIP door remains planned and not built; current question highlights population/safety work before treating that milestone as done.

## Friendly population — current step

One fellow dancer near upper-left, three friendly customers at upper-right/right/bottom-right. A offers $50, B $20, C $35; E talks to nearest eligible person. Dancer dialogue is free, all customers pay their own displayed amount once. Short distant labels reduce clutter; FRIENDLY diamond persists. All are outside bouncer practice zone, with no collision/damage/attack code. Additional customer records in additional_customers; dancer in friendly_dancer. Energy/stamina separate from health is agreed as a possible later dance mechanic; not implemented. Talking and declining remain free. No VIP door added yet.

## Pole obstacle test

One placeholder pole at (480,580), near practice zone middle. Raised circular base blocks feet; thin shaft blocks bullets. Move around either side and watch bouncer route around it. Enemy uses small waypoint graph (connected temporary walking positions) only for this simple obstacle layout. Solid base prevents slam hitting through it. All geometry values in obstacles.poles. No pole-dance animation/interaction yet; no extra obstacles.

## VIP door lock — current step

Pole test confirmed. Far-right VIP door at (1180,350) uses E. Without vip_key it explains the bouncer/key requirement. With key it opens, disables its floor collision, retains key, and spends nothing. Shared unlocked_doors persists until R/new attempt. Door ID, required key, position/range and messages are editable in progression.vip_door. This is the lock test only; VIP room connection is next. Existing boundary wall still contains the test room.

## Current guidance/reaction/pole test

Start cue directs player to blue-outfit dancer (upper-left); advice is optional, never a progress gate. On bouncer defeat dancer automatically celebrates in a five-second nonblocking speech bubble, once per run. Her E conversation still reflects victory. After defeating bouncer, approach pole and E to practice; E again steps off at entry spot. Simple raised leaning pose with hands toward pole, gun hidden; no movement/shooting/payment/energy. Only player mounts; no NPC routine/timing yet. Mounting blocked while bouncer alive to avoid using practice as combat invulnerability. R resets story prompts and pose.

## Latest story opening and upcoming layout/balance revision

User dislikes current scattered test-room format and wants a thought-led start. Implemented opening thought about starting night/talking to Angel; Enter or Begin night starts control. Angel is renamed and introduces supernatural threat, unpaid money, attack avoidance and VIP key. No forced walking; objective points to Angel. R repeats opening; room revisits within a run do not.

Next design pass proposed: central pole/dance area, patrons clustered at tables around edges, Angel by stage, bar along back, legible path to VIP; more safe people only where uncluttered. Tables can become deliberate cover later, with enemy routing checks; do not scatter more obstacle/labels without layout test. Current safe zone geometry must be retested if people move.

Balance proposals (NOT applied): trial $500 escape goal once reachable non-dance earnings across all areas exceed it, and bouncer damage20 rather than15 (5 vs7 hits from100 health). Higher goal must not make dances mandatory. Preserve warnings/recovery; add pressure through host/encounters, not unreadable speed or punishment for dialogue. Evaluate time-to-defeat and completion with actual testers. Current active goal100/damage15 retained for this opening-only change.

## Current main-floor layout

Opening approved. Reorganized existing floor into central dance/pole area with Angel safely above-left, three seated customers near round tables at right, back bar and far-right VIP door. Tables block walking on same base layer as pole; bullets pass them for now (they are furniture, not cover). Bouncer arena stays away from friendly interaction ranges; routing knows about furniture. No new patrons, price/goal/damage or enemy added. Test paths, labels and pole detour before expanding.

## Left-side population update

Two fellow dancers now: Angel (blue, story guide) and Jade (pink, left edge). Four customers; new Customer D sits by a left-side table and offers $25 once. Nearest-person E and safe markers reused. Speaking to Jade does not dismiss the Angel objective. No difficulty or money-goal change yet. Goal100 is still provisional; later goal500 requires guaranteed non-dance supply.

## Current milestone — connected VIP placeholder

After unlocking main-floor VIP door with E, press E again to enter. Blue-toned VIP room has a MAIN FLOOR return door at left; E returns near original door. Shared health, Recovered/Available/Spent, keys, unlocked doors, paid customers and defeated bouncer persist; collected bundle does not respawn. R in either area resets entire attempt and loads main floor opening. Same room/player/interface code reused with area_id; arrivals/door targets in settings. No VIP enemies, rewards, new bar or NPCs yet. One objective at a time: Enter VIP after main tasks, Return to main floor in empty VIP test room.

## Latest $500/bouncer-control revision

User confirms VIP connection, asks bouncer to prevent earning/pole practice and sets night goal500. Main bouncer now blocks customer payments until defeated; people can safely explain refusal before fight. Pole was already blocked while bouncer alive. After victory offers unlock: A200/B150/C150/D200 (temporary data values), plus100 floor wages. Total800; A+D+bundle exactly500 or any three offers+bundle suffice, so no individual customer or every offer is compulsory. Each payment upfront once; no payment on blocker conversation. Some customer income required. Spending never lowers recovered total. Goal500 concerns eventual escape; current VIP travel still uses key only and no final ending exists.

Objectives now prioritize bouncer defeat after Angel before wages/customer earnings, avoiding being instructed to earn when blocked. On R, blocker/goal/rewards reset. Bouncer stays confined to combat area; does not hurt safe people or attack during conversations. Actual physical interruption/NPC harm is not part of this change. Earlier150/$50/20/35/25 examples are superseded. Prices/damage unchanged.

## Roaming main-floor bouncer

User finds box too easy. Bouncer now pursues across whole floor, old box outline removed. Teal circles protect bar/friendly areas; enemies cannot enter and their attacks cannot damage player inside. Player/bullets cross boundaries freely. Opening/conversation input locks also prevent bouncer attacks. Furniture and safe-area boundaries participate in simple routing, refreshed at most every0.25s when blocked. Existing 15 damage/0.9 warning/recovery/500 goal unchanged. Dance payments/pole remain blocked until defeated. No ranged enemy yet; future hostile shots must respect safe areas.

## Latest: Angel starts encounter; earn while pursued

Bouncer waits until Angel briefing is closed; no early attacks/damage. Then roams while she moves between paying customers. Removed kill-first payment gate; customer offers can be accepted while he lives. Large safe circles disabled (scripts/data retained, no files removed). Enemy resets attack preparation during dialogue/bar reading and gives fresh warning afterward. Bar menu locks movement/shooting; Esc closes. No permanent geographic safe spots in current main room. Friendlies remain unharmed. Enemy health180 with20-damage shots =9 hits; speed90/damage15/warning0.9 unchanged. Goal500 remains. Pole practice still victory-only. This supersedes prior blocked-offer/teal-circle instructions.

## Latest: protected reading/reaction window and key+earnings VIP gate

Enemy remains stopped during conversation and1.25s after closing, allowing movement/shooting before pursuit resumes. Same close-menu grace for bar. Duration in player.dialogue_recovery_seconds, reset with run. VIP door now requires key and total Recovered ≥ earnings.escape_goal500, not wallet; guard runs on unlock and entry. Return door remains unrestricted. Required amount derives from goal rather than duplicate constant.

Distinct customer voices and responses in data: A respectful200, B awkward200, C patronizing150, D sexist150. Regular customers remain noncombat; FRIENDLY means safe, not endorsement of their speech. A+B+bundle meets500 so rude customers can both be declined. Their refusal carries no penalty. Evil transforming VIP customer remains future/separate. Earlier key-only entry and A200/B150/C150/D200 examples superseded.

## Latest trigger fix

Bouncer activates on closing Angel briefing OR attempting to talk to any nearby customer. Customer trigger occurs when opening, before acceptance/decline/payment, so skipping Angel cannot avoid threat while earning. Opening thought and distance checks still apply; Jade alone does not activate. He still pauses during conversation and1.25s afterward, then pursues. No money, damage or door requirements changed.

## VIP direction and pause feedback — 2026-11-15

User wants VIP sexy/sultry and harder than main floor. Plan richer purple/red lounge staging, intimate seating and pole/bar atmosphere with placeholder shapes first. Increase challenge through bouncer+shadow-host combinations, cover, clearer warned attacks and short miniboss; preserve readable player silhouette and safe interactions. Do not simply flood with enemies or hide attack tells. No new art generated.

User dislikes current post-dialogue pause/stop-start flow. Redesign this before further encounter tuning; current behavior remains unchanged until tested replacement. Customer rate negotiation remains next feature after launch issue resolved.

## Latest: approach triggers, reading-only pause

Walking within140 pixels of any customer triggers encounter before pressing E; distance editable at enemies.bouncer.customer_alert_distance. Angel-close still triggers. Intro and dialogue are protected. Removed post-reading grace timer entirely. After dialogue/bar closes, enemy can pursue immediately; attacks start their usual warning afresh. Read-only pause remains. Key+500 Recovered VIP gate unchanged. Earlier E-only/grace examples superseded.

## Current VIP direction — private suites (November 15)

Planning only; no private-room combat implemented yet. This supersedes the open-lounge-only VIP layout. Preserve main floor, key plus500 Recovered entry gate, controls, shared run state, reading-only enemy pause and stamina system.

Keep three major areas: main floor, VIP (small shared lounge plus two private suites), manager office. Suites are subdivisions of VIP, not additional full-length levels. Use readable door labels and one current objective. Theme: recover withheld-pay envelopes from supernatural occupants, then get the manager's seal to open the office. Envelope values remain to be balanced; each unique reward pays once into Recovered and Available. Office access uses the seal, never the spendable wallet. Respectful main-floor customers plus wages still satisfy500, so rude offers remain optional.

Suite1 introduces one shadow host guarding an earnings envelope. Warn before slow supernatural shots, leave an escape/dodge route and readable furniture. Test this single encounter before adding enemies. Suite2 introduces the separately authored evil customer: every dialogue choice ends in a clearly visible transformation with time to retreat; refusing never removes money or requires accepting a dance. Defeat rewards an envelope and the manager's seal once. Reuse bouncer behavior plus one attack. Regular customers/dancers remain unharmed by bullets regardless of stamina. Being rude or making a low offer alone does not make a customer an enemy.

Low stamina already slows walking but never disables shooting. Do not add a stamina threshold to eligibility to fight; the player can shoot supernatural hostiles at any stamina. Stamina drink remains optional recovery. Increase challenge through enemy placement, combinations and recoverable attack patterns rather than just health or crowding. Start one ranged enemy, later test up to one chaser plus one ranged foe in adequate space. No new enemy type beyond planned bouncer/shadow host and reused miniboss. Tune count after actual runs.

Next build: one reachable private suite with a readable exit, one shadow host and one guarded envelope. Test warning/projectile collisions, friendly safety, pickup once, revisit persistence, retreat and R reset before Suite2. Scope target remains5–10 minutes; defer extra suites, extra guns and elaborate dance timing until escape works.

## VIP fellow dancers and house mom — November 15

Confirmed: VIP includes friendly fellow dancers as well as customers, in the shared lounge outside private suites. Reuse existing friendly dancer appearance/dialogue records with distinct names/outfits and local advice; no damage handler/collision target. Their conversations remain free, protected while reading, and do not replace Angel's main-floor briefing. Exact names/positions to decide during VIP layout.

User clarified that the house mom, not the protagonist, can become an enemy and be defeated depending on interaction. Add a separate house-mom character with dialogue. Recommended optional design, not yet implemented: leave/decline ends safely; a clearly labelled confrontation leads to supernatural reveal, retreat time and shootable hostile state. Do not use an unexplained instant-death dialogue trap. Until the supernatural reveal she is not a bullet target. Friendly fellow dancers remain safe. Specific dialogue branches/rewards remain to be authored and reviewed.

Keep existing evil customer and manager encounters. To contain scope, defer house-mom combat until first private-suite/ranged encounter works; reuse bouncer combat with existing warned attacks rather than invent a new enemy type or full boss. Optional house-mom reward cannot be required for office access or escape. Manager's seal remains with required suite progression, so choosing a peaceful exit from her dialogue cannot block completion. Do not put this optional fight inside the protected bar/dance space; provide a separate staging location or enforce separation before combat.

Immediate build still: VIP shared lounge with fellow dancers and first private suite, one shadow host and envelope. House-mom dialogue/combat follows in small tested stages. Scope risk: extra optional encounter may exceed5–10 minutes; measure runs before expanding, and simplify her fight rather than dropping confirmed customer/manager progression.

## Implemented VIP layout checkpoint — November 15

VIP shared lounge now built: two friendly dancers Luna/Honey, purple lounge decor, four furniture objects and existing bar. First private suite reached through extra data-record door, with return to VIP. New suite area reuses room.gd and preserves RunState across transitions. Objective directs exploration only; no suite reward or enemy yet. Next implementation is shadow host slow warned projectiles plus guarded envelope, after creator layout check. House mom/evil customer/Suite2/office remain future.

## Implemented Suite1 shadow host — November 15

Following creator approval of layout, Suite1 now has one stationary shadow host with locked-direction warning, slow supernatural shots and recovery opening. All stats in enemies.shadow_host; guarded150 envelope record in vip_suite_one.guarded_earnings. Objective moves from defeat to recover to return. Existing safe lounge untouched: shots/enemy cannot follow scene transition. Return remains open; retreat before kill resets host health, while actual defeat and claimed reward persist. No extra enemies until creator checks difficulty/readability. Next planned feature is Suite2 transforming evil customer; optional house mom follows later.

## Latest implemented loop and evil customer — November 15

User requested a fuller level2: possessed bouncer, thought directing Luna, earn customer money for suites, Honey's retreat briefing, tougher/faster main/VIP enemies and mobile tough suite host, evil customer, remember house mom. Built and tested progression before adding separate evil encounter. VIP arrival bubble is once/run. Bouncer wake on Luna-close or VIP customer approach; no post-reading delay. Suite1 gate checks Luna,300 earnings specifically from VIP customer IDs, VIP bouncer defeat, Honey read; purchases cannot reduce this earned total. Friendly VIP offers200/180/150; first two meet300 without rude offer. Honey explains retreat to supplies and unfinished fight resetting; suite monsters never follow into lounge, but alive lounge bouncer remains a threat.

Main bouncer240HP/speed125; VIP320HP/speed155/damage20; host300HP,145px/s moves during recovery and stops for locked-aim warning. These are creator-requested starting difficulty values, not validated5–10minute balance. Stats remain in data.

Then built Suite2 and a specifically authored customer: every dialogue choice ends in boundary-setting and2.5s supernatural transformation with free movement/retreat. Before reveal no target collision; afterward reusable bouncer combat360HP/speed160. Suite2 requires Suite1 envelope, in addition to VIP progression. Defeat grants200 envelope and manager seal via existing unique key/reward records. Original friendly customers/dancers stay invulnerable. Distinct miniboss attack still pending; initial fight shares bouncer slam. House mom is next optional encounter, not included yet. Office door/boss/ending still future; current seal is saved but cannot yet open an unbuilt office. Scope/duration must be measured after creator combat feedback.

## Current design update — faster attacks, victory tips and hostage rescue (November15)

User finds attacks too easy to avoid; requests faster slams or danger in circle, celebratory money rain on pole, faster Suite1 orbs/damaging beam, post-Suite1 relief interrupted by friend crying for help from Suite2, four hard enemies holding her hostage. Implemented faster warned slams rather than passive warning-circle damage: main0.45s/VIP0.35s/captors0.4s warnings,0.2s strike/range90/recovery0.65. After impact, entering remaining live strike can hurt; maximum one successful damage application per attacker per strike, global hit protection retained.

Main pole gives50 victory tips once per run after main bouncer defeat, with3s falling-money drawing. Tips count in both counters;500 gate and requirement to earn from customers still hold. Remount is practice without another payment. Suite1 orbs360 speed;0.8s thin harmless aim warning then0.4s bright damaging beam25, orb and1.2s recovery movement. Fixed aiming and sideways dodge remain, beam clipped by solid walls and cannot hurt during reading.

Return to VIP after Suite1 envelope triggers two-step thought: relief, then Help! Help! from Suite2. Captions plus verified2.2s placeholder distress chime; attempted local speech generation returned empty files, so voiced speech not implemented. Cue once/run. Suite2 now Nia rescue: one evil customer320HP plus3 guards180HP each,2.5s transformation warning, speeds155–170, fast bouncer slams. Both boundary-setting dialogue choices start same fight with no earnings/stamina cost. Nia safe throughout, free contextual dialogue; all4 defeats produce rescue flag, enable200 envelope and drop manager seal once. Defeated guards persist across retreat, survivors reset health; re-entry warning does not redraw dead leader. No escort mechanic. These changes supersede single360HP customer encounter. House mom remains optional next; office/boss/ending still future. Human-test the difficulty and duration rather than claiming balanced final values.

## Retry/checkpoint, beam contact and checkerboard — November15

User reports accidental R near E, frustration restarting Level1 after Level2 defeat, beam should damage on any visible contact, wants checkerboard club floor. Implemented P confirmation (R unbound). F8 initially considered/implemented, then changed to P because F8 is Godot Stop; keep player controls clear. Cancelling restores previous input-lock state, including dialogue/pole/intro; default button focus Keep playing. Defeat screen direct Retry button already constitutes intentional action and goes to current-level start.

RunState captures once at first VIP entry, including all money counters, unique reward IDs, enemy defeats, keys/pending drops, door unlocks, story flags via deep copies. VIP and both suite deaths retry VIP with full health/stamina, restoring original entry money and all Level1 completion. All later Level2 actions roll back. Snapshot survives retries but full new-run reset clears it. No replay-money duplication or checkpoint overwrite on backtracking. This is an entry checkpoint, not continuous saving or last-suite respawn. Current tests supersede old R/suite-to-main reset assumptions.

Beam now tests both floor footprint and full upright visible body against elevated light segment, expanding for light width; each live beam damages once even if a preceding orb granted hit protection. Reading still prevents damage; walls still clip beam. Charging graphic changed from light-like thin line to floor dashes so harmless warning is distinct from damaging bright beam. Checkerboard60px tiles alternating19131f/49334f replace floor grid; center dance floor outlined, decorative rugs/seating retained. Human visual/readability checks pending.

## Optional house mom implemented — November15

After user approved house mom as next step, added Miss Velvet on VIP right side at1160,560. E offers labelled Optional fight confrontation vs free walk-away. Neutral placeholder is not a bullet target; chosen confrontation sets reveal flag,2.5s visual warning with retreat, then reusable bouncer-style monster260HP/speed150/damage20/warning0.5. All dialogue, name/reveal line, appearance accent, stats and100 reward in named JSON records. Reward once via existing collectible logic, separate from300 VIP-customer gate, suite rewards and manager seal. Skipping leaves all required progression possible. Starts away from bar/pole, pursues within existing lounge, and pauses for reading/purchases; no new safe-area walls. Retreat through existing doors remains available; unfinished enemy restores full health with new warning on revisit. Defeat/reward persist within run; VIP checkpoint rollback resets this optional progress too.

Honey's auto show waits for active house-mom transformation/fight; if show already in progress, house mom's dialogue explicitly defers confrontation and either reply ends peacefully. This protects the celebration without adding a progression requirement. Next required build is manager-office door/area using seal, followed by boss and ending. Human playtest difficulty/duration not yet verified; optional encounter reuses combat to contain scope.

## Latest Honey trigger correction — November15

User prefers dance after house-mom defeat. Changed celebration to required_enemy_ids in Honey record: vip_bouncer and vip_house_mom. VIP bouncer also required for lounge safety; suites/collections no longer required for Honey show. This supersedes original all-rooms trigger. Optional house mom still not a gate for suites or future manager office. If skipped, this specific celebration is skipped. Existing movement/confetti/cheer/one-time/revisit behaviour retained. Updated Honey-ready test seed to mark house mom defeated. Next required work: office entrance/area checking manager seal, manager charge/slam boss, escape/ending counters/time, then full-run balance/5–10minute testing.

## Latest dialogue/entry polish and final-floor design — November15

User wants house-mom replies Give back / Nah bitch this our money then fight; clarified via question that BOTH spoken choices start fight, with separate Leave/Esc. Implemented exact data lines, optional-fight warning, separate close signal/Leave button for house-mom dialogue only; Esc closes that dialogue without resolving a spoken choice. Other customer's2/Esc decline remains unchanged. During Honey show dialogue remains noncombat because confrontation_allowed is false.

User wants entering rooms to feel like crossing a doorway. Built normal-travel departure step0.18s with0.22s fadeout, arrival24px step and0.3s fadein plus brief room-name title. Input/enemies protected during transition, prior intro lock restored. Nia help cue waits until arrival fade finishes, then plays normally; Honey doesn't compete with distress bubble. Test jumps/retries stay instant. Fade settings data-driven. Human visual check pending.

Final-floor plan, not implemented: third major area is manager-office approach plus boss room. Exactly3 authored evil customers from earlier nights return with coercive/misogynistic dialogue and supernatural reveals; no required unwanted dance or loss for saying no. Use this user-offered earlier-night alternative to preserve current safe friendly customers and guarantee3 opponents regardless of current-night accept/decline choices. Recognition variants can reference past boundaries later; don't equate every declined/low-offer customer with evil. Antagonists may insist she is coming home with them; her response rejects that and combat follows visible transformation/retreat warning. Keep dialogue non-graphic and data-recorded.

Difficulty order: main floor < VIP/suites < final trio < manager. Reuse2 existing regular behaviours for trio (e.g.2 pursuing enemies plus1 ranged) to add pressure through combinations rather than only inflated health. Tune their values/spacing after Level2, keep full warning/readability. Manager remains strongest via warned heavy charge and ground slam, recovery openings and possibly one clear escalation, not unavoidable hits. Seal opens final-floor entrance; trio clearance opens manager encounter. House mom remains optional for required gates. Add a final-floor-entry checkpoint to avoid replaying VIP on boss defeat. Keep one compact final area rather than another long floor; measure5–10minute duration before adding more content. Next build only entrance/checkpoint/layout, then trio, then manager, then ending.

## Checkpoint proposal and playtest sharing — November15

User asks if each Level2 monster should be checkpoint and how to share; tester may use Mac/iPhone. Recommended per-defeat progress with safe room-entry retry, preserving individual captor kills and consistent money/spending/unique rewards. No checkpoint gameplay change this turn; implementation still pending. Current package retains VIP-entry rollback. Prepared local source ZIP for immediate Mac testing through same Godot4.7.2 editor. Standalone app blocked by absent templates/preset; iPhone needs touch controls and device-tested Web export. Source package launch/import checked; no hosting, publication, messaging or Git history actions. SHARING_GUIDE.md has steps.

## Implemented progress checkpoints and earned upgrade — November15

User "sounds good" accepted checkpoint-first/final-floor plan, adds desire to upgrade gun after clearing Level2. Codex recommended/implemented one free upgrade from20 to30 damage on same gun, optional house mom excluded from required list to preserve her optional route. Unlock requires VIP bouncer, Suite1 host and all4 captors. Claim via VIP bar3/Enter; show priceFREE, before/after damage, locked/claimed status. Existing drinks remain1/2 and multiple purchases per menu. HUD/current projectile damage and gold gun gem use shared upgrade state. No new weapon/controls. All values/required IDs editable in weapon.upgrade record. Final-floor trio/manager should be tested at both20/30, with upgrade useful and final manager still strongest; no mandatory upgrade gate for escape.

Built agreed checkpoints before upgrade: each Level2 room sets safe retry entrance; enemy defeated IDs stored centrally via mark_enemy_defeated; retry resets only health/stamina/temporary attack state while retaining current money/rewards/spending/keys/story and upgrade. Surviving enemies restart full health; dead captors stay dead individually. No snapshots rewinding rewards/purchases, so no retry reward duplication. P and defeat UI explain progress kept/current room. Main-floor retry still full new run. Existing VIP-entry snapshot helper retained for backward compatibility/testing, but active Level2 retries use progress checkpoint. Prepared test-run flag and menus preserved.

Next build remains final-floor entrance/checkpoint/layout, then3 prior-night evil customers, manager, ending/timer. Checkpoint API accepts scene/spawn/title so final floor can extend it. Human gameplay/duration/visual feedback pending. Existing source playtestZIP predates this milestone; regenerate when sharing resumes.


## December 3 deadline update

Latest user priority: finish Level3 and reduce the black room-transition pause for today's5:30pm Eastern submission. Reuse working systems; defer further general visual cleanup and optional power drinks/timing challenges. Implemented office customers→manager→released earnings→escape, per-enemy retry, seventh dev shortcut, faster translucent transitions. Next: creator tests new content, fix reported failures, human full run from beginning, then determine required local submission artifact. Do not publish, commit or delete without permission. Automated progression is not a human balance/playtime pass.
