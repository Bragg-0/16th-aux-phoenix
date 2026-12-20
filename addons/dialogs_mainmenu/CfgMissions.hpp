/*
 * Main menu scene (VR map): the 16th's corridors.
 *
 * The scene needs, in 3DEN (Variable Name):
 * - "cam_pos": fallback camera position;
 * - camera paths "startPos_N", "endPos_N", "targetPos_N" (N from 0), played in a loop (fnc_sceneCamera).
 * Its initintro.sqf only calls the mod (fnc_initScene) with this class name.
 * To add a scene: declare it below and add it to MENU_CUTSCENES in CfgWorlds.hpp.
 */
class CfgMissions {
    class Cutscenes {
        class CVAR(intro1_VR) {
            directory = "x\pc\addons\dialogs_mainmenu\data\scenes\intro1.VR"; //! DON'T MAKE A `\` BEFORE `x\pc\addons\*`
        };
    };
};
