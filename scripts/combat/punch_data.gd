class_name BxPunchData
extends Resource
## One punch's data. Balance the game here, not in the combat controller.
## Every punch must differ in startup / active / recovery / reach / stamina / damage.

enum Hand {LEFT, RIGHT}
enum Target {HEAD, BODY}

@export var id: String = ""
@export var display_name: String = ""
@export var hand: Hand = Hand.LEFT
@export var target: Target = Target.HEAD
@export var startup: float = 0.10      ## seconds from press to active frames
@export var active: float = 0.06       ## seconds the hitbox is live
@export var recovery: float = 0.20     ## seconds locked after active
@export var reach: float = 1.15        ## metres, from the fighter's origin
@export var arc_deg: float = 14.0      ## how wide the hit window is
@export var stamina_cost: float = 4.0
@export var damage: float = 6.0
@export var guard_damage: float = 1.5
@export var knockback: float = 0.25
@export var hitstun: float = 0.12
@export var counter_window: float = 0.0   ## bonus damage when landing inside this window
@export var counter_vuln: float = 1.0     ## 0.8 = safe, 1.4 = very punishable
@export var can_combo: bool = true
@export var body_blend: float = 0.0
