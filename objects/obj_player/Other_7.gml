if (state == PlayerState.Interact) {
    var _cb = on_interact_done;
    var _target = interact_target;

    facing_dir = pre_interact_facing;
    on_interact_done = undefined;
    interact_target = noone;
    state = PlayerState.Idle;
    sprite_index = (facing_dir == "up") ? spr_player_idle_up : spr_player_idle_down;
    image_index = 0;

    if (is_callable(_cb) && _target != noone && instance_exists(_target)) {
        _cb(_target);
    }
}