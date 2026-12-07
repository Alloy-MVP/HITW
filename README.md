# Hole in the Wall (HITW)
A remake of MCC's Hole in the Wall mini game. The player can jump, move, crouch, or slide to get through the gaps in the walls. When the game starts, 1-4 walls will come at the player fast and then all except one will dissapear, then the remaining wall will start moving across the platform and the player needs to quickly align themselves to fit through the gap before the wall pushes them off. The objective is to survive as long as possible without being pushed off.

## Week 1:
Added 9 more wall variants, crouch mechanic, and altered the player physics. Added a pause, options, and title screen menus.

## Week 2:
Massive visual progress, added: panorama sky, virtual sun (directionlight3d), ocean planemesh, ocean animation shader, and multiple lighting/quality settings added to the options menu.

## Week 3:
Added 2 game modes: Levels (which currently is the same as infinite on easy difficulty but has a 5 minute timer), and Infinite which has 4 difficulties (easy, medium, hard, and impossible). Also added a custom font to most text, and styled all of the buttons, checkboxes, and sliders.

## Week 4:
Lots of bug fixes, wall queue system that lets multiple walls go accross the platform instead of one per wave like before. Levels; there are 20 levels ranging from level 1 (easiest) to level 20 (hardest) with the difficulty being measured by time needed to survive, wall speed, and amount of walls per wave, also completed levels have a green background and the next level wont unlock until the previous one has been beaten. Textures: added a semi transparent "slime" texture that is supposed to look semi realistic and reworked the sea to look slightly lighter since the brightness of the water doesn't match the lighting. Lastly the biggest feature is a free falling animation combined with wind audio, when the player falls of the platform their mouse will be disconnected and the camera will roll like you have no control while a wind noise starts playing and its loudness is relative to the speed the player is falling.

## Week 5:
New map: wharf, it is a wooden platform that sits high above the water, that also has a break animation where the planks split making the player have to jump over gaps to cross the platform. Lots of GUI changes to make it more like MCC's, this includes warnings and the order of events. Also 2 of the 10 planned traps are finished; the ice trap which makes the floor very slippery and therefore harder to line the player up on, and a nausea trap that makes the camera distort and bend. Lastly there is now a FOV setting in the graphics tab.

## Week 6:
- UI tweaks (slider alignments and other visual improvements for options menu)
- New settings: Overlay, blur, audio, and extra wall textures
- Completely Revamped the player physics
- Added a new trap: Pumpking (overlay)
- Various bug fixes: Player hitbox, blur slider not working
- New wall textures: Added 8 new wall textures that can be applied via GRAPHICS > Wall Texture
- 18 more wall variants bringing the total up to 30

## Week 7:
- New font and level rebalances
- Added 7 new traps (10 total)
- Added some cosmetic containers that float on the edge of the map (not fun to get the floating mechanic working)
- Replaced credits button with statistics
<img width="285" height="297" alt="Screenshot 2026-12-07 14 17 25" src="https://github.com/user-attachments/assets/435ff54a-0b97-410c-acb9-60270e758fc3" />


Demo is available on itch however it is currently ~~in development~~ FINISHED!!!:
https://alloymvp.itch.io/hitw

## CONTROLS (default keybinds):
- Forwards: W
- Backwards: S
- Left: A
- Right: D
- Jump: SPACE
- Crouch: SHIFT
- Slide: M
- Sprint(toggle): CRTL (not supported in the web build, so its toggled on by default)
- Fly: . (legacy debug feature, not in the final version)

This game was made in the Godot Game Engine

Screenshots ⬇⬇⬇
<img width="1366" height="768" alt="Screenshot 2026-12-07 15 31 11" src="https://github.com/user-attachments/assets/10e1b193-34e9-4a76-b4d5-eaaf05607158" />
<img width="1366" height="768" alt="Screenshot 2026-12-03 14 08 28" src="https://github.com/user-attachments/assets/57c32ed0-aea7-4cdf-ad87-a4e2981c21f1" />
<img width="1366" height="768" alt="Screenshot 2026-11-21 14 22 20" src="https://github.com/user-attachments/assets/4f2137fa-0978-4d2e-85e6-f1859f001c7b" />

Credits:
- Wind audio: https://freesound.org/people/Huggy13ear/sounds/138970/

