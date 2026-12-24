enum PlayerState {
    Idle,
    Interact
}

state = PlayerState.Idle;
facing_dir = "down";
pre_interact_facing = "down";

move_speed = 0.6;
prompt_range = 15;
interact_range = 10;

nearest_interactable = noone;
interact_target = noone;
on_interact_done = undefined;

prompt_inst = instance_exists(obj_intr_circle) ? instance_find(obj_intr_circle, 0) : noone;
tilemap = layer_exists("Tiles_Col") ? layer_tilemap_get_id("Tiles_Col") : -1;