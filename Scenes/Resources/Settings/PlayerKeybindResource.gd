class_name PlayerKeybindResource
extends Resource

# Constants
const MOVE_UP: String = "move_up"
const MOVE_UP_AUX: String = "move_up_aux"

const MOVE_DOWN: String = "move_down"
const MOVE_DOWN_AUX: String = "move_down_aux"

const MOVE_LEFT: String = "move_left"
const MOVE_LEFT_AUX: String = "move_left_aux"

const MOVE_RIGHT: String = "move_right"
const MOVE_RIGHT_AUX: String = "move_right_aux"

const INTERACT: String = "interact"
const INTERACT_AUX: String = "interact_aux"

const ABILITY: String = "ability"
const ABILITY_AUX: String = "ability_aux"

const DISCARD_ABILITY: String = "discard_ability"
const DISCARD_ABILITY_AUX: String = "discard_ability_aux"

# Default Keys
@export var DEFAULT_MOVE_UP_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_UP_AUX_KEY = InputEventKey.new()

@export var DEFAULT_MOVE_DOWN_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_DOWN_AUX_KEY = InputEventKey.new()

@export var DEFAULT_MOVE_LEFT_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_LEFT_AUX_KEY = InputEventKey.new()

@export var DEFAULT_MOVE_RIGHT_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_RIGHT_AUX_KEY = InputEventKey.new()

@export var DEFAULT_INTERACT_KEY = InputEventKey.new()
@export var DEFAULT_INTERACT_AUX_KEY = InputEventKey.new()

@export var DEFAULT_ABILITY_KEY = InputEventKey.new()
@export var DEFAULT_ABILITY_AUX_KEY = InputEventKey.new()

@export var DEFAULT_DISCARD_ABILITY_KEY = InputEventKey.new()
@export var DEFAULT_DISCARD_ABILITY_AUX_KEY = InputEventKey.new()

# Keybinds
var move_up_key = InputEventKey.new()
var move_up_aux_key = InputEventKey.new()

var move_down_key = InputEventKey.new()
var move_down_aux_key = InputEventKey.new()

var move_left_key = InputEventKey.new()
var move_left_aux_key = InputEventKey.new()

var move_right_key = InputEventKey.new()
var move_right_aux_key = InputEventKey.new()

var interact_key = InputEventKey.new()
var interact_aux_key = InputEventKey.new()

var ability_key = InputEventKey.new()
var ability_aux_key = InputEventKey.new()

var discard_ability_key = InputEventKey.new()
var discard_ability_aux_key = InputEventKey.new()
