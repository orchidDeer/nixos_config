# Runs as the killer, right when a passive mob dies, *before* it drops its XP.
# (A dying mob can't be targeted by selectors, so we work from the killer.)
advancement revoke @s only nopassivedrops:killed_passive
# Mark every orb that already exists so we know which ones are new next tick.
tag @e[type=minecraft:experience_orb] add npd_old
tag @s add npd_killer
schedule function nopassivedrops:clear_xp 1t append
