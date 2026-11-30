# HULDRA
*Full game script. Formerly "The Abyss". The huldra: a forest woman from Scandinavian folklore, beautiful from the front and hollow like a rotten tree from behind. She takes on the face of whoever you lost, and a man she claims lives with her forever.*

## Cast
| Old name | New name | Who |
|---|---|---|
| PROTAG | **EZRA** | The player. Six months since his wife died. Drinks. |
| FRIEND | **WADE** | Old friend, now distant. Married, one daughter. Talks too much. |
| Olive (dead wife) | **JUNE** | Ezra's wife. Died on a night road. |
| Diane (Wade's daughter) | **MAISIE** | Wade's daughter. Never seen. |
| ??? | **???** | Unchanged. Never named. |

## Engine tags (for `DialogueSystem.gd`)
- `[shake]`: jittering text. `[wavy]`: sine-wave text. `[whisper]`: low volume, slow typewriter.
- **??? lines** are never in the letterbox. They are huge plain white text that SMASHES onto the centre of the screen for about 1.5 seconds, then cuts. No beep.
- **JUNE / THE HOLLOW WOMAN** gets a soft low tone, like a sine beep pitched down an octave, and is always `[wavy]`.
- **GREEN BAR** = the timed bar minigame. Stop the cursor in the green zone 3 times in a row. A miss resets the count.
- `TASK:` = text at the top of the screen.

---

# SCENE 1: THE ROAD

> Note: in this scene, every ??? line is huge plain text that smashes onto the screen. It is not dialogue.

**EXT. DARK HIGHWAY â€“ NIGHT â€“ LIGHT RAIN**

Black screen. A phone rings somewhere close. Three rings, the last one cut short. It dies out. Nobody answers.
Then the sound of drizzle. We blur into...

**INT. AN OLD CAR ON THE HIGHWAY â€“ NIGHT â€“ LIGHT RAIN**

We are in the front passenger seat. We can look around. A man is driving beside us.

**WADE**
Good... You're awake.

**EZRA**
Where am I? What time is it?

**WADE**
My old car. My wife's using the new one.

**WADE**
It's about 2 am, I think...

**WADE**
Your mother asked me to get you...

**WADE**
She said you weren't answering her calls anymore, and she was... worried.

**EZRA**
I can't remember what happened.

**EZRA**
Where are we going?

**WADE**
Don't you recognise the road?

**WADE**
We're going to your mom's house. She asked you to stay there for the night.

> You can now look around the car. It is old. There is some food in the back and a bag with your things in it, clothes and a few tools. That's all.

**EZRA**
Why is my stuff here?

**WADE**
Oh... uh, your mom asked me to pack some of your things.
Just for a few days. Not a big deal.

**EZRA**
"Not a big deal."

**WADE**
Uh, wasn't there supposed to be a turn here?
Maybe later?

**WADE**
It's been a while since I drove out this way.

**WADE**
When was the last time you talked to your mother?
She seemed really worried, you know.

**EZRA**
A month... maybe.

**WADE**
Ezra, I'm sorry about what happened to June.
I really am. But you can't shut yourself away for six months.

**EZRA** `[shake]`
I'm fine.

**EZRA**
Ok. I just needed some time. I'll be alright.

**WADE**
Yeah, yeah, of course.

**WADE**
It's getting really late.
I have to get home too. I can't stay long. Maisie's got school tomorrow.

**EZRA**
Hmm.

> A short pause.
> **TASK: Grab a cigarette.**
> The player reaches into the back seat, takes the bag, finds the cigarette box and the lighter, and lights one.
> The rain keeps falling. A thin fog creeps over the road.

**WADE**
The weather's getting worse...

**EZRA**
Why did my mom call you?

**WADE**
I don't know. She'd been calling me for a few days...

> A short ringing in your ear.

**???** `[shake]`
THEN WHY NOW...

**EZRA**
So why'd you come now?

**WADE**
I just felt like you weren't doing well, so I rushed over to help.

> Another short pause.

**WADE**
Ezra, if you ever feel uneasy, you can reach out to your mom.
Or people at work.
I'm sure they'd be glad to help out, you know?

> The ringing comes back.

**???** `[shake]`
WADE HAS A HABIT OF RUNNING HIS MOUTH...

> A short pause. The ringing fades.

**EZRA**
You talk a lot, Wade...

**WADE**
What did you say?

**EZRA** `[shake]`
I said you can't shut the fuck up.

**WADE**
Are you still drunk?
What the hell is wrong with you?

> The ringing starts again, louder.

**EZRA** `[shake]`
Oh god, my head hurts. I want to go back.

**WADE**
Look, man, I just want to drop you off and go home.
I don't know why your mother kept insisting I talk to you and check you're alright.

**???**
HE THINKS YOU'RE A FUCKING BURDEN.

> You start breathing heavily. The ringing goes on.

**EZRA** `[shake]`
Sure, sure, but turn the car around now.
I have to go back home.

**WADE**
Turn the car around?
What does that achieve?
Your mother will just keep calling me all over again.

**WADE**
Your mother still thinks we're close.

> The ringing keeps getting louder.

**???**
THERE'S NO POINT TO THIS.

> A short pause.
> One button appears: **[ GRAB THE WHEEL ]**. It is the only option. The game does not continue until it is pressed.

*You grabbed the wheel.*

**WADE** `[shake]`
EZRA! WHAT THE FUCK ARE YOU DOING?

> Cut to black. Tyres screech. The car hits a tree.

---

# SCENE 2: THE FOREST

**INT. CRASHED CAR â€“ UNCLEAR TIME**

We wake up in the car. It has crashed into a tree. Wade is gone. You are alone. The fog is so thick you can barely see.

> **TASK: Get out of the car.**
> Grab the bag. Select the door. **GREEN BAR x3** to force it open.

**EXT. AN ENDLESS FOREST â€“ UNCLEAR TIME OF DAY â€“ FOG, RAIN**
*(This makes no sense. The road is nowhere to be seen. It is not quite dark and not quite day.)*

**EZRA** *(internal)*
This doesn't make sense.
I need to find Wade.

> **TASK: Find Wade.**
> The only clue is a trail of tiny blood drops. Follow it until you find Wade.

> You find Wade. His left hand is bleeding, wrapped in clothes used as bandages, soaked red. The music spikes.

**WADE** `[shake]`
OH GOD, EZRA, LEAVE ME ALONE.

**WADE** `[shake]`
YOU'RE A FUCKING PSYCHO.

**EZRA**
Calm down, Wade.

**WADE** `[shake]`
CALM DOWN? DO YOU SEE WHERE YOU GOT US?
IT DOESN'T EVEN MAKE SENSE.

**WADE**
WE WERE RIGHT NEXT TO THE ROAD, AND NOW WE'RE SOMEWHERE ELSE...

**EZRA**
Yes, it doesn't make sense. So we need to find a way out of this hell.

> Wade calms down a little. So does the music.

**WADE**
I don't trust you.
You'll go ballistic again.

**EZRA**
Wade, I'm fine. I just asked you to turn the car around...

**EZRA**
I wasn't feeling well. I was tired, and I think I'd had too much to drink...

**EZRA**
But I'm better now.
How's your hand, Wade?

**WADE**
It's... bleeding, but it's nothing big.

**WADE**
I didn't have any bandages, so I used some of your clothes.

**EZRA**
What about the car? Our phones?

**WADE**
Neither works anymore...

**EZRA**
We're both exhausted...

**EZRA**
We need something to eat.

**WADE**
There was some food in the car.

**EZRA**
Let's go back to the car.

> **TASK: Get back to the car.**
> About 2 minutes of wandering. After roughly 20 seconds, a whisper in the right ear, nothing you can make out. 10 seconds later, the left ear. Then both. The whispers get louder, the screen blurs and darkens, the ringing rises. You clearly see a woman's figure in front of you, and then...

**SMASH CUT TO:**

**EXT. FOREST, NEAR THE CAR â€“ LIGHT RAIN**

> The task is the same. The car is in front of you and Wade is beside it. Walk up and talk to him.

**WADE**
You're finally here...

**WADE**
I found two cans of beans...

**WADE**
I've already eaten mine.
I have a can opener.
Here, take this one and open it.

> **[ TAKE THE CAN ]**
> Minigame: draw a circle around the lid to cut it open. The label reads **BEN'S BEANS**.
> You eat the beans.

**EZRA**
Ben's Beans...

**EZRA**
"Brown Beans, Best Bought, Beautiful."

**WADE**
Hah, you still remember the tagline?

**EZRA**
They used to play it all the time on TV.

**WADE**
Yeah, I remember it too.

**WADE**
Listen, Ezra, I probably shouldn't have said all that... in the car, I mean...

**EZRA**
Hmm... It's alright.

**EZRA**
We just need to focus on...

**WADE**
I don't see the road anywhere...

**WADE**
We've been out here a few hours, I think.
It should be sunrise by now, but it doesn't feel like it.

**WADE**
We need to find somewhere to stay.
I haven't slept enough, and the rain doesn't look like it's stopping.
If anything, it's going to get worse.

**EZRA**
How do we find anywhere in the middle of this forest?

**WADE**
I'm not sure...

**WADE**
But I've heard of people who had houses out here.

**WADE**
My gran had a name for this stretch of woods, you know. The huldra's wood.

**WADE**
She said a woman lives in here. She looks like whoever you lost.

**WADE**
Beautiful from the front. Hollow from behind, like a dead tree.

**WADE**
If she takes you, you live with her. Forever.

**EZRA**
Your gran told you that?

**WADE**
She told me a lot of things. She also thought the TV was listening to her.

**EZRA**
I doubt that... but we don't have much choice.

> **TASK: Find a place to stay.**
> Explore the other side of the forest. Wade follows. After about 2 minutes, an old wooden house loads in. Step in front of it to continue.

**WADE**
Hey! Looks like we can stay here a while, until the rain stops.

**EZRA**
You think anyone's home?

**WADE**
I doubt it.
It looks worn down.

> Open the door. It is stiff and takes a few tries. The house is very old, two storeys, a classic haunted cabin.

**INT. THE OLD CABIN â€“ LIVING ROOM â€“ DARK**

**WADE**
This is surprisingly nice, but I can't see a thing.

**EZRA**
I have my lighter...
Does that help?

**WADE**
It won't be bright enough.
See those lamps?

**WADE**
Looks like they burn gasoline.

**WADE**
Houses like this usually have a shed out back where they keep it.

**WADE**
Can you look for the shed behind the house?

> **TASK: Search for gasoline.**
> Walk through the house and out the back door into the woods. A small shed, no bigger than a tiny cabin. Inside: a hammer, a screwdriver, other tools, and **a sledgehammer** hanging on the wall. You cannot interact with them. You can only pick up the gasoline cans on the floor.

**INT. GASOLINE SHED**

**EZRA**
One can should be enough for now.

> Pick up the gasoline and head back. The rain gets noticeably heavier. Enter through the back door and return to Wade.

**INT. THE OLD CABIN â€“ LIVING ROOM**

**WADE**
Hey! You found the gasoline, right?

**WADE**
You can light all the lamps now with your lighter.

> Light the house one floor at a time. Ground floor: 4 lamps in the living room, a few in the kitchen.
> If the player climbs the stairs before the ground floor is fully lit:

**EZRA**
I'd better light this floor up first...

> Once the ground floor is lit:

**WADE**
Now we can see what's up there.

> Upstairs, turn right. Light the corridor, then each of the 2 bedrooms. Each is set up for one person. Dusty but clean enough. The 3rd room is a bathroom and doesn't matter.
> Once every upstairs lamp is lit:

**WADE**
I'll take this room, I guess.

**WADE**
I think I'm done for now.
Better to sleep through the rain.

**EZRA**
It's not looking good...

**EZRA**
The clouds are getting darker.

> Wade drops into bed and falls asleep. You do the same. Go to the other room and lie down to the sound of heavy rain. The screen fades to black...

---

# SCENE 3: THE DREAM

**INT. EZRA'S ROOM â€“ NIGHT â€“ NO RAIN?**

> Silence. No rain at all. That is wrong.
> A sound from below.

**EZRA**
What the hell is that?

> You get up in a dreamlike state. Option to check under the bed. You bend down. Nothing.

**EZRA**
It's not coming from this room.

> An eerie noise from outside. Open the door and it gets louder. Go slowly down the stairs and search the house. You can't find the source, until you spot a wooden handle under the stairs. **GREEN BAR x3**. It opens onto a dark basement.

> **TASK: Go to the basement...**
> For a split second:

**???**
COME DOWN

**EZRA**
What?

**EZRA**
It's so dark down there, I can't see anything.

> Climb down slowly, lighting lamps on the way. They barely help, but you light them anyway. The hatch slams shut behind you. Pitch black. You take out your lighter and keep going. At the bottom you still can barely see. The noise quietens as you go down.

**EZRA**
I need to find the lamps to make anything out.

> The lighter only shows what is right next to you. The room is big. Walking through it, you bump into a woman. She vanishes the same instant. She looked like your dead wife.

**EZRA** `[shake]`
What the hell?

> New, stressful music. Keep walking. Blood on the floor. Follow it to a wooden door at the back. When you approach, the only option is **[ OPEN THE DOOR ]**.
> **GREEN BAR x3.** Just as you're about to land the first one, the game freezes. A knock from the other side of the door. The game resumes, and every successful pass brings a louder knock.

> Pass 1: *knock.*
> Pass 2: ***KNOCK.***
> Pass 3: the knock is so loud the screen jolts. The door starts to open. A sliver of something pale behind it. Through the crack, very quietly:

**JUNE** `[wavy]` `[whisper]`
Ezra?

> SMASH TO BLACK. A gasp.

---

# SCENE 4: THE HOUSE

**INT. EZRA'S ROOM â€“ MORNING? â€“ HEAVY RAIN**

> You wake with a start. The rain is back and hammering the roof. Grey light that isn't really daylight comes through the window. Same light as before. The clock on the wall has no hands.

**EZRA** *(internal)*
Just a dream...

> **TASK: Find Wade.**
> Wade's door is open. He isn't in bed. Find him downstairs in the kitchen, opening and slamming cupboards. His bandage is darker than yesterday.

**WADE**
Oh. You're up.

**WADE**
There's nothing here. Nothing.
Every cupboard. Dust and mouse shit.

**EZRA**
Did you sleep?

**WADE**
A bit. The rain kept waking me.
And somebody was walking around downstairs all night.

**EZRA**
That wasn't me.

**WADE**
Then who was it, Ezra?

> Pause. Neither of you answers.

**WADE**
I'm starving. And I'm tired. I'm so tired my teeth hurt.

**WADE**
We need to search this place properly. Every room, every drawer.
If people lived here, they kept food somewhere.

> **TASK: Search the house.**
> Kitchen drawers, living room shelves, the cabinet under the window. Wade searches too and comments as he goes. Most drawers are empty. One has a stack of old letters with the ink washed out. One has a child's drawing of a house with too many windows.

### ARGUMENT 1: THE BEANS (kitchen)

**WADE**
You know you were gone an hour yesterday?

**EZRA**
What?

**WADE**
When you went back to the car. You were right behind me, then you weren't.
An hour, Ezra. I sat by that car in the rain for an hour.

**EZRA**
And you ate your can before I got there.

**WADE**
I didn't know if you were coming back!

**WADE**
I thought you'd wandered off into the trees drunk and that was it.

**EZRA**
So you ate.

**WADE**
I SAVED YOU ONE, DIDN'T I?

> Ringing. Faint.

**???**
HE DIDN'T COME LOOKING.

**EZRA**
You didn't come looking for me.

**WADE**
...

**WADE**
I have one working hand, Ezra.

> He turns back to the cupboards. Conversation over.

### ARGUMENT 2: JUNE (upstairs corridor)

> Searching the upstairs corridor. Wade stops at the window. Through it: trees, fog, rain. Nothing else in any direction.

**WADE**
Maisie draws houses like that. The one in the drawer.
Too many windows. I always ask her why, and she says so nobody's alone in the dark.

**EZRA**
That's nice.

**WADE**
Yeah.

**WADE**
She asked about June, you know. After the funeral.
She asked why you didn't cry.

**EZRA**
Don't.

**WADE**
Everybody noticed, Ezra. Everybody's been tiptoeing around you for six months.

**WADE** `[shake]`
I'm tired of tiptoeing.

**EZRA**
Say her name one more time.

**WADE**
June called me, you know.

> Ringing. Louder.

**WADE**
About a week before. Out of nowhere.
She said she was scared of...

> He stops.

**WADE**
Forget it.

**EZRA**
Scared of what?

**WADE**
...Of the road. She hated driving at night. That's all.

**???**
HE'S LYING.

**???**
HE NEVER LIKED HER.

> Wade walks off to search the other bedroom. You stay by the window a little longer. For one frame, a pale figure stands in the treeline. Then it's gone.

### ARGUMENT 3: THE WHEEL (living room)

> Living room. Both of you pulling books off the shelves. Wade is shaking: hunger, cold, the hand.

**WADE**
We'd be home right now.

**EZRA**
Wade.

**WADE**
We'd be HOME. Maisie wakes up today and I'm not there. Because you grabbed the wheel.

**WADE**
I've been your friend for fifteen years and you tried to kill me.

**EZRA** `[shake]`
I didn't try to kill you.

**WADE**
THEN WHAT WAS THAT?

**WADE**
It's always been like this. Everything's about you.
Your grief. Your drinking. Your mother calling me at three in the morning because you won't pick up the phone.

**WADE**
I have a family, Ezra.

**???**
HE HAS A HOME.

**???**
YOU DON'T.

**WADE**
Maybe...

**WADE** `[shake]`
Maybe it should've been you in that car instead of her.

> Silence. Only rain. The ringing cuts out completely. That's worse.

**WADE**
...I didn't mean that.

**WADE**
I'm hungry and I can't think, I didn't mean that.

**???**
HE DID.

> A long pause. Then:

**EZRA**
There's a basement.

**WADE**
What?

**EZRA**
Under the stairs. There's a handle.

**WADE**
How would you know that?

**EZRA**
I dreamt it.

**WADE**
*(a weak laugh)*
You dreamt it.

> **TASK: Check under the stairs.**
> Walk to the stairs. It's exactly as it was in the dream: a wooden handle in the floorboards. Wade goes quiet.

**WADE**
...Ezra. How did you know that.

**EZRA**
I don't know.

> **GREEN BAR x3.** The hatch opens onto the same dark stairwell.

**WADE**
Ok. Ok. If there's food, it's down there.
I'll take the lamp. You stay close.

---

# SCENE 5: THE BASEMENT

**INT. BASEMENT â€“ DARK**

> Same basement, same eerie hum, but this time Wade carries a proper lamp. You can see more than in the dream: stone walls, wooden shelves, a workbench. It's smaller than it felt in the dream. Or the dream was wrong about its size.

**WADE**
God, it's cold.

**WADE**
Stay where I can see you.

> **TASK: Search the basement.**
> Search together. Wade holds the lamp and the light follows him, so leaving his side means darkness. Along the way: a rocking chair facing the wall, a pile of folded women's clothes, a mirror with a sheet over it. Interacting with the mirror does nothing; Ezra won't pull the sheet off.

**WADE**
Over here!

> A shelf of cans. Dozens of them. Every single one is **BEN'S BEANS**, the labels faded to the colour of old teeth.

**WADE**
Oh thank god. Thank god.

> Wade opens one with his can opener and eats out of the tin with his fingers. Then another.

**WADE**
*(mouth full)*
Brown Beans, Best Bought...

**EZRA**
...Beautiful.

> For a moment it's almost the two of you from fifteen years ago. Wade laughs. You almost do too.
> Then he looks at his hand. The bandage is dripping.

**WADE**
It's soaked through.
I need more cloth. Your bag's upstairs.

**WADE**
I'll take the lamp up and come straight back. Two minutes.

**EZRA**
Leave me the lamp.

**WADE**
I need it for the stairs. You've got your lighter.

**WADE**
Don't touch anything, Ezra. I mean it.

> Wade climbs up. The lamplight goes with him. The hatch stays open, a grey square at the top of the stairs.
> It's just you and the lighter now.

> A drop of blood on the floor where Wade was standing. Then another a step further on. It isn't Wade's trail. It leads away from the stairs, deeper in, exactly like in the dream.

> **TASK: (none)**
> The task bar is empty. The player can go back up the stairs, but the hatch at the top is now a wall of fog and the stairs never end. Only one way goes anywhere.

> Follow the blood to the back wall. A tall shelf of Ben's Beans stands against it. The blood runs under the shelf.

> **[ MOVE THE SHELF ]**: hold to push. Cans fall and roll into the dark. Behind it is the wooden door from the dream.

> The whispers start. Right ear. Left ear. Both. Not words yet. The ringing comes in under them.

**JUNE** `[wavy]` `[whisper]`
Ezra...

**???**
OPEN IT

> **[ OPEN THE DOOR ]**. **GREEN BAR x3.**
> No freeze this time. No knocks. With each pass the whispers get louder and closer, until on the third pass they are right inside your head. Then they stop dead.

> The door swings open.

> Nothing happens.

> Silence. No rain, no ringing, no music. Your footsteps have no sound. Hold this for a full 5 seconds of nothing. The player has to feel that something has already gone wrong, even though nothing has happened.

---

# SCENE 6: THE HOLLOW WOMAN

**INT. THE ROOM BEHIND THE DOOR â€“ ???**

> A small room. Bare wood. One chair in the middle. A woman sits in it with her back to you, wearing June's yellow cardigan. The lighter flame stops flickering and stands perfectly still.

> Walk closer. Her back is wrong. The cardigan is split open over a hollow of rotted bark, like the inside of a dead tree, and it is dark all the way in. Something in the dark opens: one eye, gold, looking at you from inside her. It closes again.

> She turns. Not her head, her whole body, as if the chair turns her.

> She is beautiful. She is June. Her face is perfect, but it's a shell. Look in her eyes and there is nothing behind them, just a dark hollow, like looking into an empty mask from the inside.

**THE HOLLOW WOMAN** `[wavy]`
You found me.

**EZRA** `[shake]`
June?

**THE HOLLOW WOMAN** `[wavy]`
You always find me eventually.

**EZRA**
You're dead. I watched them...

**THE HOLLOW WOMAN** `[wavy]`
Shh. Sit with me. You've been cold for so long.

> No chair appears, but Ezra's view lowers as if he's kneeling in front of her. The first eye opens on her shoulder, wet and gold, and looks at you.

**THE HOLLOW WOMAN** `[wavy]`
He talks a lot, doesn't he?

**EZRA**
Wade?

**THE HOLLOW WOMAN** `[wavy]`
"Your mother still thinks we're close."

> Her mouth moves, but it's Wade's voice. A perfect, flat recording.

**THE HOLLOW WOMAN** `[wavy]`
"I don't know why your mother kept insisting."

> Two more eyes open across her back and blink out of sync.

**THE HOLLOW WOMAN** `[wavy]`
"Maybe it should've been you in that car."

**EZRA**
He said he didn't mean it.

**THE HOLLOW WOMAN** `[wavy]`
Do you remember what he said in the car? The part you didn't hear?

**THE HOLLOW WOMAN** `[wavy]`
He thinks you're a fucking

**???**
BURDEN.

> The ??? text smashes in and finishes the line from Scene 1, the one that was cut off. Same font, same size. The player has seen the first half of this sentence before.

> Eyes keep opening. Down her arms, up her neck, across the cardigan, onto the wall behind her. Dozens, then hundreds. All of them looking at you.

**THE HOLLOW WOMAN** `[wavy]`
He came for you because he felt guilty. Not because he loves you.

**THE HOLLOW WOMAN** `[wavy]`
He packed your things before your mother even asked. Did you notice?

**THE HOLLOW WOMAN** `[wavy]`
He was taking you somewhere you wouldn't come back from.

**EZRA**
That's not...

**THE HOLLOW WOMAN** `[wavy]`
"Not a big deal."

> Wade's voice again.

**THE HOLLOW WOMAN** `[wavy]`
He ate first. He didn't look for you. He said my name like it was a stone in his shoe.

**THE HOLLOW WOMAN** `[wavy]`
He was going to tell them, Ezra. About that night. About what I said on the phone.

**EZRA** `[shake]`
What did you say on the phone?

**THE HOLLOW WOMAN** `[wavy]`
You know what I said.

> The eyes are on the ceiling now. On the floor around your knees. The walls are no longer wood, just eyes.

**THE HOLLOW WOMAN** `[wavy]`
The forest won't let you go while he's here. Can't you feel it?

**THE HOLLOW WOMAN** `[wavy]`
Every word he says makes the trees grow closer.

**THE HOLLOW WOMAN** `[wavy]`
Make him quiet, and the road comes back. And I come back.

**EZRA**
...

**THE HOLLOW WOMAN** `[wavy]`
You already grabbed the wheel once tonight.

> Beat.

**THE HOLLOW WOMAN** `[wavy]`
It wasn't the first wheel you've grabbed, was it, love?

> Ezra doesn't answer. The player can't make him answer. No option appears.

**THE HOLLOW WOMAN** `[wavy]`
Kill him.

> She says it gently, like she's asking you to turn off the light.
> It lands as relief, not horror. Every argument, every ??? line, every cut-off sentence has been building to this one thought, and now someone has finally said it out loud. The music doesn't spike. It resolves, like a chord finishing.

**THE HOLLOW WOMAN** `[wavy]`
There's a hammer in the shed. You saw it.

**THE HOLLOW WOMAN** `[wavy]`
I'll be waiting.

> Every eye closes at once. Black. Then the basement again, normal, the door shut behind you, the shelf back in place as if nobody ever moved it.

> **TASK: Get the sledgehammer.**

---

# SCENE 7: THE SLEDGEHAMMER

**INT. THE OLD CABIN â€“ GROUND FLOOR**

> Climb out. The house is quiet. All the lamps are still lit, but they're burning red now. Wade isn't here. Your bag is open on the living room floor, clothes torn into strips. The back door is open and banging in the wind.

**EZRA** *(internal)*
...

> No more internal monologue from here on. Ezra doesn't speak to himself again.

**EXT. BEHIND THE HOUSE â€“ HEAVIEST RAIN**

> Rain so heavy the fog turns grey-white. The walk to the shed feels longer than before.

**INT. GASOLINE SHED**

> Same shed. The tools on the wall are all still non-interactable, except the **SLEDGEHAMMER**, which now has a faint outline.

> **[ TAKE THE SLEDGEHAMMER ]**

> Once it's in your hands, walking slows down. The hammerhead drags on the ground behind you with a heavy scraping sound.

> **TASK: Find Wade.**

**EXT. THE TREELINE â€“ RAIN**

> Out past the shed, where the trees start, there's a faint lamp glow on the ground. Wade's lamp, knocked over, still burning. Wade is kneeling next to it in the mud with his back to you. His hands are clasped. He's rocking.

> You can hear him before you can make out the words. Crying. Praying. Talking to the trees, to his daughter, to nobody.

**WADE** `[shake]` `[whisper]`
...the road was right there. It was right there, it was RIGHT there...

**WADE** `[whisper]`
Our Father, who art... who art...

**WADE** `[whisper]`
Maisie, baby, Daddy's coming home, Daddy's just a little late...

> Walk closer. The scraping of the hammer is loud. He doesn't turn around. He doesn't hear it. He isn't really here anymore.

**WADE**
Ezra? Is that you?

**WADE**
Don't come any closer, ok? Just stay there. Just listen.

**WADE**
I went upstairs and the stairs kept going. They just kept going, Ezra. I climbed for an hour and came out at the back door.

**WADE**
The trees moved. I watched them. They move when you're not looking.

**WADE** `[shake]`
This place is a curse. It's punishing us. It's punishing ME.

**WADE**
For what I said in the car. For what I said in the house.

**WADE**
I'm sorry. I'm so sorry, Ezra. I'm sorry I said it should've been you.

> Step closer. The prompt **[ RAISE THE HAMMER ]** appears and fades. The player can't use it yet. Wade keeps talking.

**WADE**
June did call me. I lied.

**WADE**
She said she was scared. Not of the road.
She was scared when you drank and drove. She was scared of what you did with your hands on the wheel when you got angry.

**WADE**
I never told anyone. Not the police. Not your mother. Nobody.

**WADE**
I'm not going to tell anyone. I swear to god, I'll take it with me.

> The eyes from the room flicker across the tree trunks. Just for a frame.

**WADE** `[shake]`
Please. Please forgive me. Forgive me for all of it.

**WADE**
I just want to go home. I want to see Maisie. She's eight. She's eight, Ezra.

**WADE**
I came because I love you, man. I came because you're my friend.

**WADE**
Please.

> This is the peak of his pleading. Everything else on screen fades. A single button:

> **[ KILL WADE ]**

> It is the only option. There is no timer and no way to walk away; movement is locked. The game waits as long as it takes.

> *First swing.* Black screen. A wet impact. A scream.
> *Second swing.* Black screen. Impact. A scream, weaker, broken.
> *Third swing.* Black screen. Impact. The scream starts and is cut off halfway.

> Rain.

> The screen comes back. Hold on the lamp lying on its side in the mud. Then the camera tilts down slowly. Low-poly and fogged: a shape that was Wade, and red spreading into the rainwater. Don't linger on detail; the PS1 resolution does the work. The player sees enough.

> No ??? text. No ringing. Nothing congratulates you.

---

# SCENE 8: THE WALK HOME

**EXT. THE PATH BACK TO THE HOUSE â€“ RAIN EASING**

> Movement unlocks. The house's lamps glow red through the trees. The only way to go is back.

> As you walk, the sledgehammer drags and leaves a dark red line in the mud behind you. Your footprints are red too. Turn around and the trail stretches back far longer than the distance you walked.

> The rain thins to a drizzle, the same drizzle as the opening of Scene 1.

**???**
COME HOME

**JUNE** `[wavy]` `[whisper]`
I'm waiting for you, Ezra.

**JUNE** `[wavy]` `[whisper]`
You did so well.

> The house seems to breathe. The windows dim and brighten like an exhale. The child's drawing from the drawer flickers onto the screen for one frame: a house with too many windows.

**EXT. THE CABIN â€“ FRONT DOOR**

> **[ OPEN THE DOOR ]**. **GREEN BAR x3.**
> No knocks. Instead, a heartbeat that gets slower with each pass. Your own.
> Third pass. The door opens onto light.

---

# SCENE 9: THE INFINITE HOUSE

**INT. ??? â€“ NO TIME**

> The house is gone. Through the door is an endless interior. Vast stone halls one after another, staircases climbing into fog, colonnades with no end, huge statues of people who are almost June. Mirrors everywhere. Tidewater on the floor, a few centimetres deep, perfectly still.
> *(Engine: the `LevelGen.gd` chunk loader, reskinned. Pillars become statues and columns, the ceiling is replaced by void, and mirror quads are scattered through the noise. There are no dead ends and no exit.)*

> You are completely alone. The sledgehammer is gone from your hands. You don't remember dropping it.

> **TASK: Find June.**

> About 3 to 4 minutes of free wandering. Rules for this section:
> - **The map changes.** Chunks behind the player regenerate with a different seed whenever they leave view. Turn around and the corridor you came down is a wall, a staircase, a drop into fog.
> - **Someone is behind you.** Every so often, in a mirror or at the edge of the screen, a figure: sometimes June in yellow, sometimes a man holding his left hand. Turn and it's gone, and so is the place it was standing.
> - **Her voice** comes from a different direction every time. Follow it and it moves away. You never reach it.
> - **Ben's Beans.** At one point, a TV jingle plays from somewhere far off, slowed down and warped: *"Brown... Beans... Best... Bought..."* It never reaches the last word.
> - **Mirrors** show Ezra's reflection a half-second late. Once it isn't there at all.

**JUNE** `[wavy]` *(from the left)*
Over here, love.

**JUNE** `[wavy]` *(from above)*
You're getting closer.

**JUNE** `[wavy]` *(from behind)*
Don't look back. You never look back.

**WADE** `[whisper]` *(once, very faint, from nowhere)*
...Maisie...

**JUNE** `[wavy]`
We can stay here forever. Nobody will ever call you again.

> Around minute 2, it starts to turn red. The fog shifts from grey to rust. Then the stone, then the water, until the whole world is the dark red of `GAME_DESIGN.md` turned all the way up.

> The halls open out. For the first time there's sky above you. It isn't black. It's red, and it's moving.

---

# SCENE 10: THE EYE

**EXT/INT. ??? â€“ NO TIME â€“ RED**

> Look up.

> Filling the sky is something you can't understand. A single giant eye, as big as the horizon, and inside its iris more eyes, and inside those more, spiralling down forever. Every one of them is looking at you. Only you.

> **Camera lock:** the player's look input gently stops working. The view drifts up towards the eye and stays there. Mouse movement does nothing. You can't look away.

**???**
EZRA

> The first time ??? has ever used his name.

> The statues crumble. The red halls fold in on themselves like wet paper. Staircases fall upward into the eye. Huge red masses of masonry slide down from every side and pile on top of you, but there's no impact sound, just a long low hum.

> The floor softens. You sink into it. Ankles, waist, chest. The camera sinks with you, still locked on the eye. The red ground closes over the bottom of the screen and keeps rising.

**JUNE** `[wavy]` `[whisper]`
Home.

> The last sliver of screen is the eye, staring. Then the red closes over it.

> Black.

> Silence for 5 seconds.

---

# CREDITS

> White text on black, slow crawl. No music, just very light rain, the same drizzle the game opened on.

**HULDRA**

*She keeps what she is given.*

> After the credits: black screen. The same phone ring from the opening. Three rings, the last one cut short. It dies out. Nothing on screen.

**END**

---

## Recurring threads (for whoever builds this)
- **??? finishes a sentence it started.** "HE THINKS YOU'RE A FUCKING" in Scene 1 â†’ "BURDEN." in Scene 6. Same font, same size, same position.
- **Three-pass green bar = three hammer swings.** The player has been trained to do everything in threes. The kill uses the same rhythm without the bar.
- **Ben's Beans** shows up four times: the can in the forest, the shelf in the basement, the shelf hiding the door, the warped jingle. The jingle never finishes.
- **The shed tools.** You're shown the sledgehammer in Scene 2 and can't touch it. In Scene 7 it's the only thing you can touch.
- **"You grabbed the wheel once."** Never confirmed. Wade's last confession and the hollow woman's line both point to Ezra causing June's death, but nobody says it outright.

## TL;DR
- Full script written: original Scenes 1â€“3 cleaned up and renamed, plus new Scenes 4â€“10 and credits.
- Renamed: game â†’ **Where the Road Was**, PROTAG â†’ Ezra, FRIEND â†’ Wade, Olive â†’ June, Diane â†’ Maisie. ??? stays.
- Three new argument scenes (beans, June, the wheel) build Ezra's anger and drive the hollow woman's request.
- She finishes ???'s cut-off car line ("burden") and hints Ezra caused June's death, so the order to kill feels inevitable.
- Ending: sledgehammer, 3 swings, blood trail, door minigame, shifting infinite house, red sky eye, absorbed, credits, unanswered call from Mom.
