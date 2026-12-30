# The guards

There are between one and five per level. They go **at half your speed**: the first three move on one turn and the other two on the next.

## How they decide

They do not head straight for you. Every time a guard reaches the middle of a square he does this (`elige_orden`, 0x652D):

1. **Are we on the same row, and can I walk there?** Then he comes for you.
2. If not, he looks at the whole stretch of his row he can reach without falling. At each ladder, and at each place where he could go down, he works out **which row he would end up on**.
3. He gives each option a mark and keeps the lowest (`nota`, 0x6691):

| Where he would end up | Mark |
|---|---|
| on your row | the columns between you |
| above you | 100 plus the rows between you |
| below you | 200 plus the rows between you |

That is why a guard **would rather be above you** than below, even if he has to walk away to get there. And that is why you can lead him wherever you like.

Traps do not fool them: when they work out a path, a trap brick counts as air.

## The gold

A guard who walks through the middle of a gold bar keeps it, but **not always**: 96 times out of 128, by a random number. And when he changes direction he drops it 110 times out of 128, if he is on an empty square with something below.

Nothing gives away the one who is carrying it: the drawing is the same.

## In a hole

![a trapped guard](imagenes/guardia_atrapado.gif)

*The guard falls in, leaves the gold on top, you can walk over his head, and then he climbs out. We gave him the gold bar in memory.*

He spends almost six seconds inside. At the end he shakes, and climbs out. If he was carrying gold, he leaves it on the square above; if there was already a bar there, his own is lost and counts as taken.

If the hole closes first, it crushes him and he comes back at the top, in a random column of the first row with room:

![a crushed guard](imagenes/guardia_aplastado.gif)

*The hole closes early because its countdown was changed in memory.*

**If he was carrying a gold bar, it disappears and counts as taken.** Crushing a loaded guard saves you fetching that gold.

## Among themselves

They do not walk through each other. Before moving, each one looks for another in that direction, and waits if there is one. On a ladder, one who is going down and meets another turns back.

While a guard is reappearing he neither kills nor gets in the way.
