if (state == PlayerState.Interact && sprite_index == spr_player_intr_up) {
    if (is_callable(on_interact_done)) {
        on_interact_done(interact_target);
    }

    interact_target = noone;
    on_interact_done = undefined;
    state = PlayerState.Idle;
    sprite_index = spr_player_idle_down;
    image_index = 0;
}