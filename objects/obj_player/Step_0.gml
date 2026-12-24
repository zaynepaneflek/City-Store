// Movement + walk animation (only while not mid-interaction)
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

    var _has_tilemap = (variable_instance_exists(id, "tilemap") && tilemap != -1);
    if (!place_meeting(x + _mx, y, obj_solid) && (!_has_tilemap || !place_meeting(x + _mx, y, tilemap))) {
        x += _mx;
    }
    if (!place_meeting(x, y + _my, obj_solid) && (!_has_tilemap || !place_meeting(x, y + _my, tilemap))) {
        y += _my;
    }

    // Pick directional walk sprite or fall back to idle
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
        sprite_index = spr_player_idle_down;
        image_index = 0;
        image_speed = 0;
    }

    // TV interact animation only when pressing E near obj_tv
    var _tv = instance_nearest(x, y, obj_tv);
    if (_tv != noone && point_distance(x, y, _tv.x, _tv.y) <= 48 && keyboard_check_pressed(ord("E"))) {
        state = PlayerState.Interact;
        interact_target = _tv;
        on_interact_done = function(_target) {
            if (instance_exists(_target)) {
                _target.is_on = !_target.is_on;
            }
        };

        sprite_index = spr_player_intr_up;
        image_index = 0;
        image_speed = 1;
    }
}

depth = -y;

