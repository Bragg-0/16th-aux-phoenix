#include "..\script_component.hpp"
/*
 * Authors: Bragg
 * Description: Called by the main menu scene (its initintro.sqf, see CfgMissions.hpp):
 *              - creates the camera that travels along the scene's paths (fnc_sceneCamera);
 *              - tells the menu the scene is ready, so its opening sequence can start (fnc_introTick);
 *              - while the scene runs: drives the opening sequence, the camera and the music title every frame,
 *                clears the hints and HUD layers other mods open and keeps vanilla controls hidden.
 *
 * Arguments:
 * 0: _scene <STRING> - Class of the scene in CfgMissions >> Cutscenes
 * 1: _fov (default: 0.75) <NUMBER> - Camera field of view
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * ["PC_Dialogs_intro1_VR"] call (uiNamespace getVariable "PC_Dialogs_MainMenu_fnc_initScene")
 *
 * Public: No
 */

params [["_scene", "", [""]], ["_fov", 0.75, [0]]];

// Once per scene
if (!isNil QGVAR(sceneEH)) exitWith {};

TRACE_1("fnc_initScene",_scene);

// DIWAKO DUI: no squad HUD over the scene
diwako_dui_main_inFeatureCamera = true;

["create", _fov] call UIFUNC(sceneCamera);

// Loading the scene may stop the music started by the menu: start it again if needed (fnc_menuMusic)
["ensure"] call UIFUNC(menuMusic);

// diag_tickTime because "time" may not run in the menu scene
uiNamespace setVariable [QGVAR(sceneReadyAt), diag_tickTime];

// EachFrame works in the menu scene without CBA's per-frame handlers
GVAR(sceneEH) = addMissionEventHandler ["EachFrame", {
	// Kept for as long as the scene runs: some mods (radar) open their HUD again later.
	// The camera's own black fades (fnc_sceneCamera) are kept.
	hintSilent "";
	{
		if (_x != QGVAR(sceneFade)) then {
			_x cutFadeOut 0;
		};
	} forEach allCutLayers;

	["tick"] call UIFUNC(sceneCamera);

	// The menu display may be created after the scene: wait for it
	private _display = findDisplay 0;
	if (isNull _display) exitWith {};

	[_display] call UIFUNC(introTick);
	[_display] call UIFUNC(musicMarquee);
	["retry"] call UIFUNC(menuMusic);

	// The scene is the background: hide the fallback picture (shown with -skipIntro, when there is no scene)
	private _background = _display displayCtrl IDC_BACKGROUND;
	if (ctrlShown _background) then {
		_background ctrlShow false;
	};

	// Hide again any control that is not ours (vanilla controls shown again, or controls other mods add)
	[_display] call (_display getVariable [QGVAR(hideVanilla), {}]);
}];
