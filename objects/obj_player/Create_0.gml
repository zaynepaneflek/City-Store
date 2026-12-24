tilemap = layer_tilemap_get_id("Tiles_Col");

enum PlayerState {
    Idle,
    Interact
}

state = PlayerState.Idle;
interact_target = noone;
on_interact_done = undefined;
facing_dir = "down"; // Tracks last facing direction when idle

