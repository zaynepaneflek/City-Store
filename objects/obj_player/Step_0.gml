// Depth-sort instances from back to front based on Y position
depth = -y;

// Check if a cached tilemap collision layer exists
var _has_tilemap = (variable_instance_exists(id, "tilemap") && tilemap != -1);

// Convert the player's current facing direction into an angle for cone checks
var _face_angle = 270; // Default: down
if (facing_dir == "right") _face_angle = 0;
else if (facing_dir == "up") _face_angle = 90;
else if (facing_dir == "left") _face_angle = 180;

// Find the nearest interactive object inside interact_range and the front cone
nearest_interactable = noone;
var _candidate = instance_nearest(x, y, obj_interactive);
if (_candidate != noone) {
    var _dist_cand = point_distance(x, y, _candidate.x, _candidate.y);
    var _dir_to_obj = point_direction(x, y, _candidate.x, _candidate.y);
    var _angle_diff = abs(angle_difference(_face_angle, _dir_to_obj));

    if (_dist_cand <= interact_range && _angle_diff <= 75) {
        nearest_interactable = _candidate;
    }
}

// Allow obj_tv interaction while idle_down OR touching/right next to the TV
var _tv = instance_nearest(x, y, obj_tv);
if (nearest_interactable == noone && _tv != noone) {
    var _touching_tv = place_meeting(x + lengthdir_x(4, _face_angle), y + lengthdir_y(4, _face_angle), _tv);
    var _near_tv = (point_distance(x, y, _tv.x, _tv.y) <= interact_range);
    if ((facing_dir == "down" && _near_tv) || _touching_tv) {
        nearest_interactable = _tv;
    }
}

// Prompt uses prompt_range (15) so the circle appears slightly before E range
var _prompt_target = nearest_interactable;
if (_prompt_target == noone) {
    var _near_any = instance_nearest(x, y, obj_interactive);
    if (_near_any != noone && point_distance(x, y, _near_any.x, _near_any.y) <= prompt_range) {
        _prompt_target = _near_any;
    }
}

if (_prompt_target != noone && state == PlayerState.Idle) {
    if (!instance_exists(prompt_inst)) {
        prompt_inst = instance_create_layer(_prompt_target.x, _prompt_target.y, "Instances", obj_intr_circle);
    }

    prompt_inst.visible = true;
    prompt_inst.image_angle = 0;
    prompt_inst.x = _prompt_target.x;
    prompt_inst.y = _prompt_target.y;
    prompt_inst.depth = min(_prompt_target.depth, depth) - 1;
} else if (instance_exists(prompt_inst)) {
    prompt_inst.visible = false;
}

// Movement, directional animations, and E trigger (only while not mid-interaction)
if (state == PlayerState.Idle) {
    var _h = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _v = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    var _spd = 1.0;

    if (_h != 0 && _v != 0) {
        _h *= 0.7071;
        _v *= 0.7071;
    }

    var _mx = _h * _spd;
    var _my = _v * _spd;

    if (!place_meeting(x + _mx, y, obj_interactive) && (!_has_tilemap || !place_meeting(x + _mx, y, tilemap))) {
        x += _mx;
    }
    if (!place_meeting(x, y + _my, obj_interactive) && (!_has_tilemap || !place_meeting(x, y + _my, tilemap))) {
        y += _my;
    }

    if (_h < 0) {
        facing_dir = "left";
        sprite_index = spr_player_walk_left;
        image_speed = 1;
    } else if (_h > 0) {
        facing_dir = "right";
        sprite_index = spr_player_walk_right;
        image_speed = 1;
    } else if (_v < 0) {
        facing_dir = "up";
        sprite_index = spr_player_walk_up;
        image_speed = 1;
    } else if (_v > 0) {
        facing_dir = "down";
        sprite_index = spr_player_walk_down;
        image_speed = 1;
    } else {
        sprite_index = (facing_dir == "up") ? spr_player_idle_up : spr_player_idle_down;
        image_speed = 1;
    }

    if (nearest_interactable != noone && keyboard_check_pressed(ord("E"))) {
        state = PlayerState.Interact;
        interact_target = nearest_interactable;
        pre_interact_facing = facing_dir;

        on_interact_done = function(_target) {
            if (instance_exists(_target)) {
                _target.on_interact();
            }
        };

        sprite_index = spr_player_intr_up;
        image_index = 0;
        image_speed = 1;
    }
}