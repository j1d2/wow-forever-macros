<!-- Made by tools/macros.lua from the .macro files and data/. Edit those, then run scripts/macro_checks.sh docs. -->

# Macros for every class

Back to [all classes](../../README.md#classes).

For every class. Pings, markers, pull timers and group calls; Playbook puts them on every character.

## Party & raid

### Clear ground markers

Takes every world marker off the ground.

Level 1 and up, for dungeons and raids. Name in game: Clear Ground. Not tested in game yet.

```text
/cwm all
```

### Clear the mark

Takes the raid mark off the unit under your mouse, else your target.

Level 1 and up, for dungeons and raids. Name in game: Clear Mark. Not tested in game yet.

```text
/tm [@mouseover,exists][] 0
```

### Cross on mouseover or target

Puts the red cross on the unit under your mouse, else your target. Pressing again never takes it off.

Level 1 and up, for dungeons and raids. Name in game: Cross. Not tested in game yet.

```text
/tm [@mouseover,exists][] !7
```

### Drinking

Tells your party you're drinking. Does nothing when you're not in a group.

Level 1 and up, for dungeons and raids. Name in game: Drinking. Not tested in game yet.

```text
/stopmacro [nogroup]
/p Drinking, back in a moment.
```

### Ground marker

Puts world marker 1 on the ground under your mouse.

Level 1 and up, for dungeons and raids. Name in game: Ground Marker. Not tested in game yet.

```text
/wm [@cursor] 1
```

### Low mana

Tells your party you're low on mana. Does nothing when you're not in a group.

Level 1 and up, for dungeons and raids. Name in game: Low Mana. Not tested in game yet.

```text
/stopmacro [nogroup]
/p Low on mana.
```

### Ping assist

Asks for help on the friend under your mouse, else your target.

Level 1 and up, for dungeons and raids. Name in game: Ping Assist. Not tested in game yet.

```text
/ping [@mouseover,help,nodead][@target,help,nodead] 4
```

### Ping attack

Pings the enemy under your mouse, else your target, as the one to attack.

Level 1 and up, for dungeons and raids. Name in game: Ping Attack. Not tested in game yet.

```text
/ping [@mouseover,harm,nodead][@target,harm,nodead] 1
```

### Ping warning

Pings a warning on the unit under your mouse, else your target.

Level 1 and up, for dungeons and raids. Name in game: Ping Warning. Not tested in game yet.

```text
/ping [@mouseover,exists][@target,exists] 2
```

### Pull timer

Starts a 10-second pull countdown on your group's screens.

Level 1 and up, for dungeons and raids. Name in game: Pull Timer. Not tested in game yet.

```text
/countdown 10
```

### Skull on mouseover or target

Puts the skull on the unit under your mouse, else your target. Pressing again never takes it off.

Level 1 and up, for dungeons and raids. Name in game: Skull. Not tested in game yet.

```text
/tm [@mouseover,exists][] !8
```

### Square on mouseover or target

Puts the blue square, the usual crowd control mark (Polymorph, Freezing Trap), on the unit under your mouse, else your target.

Level 1 and up, for dungeons and raids. Name in game: Square. Not tested in game yet.

```text
/tm [@mouseover,exists][] !6
```
