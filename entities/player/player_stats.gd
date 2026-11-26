# PlayerStats: every tunable number for the player (movement spec 3.1–3.4, combat 4.1–4.4, squash spec 5).
class_name PlayerStats
extends Resource

enum DashDirectionMode { HORIZONTAL, EIGHT_WAY }

@export_group("Run")
## Top running speed on the ground and in the air, in px/s.
@export var max_run_speed: float = 520.0
## How fast the player speeds up on the ground, in px/s².
@export var ground_accel: float = 6000.0
## How fast the player stops on the ground with no input, in px/s².
@export var ground_decel: float = 6000.0
## Used instead of ground_accel while reversing direction on the ground, in px/s².
@export var turn_accel: float = 9000.0
## How fast the player speeds up in the air, in px/s².
@export var air_accel: float = 3600.0
## How fast the player slows down in the air with no input, in px/s².
@export var air_decel: float = 2400.0

@export_group("Jump")
## Peak height of a full (held) jump, in px.
@export var jump_height: float = 240.0
## Seconds from takeoff to the peak of a full jump. Gravity and jump speed are derived from this and jump_height.
@export var time_to_apex: float = 0.34
## Gravity is multiplied by this while falling, so the jump comes down faster than it goes up.
@export var fall_gravity_multiplier: float = 1.7
## Releasing jump early multiplies upward velocity by this (variable jump height).
@export var jump_cut_multiplier: float = 0.4
## Below this |velocity.y| in the air (near the top of a jump), gravity is scaled by apex_hang_multiplier.
@export var apex_hang_threshold: float = 80.0
## Gravity multiplier near the top of a jump: below 1 gives a brief float for air control.
@export var apex_hang_multiplier: float = 0.6
## Fastest possible fall speed, in px/s.
@export var max_fall_speed: float = 1300.0
## A jump still works for this many seconds after walking off a ledge.
@export var coyote_time: float = 0.10
## A jump pressed this many seconds before it becomes possible (e.g. before landing) still fires.
@export var jump_buffer: float = 0.12

@export_group("Wall")
## Fastest fall speed while sliding down a wall, in px/s.
@export var wall_slide_max_speed: float = 260.0
## Horizontal push away from the wall on a wall jump, in px/s.
@export var wall_jump_velocity_x: float = 520.0
## Wall jump vertical speed = jump_velocity × this.
@export var wall_jump_velocity_y_multiplier: float = 0.95
## After a wall jump, horizontal input is ignored this long so holding toward the wall can't cancel it, in s.
@export var wall_jump_input_lock: float = 0.14
## A wall jump still works for this many seconds after leaving a wall.
@export var wall_coyote_time: float = 0.08

@export_group("Dash")
## How far one dash travels, in px. The whole dash is invincible.
@export var dash_distance: float = 300.0
## How long one dash takes, in seconds. Dash speed = dash_distance / dash_duration.
@export var dash_duration: float = 0.16
## HORIZONTAL dashes the way you face or hold; EIGHT_WAY dashes where the stick points.
@export var dash_direction_mode: DashDirectionMode = DashDirectionMode.HORIZONTAL
## Air dashes available before landing or touching a wall. Ground dashes don't use charges.
@export var air_dash_charges: int = 1
## Wait after a ground dash before the next ground dash, in seconds.
@export var ground_dash_cooldown: float = 0.22
## An attack may cancel the dash from this many seconds in.
@export var dash_attack_cancel_time: float = 0.04
## Ground dash can be jump-cancelled, keeping its horizontal speed ("dash-jump").
@export var dash_jump_enabled: bool = true

@export_group("Damage")
## Hit points; the player respawns when they run out.
@export var max_hp: int = 5
## Knockback when hurt: x away from the source, y upward (negative), in px/s.
@export var hurt_knockback: Vector2 = Vector2(340.0, -420.0)
## No control for this long after a hit, in seconds.
@export var hurt_stun_time: float = 0.25
## Invincible (and flickering) for this long after a hit, in seconds.
@export var hurt_invincibility_time: float = 1.0
## Hitstop (freeze) when the player is hurt, in seconds.
@export var hurt_hitstop: float = 0.10
## Camera shake (trauma, 0–1) when the player is hurt.
@export_range(0.0, 1.0) var hurt_shake: float = 0.5
## How fast the sprite blinks while invincible after a hit, in seconds per blink.
@export var hurt_flicker_interval: float = 0.06
## Opacity on the "off" blink of the flicker.
@export_range(0.0, 1.0) var hurt_flicker_alpha: float = 0.25
## Frozen this long after dying before respawning, in seconds.
@export var death_freeze_time: float = 0.4

@export_group("Perfect Dodge")
## Spec 4.5.2 toggle: an enemy attack touching you mid-dash slows time and empowers your next attack.
@export var perfect_dodge_enabled: bool = true
## Time scale during the perfect-dodge slow-mo (1 = normal speed).
@export_range(0.0, 1.0) var perfect_dodge_slow_mo_scale: float = 0.3
## Slow-mo length in real seconds.
@export var perfect_dodge_slow_mo_time: float = 0.25
## The next attack started within this many seconds gets the bonus.
@export var perfect_dodge_empower_time: float = 1.0
## Extra damage on the empowered attack.
@export var perfect_dodge_bonus_damage: int = 1
## Colour the player's body flashes on a perfect dodge.
@export var perfect_dodge_flash_color: Color = Color(0.3, 1.0, 1.0)
## How long the perfect-dodge colour flash lasts, in seconds.
@export var perfect_dodge_flash_time: float = 0.15
## How fast the empowered glow pulses (radians per real second).
@export var perfect_dodge_glow_pulse_speed: float = 14.0

@export_group("Combat")
## Vertical input must exceed this to count as aiming (down + attack in the air = slam).
@export var attack_aim_threshold: float = 0.5
## An attack pressed this long before it becomes possible still fires (e.g. just before a dash can be cancelled).
@export var attack_buffer_time: float = 0.12
## With no attack input for this long after recovery ends, the ground combo restarts from hit 1.
@export var combo_reset_time: float = 0.15
## Minimum time from the start of one air attack to the start of the next, in seconds.
@export var air_attack_cooldown: float = 0.22
## Speed the player is pushed back when a sword hit connects, in px/s.
@export var side_hit_recoil: float = 120.0

@export_group("Slam")
## Plunge speed, straight down, in px/s. (Wind-up = slam_plunge.tres startup; recovery = slam_impact.tres.)
@export var slam_plunge_speed: float = 1800.0
## Landing recovery can only be dash-cancelled after this many seconds.
@export var slam_dash_cancel_time: float = 0.12
## Sword angle while winding up the slam (raised overhead), in degrees.
@export var slam_sword_raised_degrees: float = -90.0
## Sword angle while plunging (pointing down), in degrees.
@export var slam_sword_plunge_degrees: float = 90.0
## How fast the sword flips from overhead to pointing down when the plunge starts, in seconds.
@export var slam_sword_turn_time: float = 0.05

@export_group("Sword")
## Resting sword angle in degrees (0 = ahead, 90 = straight down, 180 = straight back).
@export var sword_rest_degrees: float = 155.0
## How fast the sword returns to rest when an attack is cancelled, in seconds.
@export var sword_settle_time: float = 0.1
## Slash trail opacity while the hitbox is on.
@export_range(0.0, 1.0) var trail_alpha: float = 0.85
## How long the slash trail takes to fade once the hitbox turns off, in seconds.
@export var trail_fade_time: float = 0.1
## Crescent inner edge size relative to the outer edge (smaller = thicker crescent, covers closer in).
@export_range(0.0, 0.9) var crescent_inner_ratio: float = 0.25
## How much shorter the crescent's inner edge is at each end (makes the pointed tips), in degrees.
@export var crescent_taper_degrees: float = 15.0

@export_group("Dash Afterimage")
## Number of fading copies left behind per dash.
@export var afterimage_count: int = 3
## How long each afterimage takes to fade out, in seconds.
@export var afterimage_fade_time: float = 0.25
## Starting opacity of each afterimage.
@export_range(0.0, 1.0) var afterimage_alpha: float = 0.5

@export_group("Squash & Stretch")
## Body scale at the moment of a jump (x, y); eases back to normal.
@export var jump_stretch: Vector2 = Vector2(0.8, 1.2)
## Body scale at the moment of landing (x, y); eases back to normal.
@export var land_squash: Vector2 = Vector2(1.2, 0.8)
## How long squash and stretch take to ease back to normal, in seconds.
@export var squash_return_time: float = 0.1

# Derived values: designers tune height and time, physics needs gravity and velocity.
var gravity: float:
	get:
		return 2.0 * jump_height / (time_to_apex * time_to_apex)

var jump_velocity: float:
	get:
		return 2.0 * jump_height / time_to_apex

var dash_speed: float:
	get:
		return dash_distance / dash_duration


## Derived values shown under the Player tab of the tuning panel.
func tuning_summary() -> String:
	return "gravity: %d px/s²   jump_velocity: %d px/s   dash speed: %d px/s" % [gravity, jump_velocity, dash_speed]
