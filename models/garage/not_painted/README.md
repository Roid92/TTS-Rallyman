# Garage — not painted

`garage.obj`: a simple garage with a gable roof and closed sectional door (172 triangles, no texture).

- Same units as the cars in `models/cars/not_painted`: use **TTS Scale 0.75**. Inside 3.2 × 6.0 m, walls 2.4 m, door 2.8 × 2.1 m, outside 3.97 × 6.9 m, 3.3 m to the ridge — the longest car (Bentley, 4.87 m) and the widest (Ford GT, 2.14 m) fit.
- The door is on the +Z side; with rotY 180 in TTS it faces −Z (towards the players' hands).
- The floor slab's bottom is at y = −0.360, so its top is level with the cars' wheels.
- In the save each player has a garage painted in their colour, set up as a bag with that player's 16 cars inside (alphabetical).
- TTS caches models: load it from a commit-pinned raw URL (`raw.githubusercontent.com/Roid92/TTS-Rallyman/<sha>/models/garage/not_painted/garage.obj`).
- 2026-12-23: the two gable triangles were inside out (the wall looked sunken under the roof); fixed. Saves pinned to older commits still load the old model.
- Painted version with UVs: `models/garage/painted/wrc/`.
