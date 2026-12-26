depth = -y;

var _has_tilemap = (variable_instance_exists(id, "tilemap") && tilemap != -1);

var _face_angle = 270; // Default: down
if (facing_dir == "right") _face_angle = 0;
else if (facing_dir == "up") _face_angle = 90;
else if (facing_dir == "left") _face_angle = 180;

// Find nearest interactive object inside interact_range and front cone (skip behind TV)
nearest_interactable = noone;
var _candidate = instance_nearest(x, y, obj_interactive);
if (_candidate != noone) {
    var _dist_cand = point_distance(x, y, _candidate.x, _candidate.y);
    var _dir_to_obj = point_direction(x, y, _candidate.x, _candidate.y);
    var _angle_diff = abs(angle_difference(_face_angle, _dir_to_obj));
    var _is_behind_tv = (_candidate.object_index == obj_tv || object_get_parent(_candidate.object_index) == obj_tv) && (y < _candidate.y - 2);

    if (!_is_behind_tv && _dist_cand <= interact_range && _angle_diff <= 75) {
        nearest_interactable = _candidate;
    }
}

// Allow obj_tv interaction in front or idle_down, never from behind
var _tv = instance_nearest(x, y, obj_tv);
if (nearest_interactable == noone && _tv != noone) {
    var _in_front_of_tv = (y >= _tv.y - 2);
    var _dir_tv_to_player = point_direction(_tv.x, _tv.y, x, y);
    var _not_behind_cone = (abs(angle_difference(90, _dir_tv_to_player)) > 65);
    var _touching_tv = place_meeting(x + lengthdir_x(4, _face_angle), y + lengthdir_y(4, _face_angle), _tv);
    var _near_tv = (point_distance(x, y, _tv.x, _tv.y) <= interact_range);

    if (_in_front_of_tv && _not_behind_cone && ((facing_dir == "down" && _near_tv) || _touching_tv)) {
        nearest_interactable = _tv;
    }
}

// Prompt circle using per-object offsets (hide behind TV)
var _prompt_target = nearest_interactable;
if (_prompt_target == noone) {
    var _near_any = instance_nearest(x, y, obj_interactive);
    if (_near_any != noone && point_distance(x, y, _near_any.x, _near_any.y) <= prompt_range) {
        var _hide_behind = ((_near_any.object_index == obj_tv || object_get_parent(_near_any.object_index) == obj_tv) && (y < _near_any.y - 2));
        if (!_hide_behind) {
            _prompt_target = _near_any;
        }
    }
}

if (_prompt_target != noone && state == PlayerState.Idle) {
    var _off_x = variable_instance_exists(_prompt_target, "prompt_offset_x") ? _prompt_target.prompt_offset_x : 0;
    var _off_y = variable_instance_exists(_prompt_target, "prompt_offset_y") ? _prompt_target.prompt_offset_y : 0;

    if (!instance_exists(prompt_inst)) {
        prompt_inst = instance_create_layer(_prompt_target.x + _off_x, _prompt_target.y + _off_y, "Instances", obj_intr_circle);
    }

    prompt_inst.visible = true;
    prompt_inst.image_angle = 0;
    prompt_inst.x = _prompt_target.x + _off_x;
    prompt_inst.y = _prompt_target.y + _off_y;
    prompt_inst.depth = min(_prompt_target.depth, depth) - 1;
} else if (instance_exists(prompt_inst)) {
    prompt_inst.visible = false;
}

// Movement, animations, and E trigger
if (state == PlayerState.Idle) {
    var _h = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _v = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    var _spd = variable_instance_exists(id, "move_speed") ? move_speed : 0.6;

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

    if (place_meeting(x, y, obj_interactive)) {
        var _overlap = instance_place(x, y, obj_interactive);
        if (_overlap != noone) {
            var _push_dir = point_direction(_overlap.x, _overlap.y, x, y);
            var _px = lengthdir_x(1, _push_dir);
            var _py = lengthdir_y(1, _push_dir);
            if (!place_meeting(x + _px, y, obj_interactive)) x += _px;
            if (!place_meeting(x, y + _py, obj_interactive)) y += _py;
        }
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
        show_debug_message("INTERACT TARGET: " + object_get_name(nearest_interactable.object_index));
        state = PlayerState.Interact;
        interact_target = nearest_interactable;
        pre_interact_facing = facing_dir;

        on_interact_done = function(_target) {
            if (_target != noone && instance_exists(_target)) {
                with (_target) {
                    if (variable_instance_exists(id, "on_interact") && is_callable(on_interact)) {
                        on_interact();
                    } else {
                        event_user(0);
                    }
                }
            }
        };

        sprite_index = spr_player_intr_up;
        image_index = 0;
        image_speed = 1;
    }
}