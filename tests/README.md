# Selected development checks

These are existing GDScript checks from the development process. They are included as evidence of how features were checked; copying the project did not rerun them. Some checks use automatic positioning or large damage values to exercise progression. They do not measure human difficulty, enjoyment, or natural completion time.

Use the same Godot 4.7.2 editor that the source project was developed with. From the repository root, first let Godot import the project:

```sh
godot --headless --path . --editor --import
godot --headless --path . --script tests/test_enemy_checkpoints.gd
godot --headless --path . --script tests/test_normal_route_to_escape.gd
```

`godot` here means your installed Godot executable; use its actual location if it is not on your command path. Close other runs of this project first. Some checks reset game state or local best-time records, so use a separate review copy rather than your personal play session. A PASS message with script errors is not a clean pass: inspect the whole result and the exit status.

The eight selected scripts cover progression, checkpoints, shared interface, cast integration, directional controls, dialogue portraits/records, display resizing, and the arcade opening.
