# Remove XP orbs that appeared near the killer since the kill (64 blocks covers bow kills).
execute as @a[tag=npd_killer] at @s run kill @e[type=minecraft:experience_orb,tag=!npd_old,distance=..64]
tag @a remove npd_killer
tag @e[type=minecraft:experience_orb] remove npd_old
