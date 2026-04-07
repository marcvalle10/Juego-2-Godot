# FSM Fighter Deliverable - listo para jugar

Proyecto para Godot 4.x con máquina de estados finitos para jugador y enemigo.

## Cambios visuales
- sprites tipo red hood inspirados en la hoja de referencia del usuario
- fondo oscuro estilo fantasy / grim
- HUD de vida y mensaje de victoria/derrota

## Controles
- A / Flecha izquierda: mover izquierda
- D / Flecha derecha: mover derecha
- R: atacar
- Enter: reiniciar cuando aparezca victoria o derrota

## Escena principal
`res://scenes/Main.tscn`

## Estados del jugador
- Idle
- Move
- Attack
- Hit
- Dead

## Estados del enemigo
- Chase
- Attack
- Cooldown
- Hit
- Dead
