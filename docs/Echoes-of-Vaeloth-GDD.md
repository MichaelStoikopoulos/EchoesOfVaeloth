# Echoes of Vaeloth

Game Design Document  •  v1.1  •  29 December 2026

*Some gods were never meant to be remembered.*

## The adventure

> Four strangers follow different clues into the same sewer. Before they leave, they must decide whether to trust the only man who can read the inscriptions beneath the city.

### What players do

Explore a branching dungeon, fight through a mixed group of enemies, read the room for clues and open a way back. Spend shared gold in town, improve individual builds and return with another hero to solve a secret left behind.

### Decisions that shape every room

|Hero|Combat identity|Optional discovery|
|---|---|---|
|Durgan|Block, build Rage, break a crowd|Redirect sunlight with a shield|
|Kael|Move, evade, switch range|Shoot a distant mechanism|
|Elyndra|Manage Mana and elemental zones|Power a sequence of ancient altars|
|Nyssara|Flank, build combos, strike priority targets|Pick locks and disarm traps|

### The design contract

One player can complete the whole story with any hero. Up to three friends can join without falling behind in level. A puzzle may reward a specialist, but the main route must always work without one.

Weapon attacks carry combat. One selected spell and a 15-second personal spell lockout make timing matter. The ranger’s wolf is the only player summon.

A fire sword has visible flames even at low settings. A dwarf’s hammer fits his hands and reach. Players must read both details from the gameplay camera.

### Changes in v1.1 · 29 December 2026

Nyssara joins the roster. Local, private online and hybrid groups support one to four players. Her kit and the new encounter budgets are draft tuning. This edition describes the intended game, including features still to build.

### Reading this edition

Rules capture player decisions. Drafts are proposed content, numbers or implementation choices for testing. Open questions remain undecided. All names are working names. A design entry does not imply a feature has shipped.

## Heroes and loadouts

> Each hero needs a different answer to the same threat. Test all four against a shield bearer backed by two archers before adding more equipment.

### Weapon rules

|Hero|First family|Second family|Defence|
|---|---|---|---|
|Dwarf|One hand + shield|Heavy two-hander|Block|
|Ranger|Two-handed sword|Bow|Dodge roll|
|Mage|One-handed blade|Staff|Blink|
|Rogue|Paired daggers|Paired short swords|Shadow Step|

Two weapon sets switch freely in combat. Use unlimited basic arrows. No quiver, ammunition counter or magical off-hand slot. Switching preserves resource and cooldowns. Only the dwarf has a shield slot, tied to his one-handed set.

### Draft weapon catalogue

Dwarf axes cleave or bleed, hammers break armour and maces stagger. Give each a one-handed and two-handed version. Bucklers reward counters, round shields balance mobility and protection, tower shields maximize coverage.

The ranger chooses a quick bastard sword, balanced greatsword or sweeping claymore. Shortbows favour movement, longbows favour precision and composite bows penetrate armour.

The mage chooses a longsword, rapier or sabre. Wooden staves improve recovery, crystal staves increase damage and runic staves widen spell areas. Staff material and elemental enchantment are separate properties.

Nyssara favours quick dagger attacks or the longer reach of paired short swords. Draft each pair as one item to keep swapping and trading simple.

### Draft resource rhythms

Rage starts empty. Award 10 per normal kill, 25 for elites and 50 for bosses. Award 3 for a block or heavy hit and 2 when hurt. Begin decay after 10 seconds out of combat. Test a lone boss and kills by allies so the dwarf never depends on landing every final blow.

Stamina starts full. Restore 20 per second after a one-second pause. A roll costs 20. A perfect dodge restores 25 and boosts the next attack’s critical chance. Mana starts full, regenerates by 2 per second and gains 5 per sword hit or 1 per staff hit. Blink costs 15.

## Controls and combat

> Keep both thumbs on the sticks during combat. Attacking, defending, weapon swapping and casting all sit on the shoulders and triggers.

### Draft controller layout

|Action|PlayStation|Xbox|
|---|---|---|
|Move / aim independently|Left / right stick|Left / right stick|
|Attack / cast selected spell|R2 / L2|RT / LT|
|Defend / swap weapon set|R1 / L1|RB / LB|
|Cycle spells / drink potions|D-pad left, right / up, down|D-pad left, right / up, down|
|Interact / jump|Cross / Triangle|A / Y|
|Inventory / pause menu|Touchpad / Options|View / Menu|

Support keyboard and mouse alongside controllers. Draft bindings use WASD, pointer aim, left click to attack, right click to cast, Space to defend, Q to swap, wheel to cycle and E to interact. Allow rebinding. Revive prompts take priority over jumping beside a fallen ally.

### Weapon rhythm

The third hit of a melee combination automatically becomes a heavy attack. Draft damage sequence is 100%, 100%, 130% with extra stagger on the finisher. Tapping advances one strike. Holding repeats the sequence or fires basic bow and staff shots. Basic attacks remain free even when exhausted.

Use movement direction when the aim stick rests. Test light aim assistance, reduced movement during attacks and swapping after a committed strike. Draft critical chance starts at 5% with 150% damage. Test caps of 50% chance and 300% damage.

### Defence and feedback

Block frontal blows, with weaker protection from a two-handed weapon. A timed block staggers. Roll through danger or blink across enemies without bypassing walls and locks. Defence is independent of spell timers.

Show an interrupted attack, displacement, a fall, a timed stun and armour loss differently. Test brief impact pauses, optional damage numbers and persistent boss health bars. Draft rule disables direct friendly fire.

## Levels and attributes

> One campaign owns XP and level. Each hero decides independently how to spend the points that level earns.

### Progression rules

Start at level 1. Stop at 50. Earn three attribute points per level gained and one skill point at every even level. At level L, earned attributes equal 3 × (L − 1) and earned skill points equal floor(L ÷ 2).

|Level|Earned attributes|Earned skill points|Active milestones|
|---|---|---|---|
|1|0|0|Basic combat and defence|
|10|27|5|First active, one free rank|
|15|42|7|Second active available|
|20|57|10|Third active available|
|25|72|12|Fourth active available|
|50|147|25|26 total ranks with free rank|

Each hero has four actives and four always-on learned passives. Each skill has five ranks. Unlocking permits investment. Only the first active gets a free rank. At the cap, 14 of 40 ranks remain unfilled. Never charge for or refund the free rank during a respec.

### Draft starting attributes and bonuses

|Attribute|Dwarf|Ranger|Mage|Benefit per invested point|
|---|---|---|---|---|
|Strength|16|10|6|+1% melee damage, +2 kg|
|Dexterity|6|16|10|+1% ranged, +0.2 points crit|
|Vitality|14|10|7|+5 HP|
|Intelligence|5|7|17|+1% spell damage|
|Endurance|13|10|12|+2 class resource|
|Luck|6|7|8|+1% magic find, +0.5% gold|

Each starts with 60 points. Nyssara’s draft spread and resource rule appear in her profile. Draft maximum resource is 100 for Rage, Mana and Stamina at starting Endurance. Apply increases above that baseline. Equipment requires level and attributes. Allow unspent points. Test a 100-point limit per attribute before adopting it.

## Spell rotation

> A player may change the selected spell at any time. Changing the icon never makes a spell ready sooner.

### Rules for every hero

Show one large icon at the lower right of each player’s HUD with arrows and cost. Cycle only learned active spells. Keep passives out of the rotation. Before level 10, show a locked slot and explain when the first spell arrives.

A successful cast charges its cost once. Start the caster’s 15-second global cooldown and the individual spell timer simultaneously. The icon counts down the longer remaining time. No equipment can shorten the global timer. No ally shares it.

Failed casts spend nothing. A cancelled cast after activation retains both timers. Swapping weapons, cycling spells and opening inventory never clear a timer. Basic attacks, defence and potions use separate rules.

### Worked example

|Time|Action|Expected result|
|---|---|---|
|0 s|Dwarf casts War Cry|All dwarf spells locked to 15 s, War Cry to 30 s|
|2 s|Select Earth Stomp|Icon changes and shows 13 s remaining|
|5 s|Ranger casts Barrage|Allowed if the ranger is ready and funded|
|15 s|Dwarf casts Stomp|New dwarf lockout ends at 30 s|
|30 s|Dwarf selects War Cry|Ready if he has 40 Rage|

### Chapter gate

The sewer chapter teaches weapons and defence before the first spell. Target level 10 at the chapter finale. Draft safeguard awards any missing XP to reach 10 on victory. If players reach 10 early, queue the free rank until that victory. Explain the gate in the skill panel.

The hero profiles give draft costs, cooldowns and ranks. Each five-value sequence runs from rank 1 to rank 5. Damage uses the stated weapon or spell base before defence.

## Durgan Ironhand

> A former royal guard recognizes his missing brother’s tools on a merchant’s stall. His trail leads from the city drains to a sealed mine.

### Active skills

|Level|Skill|Rage|Cooldown|Function|
|---|---|---|---|---|
|10|Earth Stomp|25|15 s|Interrupt surrounding enemies|
|15|Whirlwind|35|15 s|Sweep a moving circle|
|20|Leaping Strike|30|15 s|Close distance and strike|
|25|War Cry|40|30 s|Strengthen nearby allies and self|

### Rank progression

Earth Stomp deals 100 / 125 / 150 / 175 / 200% weapon damage. Stun lasts 1 / 1.5 / 2 / 2.5 / 3 seconds. Radius grows through 3 / 3 / 4 / 4 / 5 metres.

Whirlwind deals 80 / 100 / 120 / 140 / 160% weapon damage per second for 3 / 3 / 4 / 4 / 5 seconds. Move slowly, carry the weapon enchantment through the arc and allow early cancellation.

Leaping Strike deals 150 / 200 / 250 / 300 / 350% weapon damage in a 2 / 2 / 2.5 / 2.5 / 3 metre radius. Validate the landing point against locked doors, pits and puzzle boundaries.

War Cry increases party damage by 10 / 15 / 20 / 25 / 30% and reduces damage taken by 5 / 8 / 11 / 14 / 17% for 10 / 10 / 12 / 12 / 15 seconds.

### Passive skills

|Level|Passive|Effect per rank|Rank 5|
|---|---|---|---|
|2|Iron Skin|+3% physical resistance|15%|
|4|Bloodlust|+10% Rage generation|50%|
|6|Executioner|+10% damage below 30% enemy HP|50%|
|8|Unstoppable|+10% stun and knockback resistance|50%|

### Encounter test

Against a boss without minions, earn a Stomp through active blocking and heavy hits. Compare time to first cast with shield and hammer. No companion kills should be necessary.

## Kael Thornwood

> A hunter traces poisoned streams back to smugglers. Their cargo is black crystal, and their route runs below Greyhaven.

### Active skills

|Level|Skill|Stamina|Cooldown|Function|
|---|---|---|---|---|
|10|Piercing Arrow|20|15 s|Strike enemies in a line|
|15|Arrow Barrage|40|20 s|Rain arrows every two seconds|
|20|Blade Dance|30|15 s|Move between melee targets|
|25|Call of the Wild|50|45 s|Summon one grey wolf|

### Rank progression

Piercing Arrow deals 200 / 250 / 300 / 350 / 400% weapon damage and pierces 3 / 4 / 5 / 6 / unlimited targets along the shot path.

Arrow Barrage deals 75 / 90 / 105 / 120 / 135% bow damage per volley. Duration is 6 / 6 / 8 / 8 / 10 seconds. Radius is 3 / 3.5 / 4 / 4.5 / 5 metres. Fire immediately and every two seconds before expiry. A six-second field fires at 0, 2 and 4 seconds. Preserve bow enchantment when switching to the sword.

Blade Dance strikes 3 / 4 / 5 / 6 / 7 times at 80 / 90 / 100 / 110 / 120% sword damage. Test brief protection during the sequence and stop if no target remains.

Call of the Wild lasts 20 / 22 / 25 / 27 / 30 seconds. Wolf HP equals 50 / 60 / 70 / 80 / 100% of Kael’s maximum. Bites deal 50 / 65 / 80 / 95 / 110% weapon damage. The wolf follows, attacks Kael’s target, occasionally lunges and can die. Its kills earn shared XP. No commands or additional summons.

### Passive skills

|Level|Passive|Effect per rank|Rank 5|
|---|---|---|---|
|2|Eagle Eye|+2 percentage points critical chance|10 points|
|4|Second Wind|+10% Stamina recovery|50%|
|6|Deadly Precision|+10% critical damage|50%|
|8|Light Footed|+3% movement speed|15%|

Draft weapon handling draws the required equipped set briefly, then restores the prior weapon. Show a missing-weapon hint before charging a cost.

## Elyndra Vael

> An elven scholar disobeys her elders to investigate a failing seal. Its inscriptions carry the signatures of her ancestors.

### Active skills

|Level|Skill|Mana|Cooldown|Function|
|---|---|---|---|---|
|10|Elemental Orb|20|15 s|Explode on impact|
|15|Elemental Wall|30|15 s|Place a rectangular damage zone|
|20|Elemental Nova|40|20 s|Repel nearby enemies|
|25|Elemental Storm|60|45 s|Sustain a targeted storm|

### Rank progression

Orb deals 200 / 250 / 300 / 350 / 400% spell damage in a radius of 1.5 / 1.75 / 2 / 2.25 / 2.5 metres.

Wall deals 60 / 75 / 90 / 105 / 120% spell damage per second. Width and duration each progress through 5 / 6 / 7 / 8 / 9 metres and seconds respectively. Depth stays 2 metres. Place it 4 metres ahead, perpendicular to aim. Enemies can cross. Tick every 0.5 seconds for half the listed rate.

Nova deals 150 / 200 / 250 / 300 / 350% spell damage in a 3 / 3.5 / 4 / 4.5 / 5 metre radius with outward knockback.

Storm deals 100 / 120 / 140 / 160 / 180% per second in a 4 / 4.5 / 5 / 5.5 / 6 metre radius for 6 / 7 / 8 / 9 / 10 seconds.

### Passive skills

|Level|Passive|Effect per rank|Rank 5|
|---|---|---|---|
|2|Arcane Knowledge|+5% maximum Mana|25%|
|4|Meditation|+10% Mana recovery|50%|
|6|Elemental Mastery|+5% elemental damage|25%|
|8|Spell Efficiency|−5% Mana cost|25%|

### Element rule

Read the equipped staff even while the sword is drawn. An ice staff and fire sword yield ice spells and flaming melee strikes. Unenchanted staves give Arcane. Capture the element at cast time. Draft fallback for an empty staff slot is Arcane.

## Nyssara

> The dark elf rogue failed to kill Aldren. Now her order wants her dead, and the one man who can explain the contract is asking her to trust him.

### The fourth hero

A former assassin of an order that silences witnesses to Vaeloth’s history, Nyssara follows Aldren to Greyhaven. Let her recognize a false inscription early. She suspects the mentor before she understands his motive. In a party without her, leave the same clue in a discarded contract.

### Draft combat loop

Flank an archer, strike with twin daggers and build up to five combo points. Award one per consecutive basic hit, at most once per swing. The next successful active spends all points for a stronger effect. Allow a base cast at zero. Failed casts keep points. Keep the 15-second global cooldown and one selected skill.

Shadow Step slips behind a nearby enemy. Validate a clear landing point and never cross locked geometry. Keep it independent of spell timers. Try a short directional dash when no enemy is present.

|Level|Draft active|Effect|Combo bonus|
|---|---|---|---|
|10|Fan of Knives|Throw blades in a circle|Damage|
|15|Venomous Blades|Coat both weapons in poison|Duration|
|20|Smoke Bomb|Blind nearby enemies|Radius|
|25|Dance of Death|Chain backstabs between enemies|Strike damage|

### Equipment and progression · draft

Start with STR 8, DEX 16, VIT 9, INT 6, END 9 and LCK 12. Strength gives 66 kg capacity. Keep five visible pips. Test Endurance as a longer combo retention window. Resource potions restore half the bar rounded up to three pips, capped at five.

Prefer light armour. Test one through four matching pieces for movement, backstab damage, poison duration and Shadow Step recovery respectively. These replace mage bonuses. Keep all armour wearable. Passive names and effects at levels 2, 4, 6 and 8 remain open.

### Optional discovery

A trapped guild strongbox hides an alternate account of Aldren’s contract. Read the pin marks and release the springs in order. Reset a failed attempt locally. Leave a map marker for other parties. Never require Nyssara for a story lock.

## Rogue visual reference

> At gameplay distance, identify Nyssara by her split oxblood mantle, low stance and unequal blades.

*The PDF edition includes the approved character concept sheet.*

### Costume and silhouette

Ash-violet skin, amber eyes, a brow scar and a silver streak distinguish her portrait. Keep the dark leather fitted, boots flat and steel shoulder guard asymmetrical. The copper clasp, braid and lockpicks should survive a costume change where the armour allows.

### Camera test

Check her beside the mage in low light. The short mantle should open into two tails on a lunge. Keep both blade tips readable against stone and avoid obscuring the hands with poison effects. Test a fourth fitted version of every shared armour set.

## Equipment and carrying weight

> A mage can carry a dwarf’s warhammer back to him. The inventory checks weight on pickup and weapon compatibility on equip.

### Slots and affinity

Equip a helmet, combined chest and pants, gloves, boots, one ring, one amulet and two weapon sets. All heroes can wear light, medium and heavy armour if they meet the requirements. Only the four armour pieces count toward affinity.

Draft cumulative bonuses reward each additional matching piece. Light favours magical defence, medium balances both and heavy favours physical defence. Test movement penalties of 0%, 5% and 10% respectively.

|Pieces|Dwarf · heavy|Ranger · medium|Mage · light|
|---|---|---|---|
|1|+5% armour|+5% speed|+5% maximum Mana|
|2|+10% Rage gain|+10% Stamina recovery|+10% Mana recovery|
|3|+10% max HP|+10% critical damage|+10% spell damage|
|4|10% damage reduction|+10% dodge chance|−10% Mana cost|

### Weight rules

Capacity in kilograms equals 50 + 2 × current Strength. Draft limits in kg are Durgan 82, Kael 70, Elyndra 62 and Nyssara 66. Equipped items, including both sets, gold and quest objects weigh nothing. Stacked potions weigh 0.2 kg each. No slots, spatial grid or backpack upgrades.

|Draft weights|Kilograms|
|---|---|
|One-handed sword / axe / shield|2 / 3 / 5|
|Greatsword / warhammer / bow or staff|5 / 8 / 2|
|Helmet / torso / gloves / boots|1–3 / 4–15 / 1–3 / 1–4|
|Ring / amulet|0.1 / 0.2|

Reject pickups that exceed capacity. Never slow or weaken a full hero. Draft safeguard after losing Strength lets players remain overweight until they sell, equip or drop items. Show the excess and block added weight. Never delete possessions.

Use category lists, weight totals, comparisons, favourites and junk flags. Allow equipment and potion drops with original properties intact. Protect quest objects. Confirm valuable drops. Draft shared town storage connects settlements without weight limits.

## Loot and the shared purse

> Any hero can collect a drop and pass it to another by dropping it on the ground. Only one player can claim a given item.

### Draft loot tables

Percentages below are conditional on an equipment drop. Roll equipment separately from potions and quest items. Tune equipment counts for party size without multiplying every enemy’s drops by player count.

|Rarity|Properties|Normal|Elite|Boss|Mystery|
|---|---|---|---|---|---|
|White · common|Base|65%|20%|0%|10%|
|Green · uncommon|1 bonus|25%|40%|10%|40%|
|Blue · rare|2 bonuses|8%|28%|40%|35%|
|Purple · epic|3 bonuses|1.8%|10%|35%|12%|
|Orange · legendary|4 + unique|0.15%|1.5%|10%|2.5%|
|Gold · set|Fixed + set|0.05%|0.5%|5%|0.5%|

Draft boss rule gives one guaranteed epic-or-better reward per active player, with the table used for extra drops. Mystery purchases use shared in-game gold. Display category and price before purchase, then reveal the result. Ordinary equipment reveals stats immediately.

Weapons favour damage, speed, criticals and life steal. Armour favours HP, resource, defences and recovery. Boots can boost speed. Jewelry draws from both pools. Stack set bonuses at two, three and four pieces with armour affinity. Example legendary hammer creates a shockwave on every third strike.

### Merchants

All gold enters one wallet. Refresh regular equipment stock on party level-up. Stock scales to level. Draft regular sales stop at epic. Any vendor buys unwanted items at 25% of retail and offers buyback.

Blacksmiths and jewellers improve eligible items with gold alone. Test +1, +2 and +3 at 110%, 120% and 130% of original base stats. Keep enchantments and unique effects. No failures. Define an upgradeable base stat for jewelry before enabling its upgrades.

The Alchemist sells unlimited potions. The Mystic resets skills or attributes for 50 × level each, or 80 × level together. Retain base stats and free ranks. The mystery merchant sells unidentified gear by category.

## Potions, death and rescue

> The last standing hero has a choice. Spend two health potions now or find four uninterrupted seconds beside a friend.

### Two consumables

|Potion|Effect|Weight|Shared potion lockout|
|---|---|---|---|
|Health|50% maximum HP|0.2 kg|10 seconds|
|Resource|50% of class resource, see rogue rule|0.2 kg|10 seconds|

There are no tiers. A potion found at level 1 still restores half the corresponding maximum at 50. Use instantly, clamp to maximum and reject use on a full bar. Each hero has one potion timer for both types, separate from spell timers.

Draft pickup sources include enemies, chests and breakable containers. Auto-collect only what fits. Draft shop price is the greater of 25 gold and 5 × party level.

|Source|Health drop|Resource drop|
|---|---|---|
|Normal / elite|5% / 20%|3% / 15%|
|Chest / breakable|35% / 5%|25% / 3%|
|Boss|Guaranteed|Guaranteed|

### Rescue rules

At zero HP in co-op, collapse and retain shared XP. Draft downed state lasts until rescue or wipe. No attacking, self-revival or potion use while down. Show a marker visible through cover.

Manual rescue is free. Hold interact for four continuous seconds. Movement or incoming damage interrupts the channel. Instant rescue consumes exactly two health potions from the rescuer. Draft rule treats this as a separate interaction even during potion cooldown.

Test both revivals at 30% HP with two seconds of protection. If multiple allies attempt rescue together, finish once and only charge the successful instant rescuer.

### Defeat

On solo death or a full wipe, deduct 10% of the shared wallet once. Keep XP, levels and equipment. Respawn at the last checkpoint with full health. Spent potions stay spent. Reset the unfinished boss fight. A teammate rescue never costs gold.

Outside combat, health slowly recovers up to 30% of maximum. Never reduce health above that threshold. Draft test starts after five quiet seconds and restores 2% per second.

## Encounters and difficulty

> Add opponents before adding health. A skeleton that takes three clean hits alone should still take roughly three in a full party.

### Encounter budget

Match enemies to shared level in every act. Draft offsets add one level for elites and minibosses and two for bosses. The hero level cap stays 50. Give each encounter a fixed shared XP budget. A 500 XP room awards 500 once to the campaign at every party size.

|Draft multiplier|Solo|Two heroes|Three heroes|Four heroes|
|---|---|---|---|---|
|Normal count / HP|1 / 1|1.6 / 1.1|2.2 / 1.2|2.8 / 1.3|
|Elite count / HP|1 / 1|1.25 / 1.4|1.5 / 1.8|1.75 / 2.2|
|Elite damage|1|1.05|1.10|1.15|
|Boss HP / damage|1 / 1|1.75 / 1.1|2.5 / 1.2|3.25 / 1.3|

Keep normal hit damage constant across party sizes. Add boss minions selectively. In small rooms, feed reinforcements through doors or graves in waves. On late joins, adjust unspawned groups first. Preserve current boss health percentage if its maximum changes.

### Enemy roles

Mix swarmers, fighters, brutes, archers, casters, healers, summoners, flankers and defenders. Introduce roles alone before combining them. Give heavy attacks visible wind-ups and distinguish dangerous ground from player spells.

Draft champions carry one modifier and elites two. Draw from burning, frost, life steal, armour, haste, delayed death explosion, summoning and regeneration. Avoid combinations that erase a solo hero’s progress. Give each miniboss and boss an authored move set.

### Difficulty presets · draft multipliers

|Setting|HP|Damage|Count|XP|Gold|Rare chance|
|---|---|---|---|---|---|---|
|Easy|0.75|0.65|0.90|1|1|1|
|Normal|1|1|1|1|1|1|
|Hard|1.25|1.50|1.15|1.15|1.25|1.25|
|Nightmare|1.60|2|1.30|1.30|1.50|1.50|

Nightmare requires New Game+. Apply difficulty to the room budget once. Normalize rarity weights after adjustments. Stress-test four-player Nightmare before accepting combined density and HP.

## Four-player balance

> Count active heroes. The wolf never takes a player slot, changes an encounter budget or prevents a party wipe.

### Draft room budgets · relative to solo

Measure the entire encounter. More enemies split its reward pool. Apply each party multiplier once. Keep rarity odds constant across party sizes. Roll fractional counts across rooms.

|Measure|Solo|Duo|Trio|Four|
|---|---|---|---|---|
|Campaign XP|100%|100%|100%|100%|
|Shared gold|100%|160%|220%|280%|
|Equipment and potion quantities|100%|175%|250%|325%|
|Guaranteed story boss items|1|2|3|4|
|Active enemy limit|16|22|28|32|
|Maximum camera distance|100%|115%|130%|145%|

### Crypt playtest · authored example

|Enemy|Solo|Duo|Trio|Four|
|---|---|---|---|---|
|Skeleton warrior|6|10|14|18|
|Archer|2|3|4|5|
|Mage|1|2|2|3|
|Captain|1|1|2|2|
|Total|10|16|22|28|

Treat these counts as a hand-tuned mix. A 500 XP, 100 gold room gives four players 500 campaign XP and 280 shared gold. Stage excess enemies in waves. Keep attack warnings visible when bosses target multiple heroes.

### Four local HUDs · draft

P1 blue at top left, P2 red at top right, P3 green at bottom left and P4 purple at bottom right. Use slot numbers and portraits alongside colour. Anchor each spell icon within its panel. Keep level, health, resource, potions and weapon set visible. Frame only local heroes on each screen.

### Change of party size

On a late join, rebalance remaining enemies without repeating rewards. Test a fourth player joining mid-boss, a 2–2 vote and three rescuers reaching one ally. Check input ownership and readability at maximum zoom. Record frame times during the busiest wave.

## Dungeon design

> The player should remember where a sealed door stood and what clue might open it. Every dungeon needs a reason to double back.

### Layout and persistence

Handcraft the routes, sightlines, keys, puzzles, shrines and boss arenas. Include alternate paths, loops, views into later rooms and shortcuts back to safety. Randomize enemy groups, elite modifiers, ordinary chest locations and incidental contents within approved positions.

On returning to town and re-entering, repopulate regular encounters and ordinary loot. Preserve solved puzzles, quest state, shortcuts and defeated story bosses. Draft exception preserves a run during a portal shopping trip. Reserve reliable access to any uncollected mandatory key.

### Puzzle rules

Use elaborate riddles, symbols, timed mechanisms and linked sequences. The main route works identically with any one hero and any party size. Never require simultaneous players. Provide a clue, clear feedback after each valid action and a local reset for mistakes.

Optional rooms may need a specialist. Record the required class on the map, permit a later visit after switching in town and keep special rewards claimed once per campaign. No puzzle should depend on random loot or spending a spell cooldown.

|Hero|Optional trial|Reliable access|
|---|---|---|
|Dwarf|Aim a shield beam at crystals in order|Loan a polished shield|
|Ranger|Shoot marked ropes above a ravine|Supply a practice bow|
|Mage|Charge elemental altars in riddle order|Provide temporary conduits|
|Rogue|Disarm a trapped lock by reading pins|Built-in lockpicks|

### Secrets and danger

Mix freely opened, keyed and puzzle-locked chests. Hide routes behind switches, waterfalls, bookshelves and designated cracked walls. Standard breakables are barrels, crates and pots. Script special mechanisms individually.

Use spikes, swinging blades, pressure plates, flame jets, poison gas and electrical barriers. Fire ignites oil or detonates gas. Lightning spreads through water. Ice freezes water or briefly stops a jet. Fire melts ice. Arrows trigger explosive barrels and suspended objects.

Draft safety rule gives hazards a warning before activation. Test whether allies can be harmed indirectly. Prevent chained explosions from crossing locked doors or breaking puzzle progression.

## First dungeon · Greyhaven

> Draft playable route. A dark waterline on the city’s flood gauge matches a stripe of black crystal beneath the market.

### A route with a return journey

01   The cellar. Enter from a cooper’s shop. Break pots, learn attack and defence against rats and see an ornate chest behind iron bars. A locked service gate overlooks the exit. Activate the shrine.

02   The sluice. A junction lets the party tackle the pump gallery or the smugglers’ store first. The central wheel controls three gates. Water pours across the lower path whenever a gate opens.

03   The pump gallery. A mural shows a fish below a boat and a lantern above it. A maintenance note says the flood swallowed the harbour from the bottom up. Copy the clue into the journal.

04   The smugglers’ store. Fight a shield bearer and two archers. Shoot an oil barrel or lure the guard onto a plate. Find a brass crank and a key for a reinforced chest. The key is optional.

05   Return to the sluice. Fit the crank. Turn the gates in fish, boat, lantern order. Each correct gate lowers water and lights its carved symbol. A wrong choice refills the sluice and resets only the sequence. A bypass ladder keeps everyone safe.

06   The aqueduct. The drained channel reaches the barred chest from behind. Open the service gate to the shrine. One wall bears a crystal socket that redirects morning light into a side chapel.

07   The sanctuary. At the chapter finale, confront the Gatekeeper. A victory reveals the damaged seal. Aldren offers to interpret it. The first prototype ends at the gate before this fight.

### Optional chapel · first class puzzle

With the dwarf, use the shield and right stick to hit receptors in the mural’s order. Each holds its charge. Success opens a permanent door. Without the dwarf, mark the chapel and continue. Place the loan shield on a rack beside the beam.

### What this room proves

A solo mage can leave without the chapel. A returning dwarf can solve it without repeating the sluice. Three friends can join from the same couch or online without changing the answer. Random props never hide a symbol or obstruct the beam.

## The five seals

> Vaeloth taught mortals forbidden knowledge. The other gods broke his civilization, erased his name and buried him beneath Tharnivel. The prison is failing.

### Story commitments

The four heroes arrive independently. Durgan seeks his missing brother, Kael traces a poisoned forest, Elyndra investigates a weakening seal and Nyssara hunts the truth behind a failed assassination. Their discoveries lead to the same black crystals. Begin with ordinary medieval life and let the horror appear through changes in familiar people and places.

Vaeloth still loves mortals. Centuries of isolation have made vengeance almost irresistible. Their magical mentor betrays the party. Brokk becomes a corrupted boss. The campaign has one definitive ending. The following act names, events and final scene are a draft.

### Campaign outline

I   Silence · Greyhaven. Missing patrols lead through sewers into a buried sanctuary. The Gatekeeper, a former guard captain, charges, slams and draws power from crystals. Archmage Aldren calls the anchors a corruption to be cleansed.

II   Iron · Ironspine Mountains. Abandoned journals trace the expedition’s decline. Brokk recognizes Durgan before the crystals take control. Dodge fractures and falling rock, then break the growths healing him. A later quest can restore his hammer.

III   Souls · Hollow Marches. The Hollow Priest raises soldiers in a necropolis. Funeral records expose the destruction of an entire civilization. The Unbound cult’s accusations against the temples prove partly true.

IV   Memory · Silverwilds. Elyndra reads her ancestors’ record of the prison. Destroying the crystals has weakened it. Aldren admits he used the heroes to free Vaeloth. Confront him as the fourth seal fails.

V   Eternity · Ashen Depths. At the final seal, Vaeloth alternates between protecting mortals and attacking the gods through them. The heroes defeat him. In a lucid final act, he releases his remaining power. The heroes publish the history the gods suppressed.

### Continuity

Let solo players discover missing heroes’ evidence through journals or scenes in town. Brokk’s fight, the inscriptions and every required conversation must work even when their associated hero is absent.

## Quests and campaign saves

> An old quest remains available after the city changes. A player arriving late can open the same journal and see what the party knows.

### Conversations and quests

Use a main story and authored side quests. Show search areas on the map. Give NPCs optional lore branches, written dialogue and occasional voice lines. Offer XP, gold, equipment and exclusive rewards. Avoid missable quests by transferring unfinished objectives to a surviving contact when the story changes.

Everyone sees conversations. Vote on important decisions. Let local outcomes affect who helps, which reward appears or how an NPC responds while preserving the single ending. Draft voting gives each active player one vote, ends after 20 seconds or all votes, and lets the host break ties, including a 2–2 split. Test a host abstention.

### Save ownership

The host owns unlimited campaign slots, with manual shrine saves and automatic checkpoint saves. Keep manual and automatic recovery points separate. Save four hero records independently of player slots and controllers. When loading a three-hero save, add Nyssara once with earned points at campaign level. Preserve existing builds and wallet.

|Scope|Save these fields|
|---|---|
|Campaign|Level, XP, gold, difficulty, chapter, roster, storage|
|World|Quests, votes resolved, doors, puzzle flags, boss defeats|
|Discovery|Shrines, map notes, special chest claims, shortcuts|
|Hero|Gear, sets, inventory, stats, skills, health, resource, selection|
|Run · draft|Dungeon seed, ordinary loot claims, remaining timers|

### Switching and persistence

Change heroes in town. Never allow duplicate heroes. An inactive hero inherits level and earned points, retaining previous investments. At level 20 a fresh hero has 57 attribute points, 10 earned skill points and the free active if unlocked. Draft starter equipment should prevent gear starvation without creating resale exploits.

Save each shared reward and its claim flag together. Write a versioned snapshot, verify it, then replace the active save with a backup available. Restore cooldowns as remaining durations. Test recovery after an interrupted save and a late join during a pickup.

## Playing together

> One host, one campaign, up to four distinct heroes. Two friends on one couch can join two friends on another.

### Supported configurations

Solo, two to four local players, private online parties and mixed local plus online groups share the same progression rules. Support four controllers or keyboard and mouse plus three controllers. Permit joins and departures during play. No public matchmaking.

A joining player claims a free hero with existing equipment and allocations. On departure, preserve the hero and release the slot. Draft spawn rule uses the closest safe floor beside the party. Reconnecting players may reclaim their hero if free. Leaving must never revive a downed hero or reset a boss.

### Screen and camera

Draft camera faces diagonally across the map at 45° with about 50° downward pitch. Lock rotation. Track the local group smoothly, pull back when they separate, cap the distance and fade blocking walls or roofs. Frame major attacks in advance. Remote screens follow their own local players.

Every player gets an independent inventory panel. Gameplay continues while inspecting equipment or shopping. Keep HP, resource, selected spell, both potion counts and weapon set visible. Opening a menu consumes only its owner’s input.

### Draft implementation for Godot

Assign one local input device to each player slot. Map device, network peer and hero separately. Send intended actions to a host simulation that validates hits, spell readiness and shared transactions. Reuse the same action interface for solo play.

Serialize purchases against one shared balance. If two players spend the last 100 gold at once, exactly one purchase can succeed. Use stable IDs for pickups, rescues, boss rewards and votes. Late joiners receive current state before they can issue actions.

### Decisions still needed

Choose private invitation and network transport services after a two-machine connection test. Define what happens when the host quits, how an absent voter is handled and whether remote players may enter different areas. A shared save alone does not solve those cases.

## Visual and sound direction

> At gameplay distance, the silhouette tells you who is fighting. The weapon’s movement and elemental effect tell you what they can do.

### Grounded anatomy

Build four fitted armour versions with matching materials. Preserve weapon grip, hand spacing, stance and reach. Draft heights are 140 cm for Durgan, 182 cm for Kael and 175 cm for Elyndra. Test a 115 cm dwarf hammer, a 140 cm ranger greatsword and a 180 cm mage staff. Adjust each grip and shaft independently.

Plant feet on heavy blows, show hips and shoulders driving a swing, animate bowstring draw and keep a shield between the body and incoming damage. Check two-handed grips during movement and at contact. Look for clipping on the back and belt.

### Enchantment language

|Element|Visible behaviour|Spell storm|
|---|---|---|
|Fire|Flames rise off steel, curved trails, impact sparks|Meteors|
|Ice|Crystalline edges, cold mist, shards, slow|Blizzard|
|Lightning|Moving arcs, short flashes and stun cues|Thunderstorm|
|Poison|Droplets, vapour and lingering damage|Acid rain|
|Arcane|Runes and swirling energy, direct damage|Arcane bursts|

A red tint alone fails the fire test. Keep flame shapes on low. Scale sparks, distortion and nearby light with quality. Let sheathed steel cool to embers. Use sound to separate burning, crackling ice and electrical discharge. Give offscreen danger a clear cue.

### Performance targets · unverified

Target attractive 1080p play on established hardware. Test 30 FPS on a GTX 1050 Ti or RX 570 class system with 8 GB RAM and 60 FPS on GTX 1660 Super or RX 5600 XT class hardware with 16 GB. These are goals. The development PC has not been measured.

Bake static light, instance repeated scenery and cap shadow-casting lights. Reduce fog, reflections, vegetation, particles and shadows before sacrificing gameplay cues. Profile the worst four-player wave with a wolf, active elemental zones and environmental hazards. Record frame times, memory and hardware before publishing requirements.

## Beyond the ending

> At level 50, improvement comes from equipment, skill choices, teamwork and execution. There is no second XP ladder.

### New Game+

After the ending, offer a campaign restart with levels, attribute choices, learned skills, equipment, upgrades and shared gold intact. Nightmare is exclusive to New Game+. Preserve ordinary inventory and storage in the draft transfer. Reset quests, plot keys, shrine activation, seal progress, defeated bosses and special chest claims for the new run.

Draft safeguard creates a new slot and preserves the completed campaign. A returning hero keeps learned spells through the sewer chapter. Completing it again must never grant a second free rank.

### The Abyss · endless dungeon

Assemble authored rooms into a changing route. Increase enemy challenge and equipment rewards by floor. Offer a miniboss and safe return every five floors, replacing the miniboss with a dedicated boss every tenth. Track the highest floor reached.

|Draft rotation|Primary pressure|
|---|---|
|1–10 · Crypts|Interrupt summoners before bodies rise|
|11–20 · Mines|Control chokepoints and avoid falling stone|
|21–30 · Temples|Read elemental hazards and caster tells|
|31–40 · Ice caverns|Manage movement on frozen ground|
|41–50 · Fortresses|Break armour while watching the arena|
|51 onward|Mix earlier environments and modifiers|

### The Gauntlet · survival arena

Fight increasingly difficult waves. Draft cadence gives 15 seconds of preparation, potion drops, a chest every five waves, champions on wave five and bosses on tens. Test two compatible bosses at wave 20. Track solo, duo, trio and four-player records separately.

### Reward boundaries

Unlock both modes after the ending in the draft. Use distinct challenge bosses to protect the single defeat of each campaign boss per run. At 50, stop XP without converting it to gold or permanent bonuses. Cap simultaneous attackers and use reinforcements before increasing density again.

## First playable build

> The first milestone is a short trip through the Greyhaven sluice. Prove the combat rhythm, the puzzle and the return route before producing five acts.

### Build order · proposed for Codex

01   Foundation. Use Godot 4 Standard and GDScript, Forward+ with a Compatibility fallback. Record the engine version and target PC. Separate hero, item, skill and encounter definitions from runtime state. Expose global cooldown, damage, weight and party scaling as data.

02   Solo room. Block out the cellar and junction with simple geometry. Implement one local hero, fixed camera, directional aim, three-hit combo, block, one enemy and readable hit reactions. Add the other three heroes and their defences before testing class independence.

03   Return route. Build the two branches, sluice puzzle, optional beam, one chest, switchable roster, shrine and shortcut. Reload after opening the gate. Use a separate level-10 test save for spells so early story pacing remains intact.

04   Local co-op. Add a second controller, then three and four players. Exercise independent inventories, group camera limits, drops and both rescues. Profile the largest room. Give the fire weapon a visible low-setting flame.

05   Online trial. Run the same room with two local and two remote players. Exercise simultaneous purchases and late joins before expanding content. Record host and client results separately.

### Acceptance checks

|Test|Pass condition|
|---|---|
|Solo completion|Each hero exits alone. Optional chapel can wait.|
|Spell timing|Cycle at 2 s, reject at 14.99 s, allow at 15 s if ready.|
|Trade|Mage drops a hammer. Dwarf gets one intact copy.|
|Wipe|Four down together with 1,000 gold leave exactly 900.|
|Rescue|Interrupt free rescue at 3.9 s. Instant costs two once.|
|Reset|Ordinary groups return. Solved gate and boss state persist.|

### Open before production

Confirm target PC and engine version, final names, damage baselines, XP curve, hazard friendly fire, portal rules, cooldowns after death and online session handling. Revisit these after testing. No benchmark or playable build is claimed in this edition.
