# WalkerStats: every tunable number for the Walker enemy (spec 6.1).
class_name WalkerStats
extends Resource

## Hit points.
@export var max_hp: int = 3

@export_group("Movement")
## Walking speed while patrolling, in px/s.
@export var patrol_speed: float = 90.0
## Running speed while chasing the player, in px/s.
@export var chase_speed: float = 160.0
## Downward acceleration, in px/s².
@export var gravity: float = 4000.0
## Fastest possible fall speed, in px/s.
@export var max_fall_speed: float = 1500.0

@export_group("Awareness")
## Starts chasing when the player is this close horizontally (and within aggro_height), in px.
@export var aggro_range: float = 520.0
## Starts chasing only if the player is within this vertical distance (roughly the same height), in px.
@export var aggro_height: float = 120.0
## Gives up chasing when the player is further than this horizontally, in px.
@export var lose_range: float = 800.0
## Gives up chasing when the player is further than this vertically, in px.
@export var lose_height: float = 300.0
## While chasing, only turns if the player is further than this horizontally (stops jitter when overlapping), in px.
@export var chase_turn_deadzone: float = 8.0

@export_group("Hurt")
## No control for this long after being hit (each hit restarts it). Contact damage stays on meanwhile.
@export var hurt_stun_time: float = 0.30
## How fast knockback slows down while stunned, in px/s².
@export var hurt_friction: float = 1400.0
## How long the body flashes white when hit, in seconds.
@export var flash_time: float = 0.08

@export_group("Death")
## Hitstop (freeze) when the walker dies, in seconds.
@export var death_hitstop: float = 0.08
## Camera shake (trauma, 0–1) when the walker dies.
@export_range(0.0, 1.0) var death_shake: float = 0.35
## The body squashes to this scale (x, y) before disappearing.
@export var death_squash: Vector2 = Vector2(1.5, 0.35)
## How long the death squash takes, in seconds.
@export var death_squash_time: float = 0.1
