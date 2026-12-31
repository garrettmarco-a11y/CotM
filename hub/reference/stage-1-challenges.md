# Stage 1 challenges

Generated from `challenges.json`, which is the data the game should load. The two must agree.

The first three are Garrett's own examples from the proposal, with their text trimmed and their numbers rescaled. The other nine are Claude's, approved by Garrett 2026-12-30. Garrett can rewrite any text freely; the ids in `code style` should stay the same.

- An **event** arrives and must be answered or declined that season. Answering costs 1 action.
- An **opportunity** stays for three seasons. Taking it costs 1 action.
- "Evidence" without a name is about the rival with the lowest Regard for you.

## The Restrictions in Ithgar

`ithgar_restrictions`, opportunity, Ithgar. By Garrett. Costs 3 Influence whichever way you try.

> Ithgari officials might be brought to lessen the restrictions on sorcery in their territory, despite heavy protests from religious zealots.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Meet an eager noble in Solei | Foresight 2 | nothing | Influence +3 there. *He wants to profit from the Magi's support, and will help draft measures to assist your goals.* | nothing. *He wants too much and gives too little. You've wasted your time and resources.* |
| Bend a church official's mind | Magery 3 | 1 Allies, 1 Æther | +1 Allies, Influence +4 there. *As soon as you are sure of your privacy, you unleash a powerful spell that bends his mind to your will.* | -1 Resources, +1 Scrutiny. *He knows you tried to cast a spell on him. You have little choice but to have the official taken care of. A knife in the night will do.* |
| Seek an audience with the King | Charisma 5, up to 5 Allies | nothing | +1 Allies, +1 Resources, +2 Prestige, Influence +6 there. *You use your allies at court to pressure him into agreeing to your terms. They benefit everyone, of course.* | -1 Prestige, -1 Allies, Influence -4 there. *The High Priest whispers into the king's ear for every point you make. You barely escape with your life.* |

## Master and Apprentice

`master_and_apprentice`, event, your own Order. By Garrett.

> A famed Master in your Order has an opening for a new apprentice. She's been busy with her responsibilities and hopes you might have a suggestion for a good match.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Find someone they will all like | Charisma 2 | nothing | +1 Allies, +1 Apprenti. *A good match is made. You've accounted for the Master's other pupils, and even they are happy.* | nothing. *The Master shrugs when you deliver the bad news, and decides it's best to choose for herself.* |
| Place someone who will owe you | Foresight 3 | nothing | +1 Allies, +1 Apprenti, +2 Prestige. *A match is found, though it is in your favor more than either the Master's or the Apprentice's.* | -1 Apprenti, -1 Prestige. *The two of them bicker and fight, causing a scandal that leads to the Apprentice's expulsion.* |

## The Device in Ordo Ars

`device_of_ars`, opportunity, Ordo Ars. By Garrett. Costs 2 Influence whichever way you try.

> Ordo Ars has crafted some new device, and it has been funneling resources away from your own projects.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Ask the right Journeyman, and keep quiet | Charisma 3 | 1 Allies | Influence +2 there, +1 Æther every season from now on. *It captures the excess æther used when casting spells. The diversion of funds was not exactly legal. You keep one, and say nothing.* | -1 Prestige. *You are left with only their disdain that you'd poke your nose into their business.* |
| Ask the right Journeyman, then expose them | Charisma 3 | 1 Allies | Influence +2 there, +2 Resources, +1 Prestige. *The Council thanks you. The Journeyman is gone by evening.* | -1 Prestige. *You are left with only their disdain that you'd poke your nose into their business.* |
| Strong-arm an outside supplier | Potence 2 | nothing | +3 Æther. *You get your hands on a prototype, but make no headway into their Order.* | +2 Scrutiny. *Your physical assault of a neutral supplier has been brought to the attention of the Council.* |

## The Sealed Granary

`sealed_granary`, event, Kem. By Claude.

> A granary under Nilarian has begun to hum, and nobody who works there can remember yesterday. The city wants it open before the bread runs out.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Unpick whatever is in the walls | Magery 2 | 1 Æther | +1 Prestige, Influence +2 there. *It was a small thing, very old, and glad to stop. The bakers cheer you without quite knowing why.* | +1 Scrutiny. *You forget why you came. The city remembers for you, in writing.* |
| Carry the grain out yourselves, quickly | Potence 2 | nothing | +1 Resources, Influence +1 there. *Forty people go in on ropes. Forty come out, asking what day it is.* | -1 Apprenti. *Thirty-nine come out. The last was one of yours, and seems quite happy where they are.* |

## The Unpaid Legion

`legions_unpaid`, opportunity, Roth. By Claude. Costs 2 Influence whichever way you try.

> A legion on Roth's border has gone two years without pay. Its general would like a friend, and is not particular about which kind.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Pay the arrears | none | 2 Resources | Influence +4 there. *Three thousand soldiers learn the name of your Order. They spell it badly on the banners.* |  |
| Win over the officers | Charisma 3 | nothing | Influence +4 there, +1 Allies. *You drink what they drink and lose at dice. By morning the general is asking your advice.* | -1 Prestige. *You lose at dice. That is all that happens, and everyone hears of it.* |
| Break the general in front of them | Potence 3 | nothing | Influence +5 there, +1 Scrutiny. *It takes less time than you expected. The second in command salutes before you have your breath back.* | -1 Allies, +1 Scrutiny. *The general is better at this than you are. The Council receives a letter about it.* |

## What the Koinon Knows

`koinon_price`, opportunity, the Koinon. By Claude. Costs 1 Influence whichever way you try.

> A broker of the Koinon lays three sealed letters on your table. One is about a colleague of yours. She will not say which.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Buy all three | none | 2 Resources | Influence +2 there, +1 Evidence. *Two are laundry lists. The third is worth the price of the other two.* |  |
| Read her face instead | Foresight 2 | nothing | +1 Evidence, Influence +1 there. *Her eyes stay off the middle one. You thank her, and take the middle one.* | -1 Resources. *Laundry. You have paid for laundry.* |

## A Contract with Your Name

`ocelot_contract`, event, the Obsidian Ocelots. By Claude.

> One of the Obsidian Ocelots is sitting in your study. The contract is for you. They have come to ask, as a courtesy, whether you would like to buy it.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Buy it | none | 2 Resources | Influence +2 there. *They leave a receipt. It is rather beautiful.* |  |
| Decline, and lock the door behind them | Potence 3 | nothing | Influence +3 there, +1 Prestige. *You return the body with a note. The guild sends back a wreath, and an offer of friendship.* | -1 Allies, -1 Apprenti. *They were not alone, and it was not you they had come for.* |
| Ask who paid | Charisma 3 | nothing | +1 Evidence. *They cannot say, naturally. They can admire the handwriting, and tell you whose it resembles.* | -1 Prestige. *They look disappointed in you. It gets about.* |

## The Second Ledger

`alisei_ledger`, opportunity, i Alisei. By Claude. Costs 1 Influence whichever way you try.

> A clerk of i Alisei offers you the other set of books. The merchants would pay to have them back, and so would everyone the merchants have cheated.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Return the ledger, and name your price | Charisma 2 | nothing | +2 Resources, Influence +2 there. *They are so grateful that they hold the door for you, with four guards.* | -1 Resources. *They already have a third ledger, and you are in it.* |
| Find what they have been hiding | Foresight 3 | nothing | Influence +4 there, +1 Resources. *Every ship that never sank is listed. You need only mention one of them at dinner.* | nothing. *The numbers add up perfectly. You are left with a headache and great respect for the clerk.* |

## A Child from Lothren

`child_from_lothren`, event, Ordo Aedilis. By Claude.

> The ship from Lothren brings one child this season. The letter with her says only that the barn burned three times.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Teach her yourself | Magery 2 | nothing | +1 Apprenti, Influence +1 there. *By the end of the week only the curtains are burning.* | -1 Æther, +1 Scrutiny. *The east stair can be rebuilt. She has stopped speaking to you.* |
| Find out what she is afraid of | Charisma 2 | nothing | +1 Apprenti, +1 Prestige. *It was never the barn. You tell nobody, and she knows that you told nobody.* | nothing. *She answers every question politely. Ordo Aedilis finds her another teacher.* |

## Dinner with a Colleague

`colleague_dines`, event, your own Order; Regard and Evidence apply to the rival who likes you least. By Claude.

> The rival who likes you least has invited you to dinner. There are only two chairs.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Be good company | Charisma 2 | nothing | +2 Regard. *You find you both hated the same teacher. It is a start.* | -1 Regard. *You praise the wine. It was a test, and you were not meant to drink it.* |
| Watch what they avoid saying | Foresight 2 | nothing | +1 Evidence. *They speak freely about everything except one thing, all evening.* | -1 Regard. *They notice you noticing.* |

## The Vault Beneath Vendex

`vault_of_vendex`, opportunity, Ordo Vendex. By Claude. Costs 2 Influence whichever way you try.

> Ordo Vendex is moving what it keeps in the lower vault. For one night there will be carts, and a great many people looking the other way.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Offer to help guard it | Potence 2 | nothing | Influence +3 there, +1 Prestige. *Something in the third cart knocks from the inside. You knock back. Vendex is impressed.* | -1 Resources. *A wheel breaks, and you are the one who was leaning on it.* |
| Read the labels as they pass | Foresight 3 | nothing | +2 Æther, Influence +2 there. *Most of them say Do Not. One says Do Not Again.* | +1 Scrutiny. *You are asked what you are writing down.* |
| Take one small thing | Magery 3 | 1 Æther | +5 Æther, +1 Scrutiny. *It fits in your sleeve. It would like to be in your sleeve.* | +2 Scrutiny. *It did not want to leave. It said so, loudly.* |

## What Was Mended

`reality_snaps_back`, event, your own Order. By Claude.

> A man your Order cured last winter has come back. He is still cured. He has been cured of a number of other things since, and would like it to stop.

| Approach | Roll | Extra cost | Success | Failure |
|---|---|---|---|---|
| Undo it | Magery 3 | 1 Æther | +2 Prestige. *He leaves with a cough, and thanks you for it.* | +1 Scrutiny, -1 Æther. *Now you have never been ill either.* |
| Keep him comfortable, and out of sight | none | 1 Resources | -1 Scrutiny. *He has a room with a view. He asks each morning whether it is the same view.* |  |
| Study him | Foresight 2 | nothing | +2 Æther. *You fill two books. He is very patient about it.* | -1 Prestige. *The Healers' wing files a complaint. So does he.* |
