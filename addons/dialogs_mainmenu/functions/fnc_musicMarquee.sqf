#include "..\script_component.hpp"
/*
 * Authors: Bragg
 * Description: Scrolls the music title when it is wider than its space: short pause, slide to the end,
 *              pause, slide back to the start, and again. The slide itself is a control animation (ctrlCommit),
 *              this function only starts each step: it is called by the scene every frame and by the menu
 *              mouse events. "reset" (new title) starts again from the beginning.
 *
 * Arguments:
 * 0: _display <DISPLAY> - The main menu display
 * 1: _reset (default: false) <BOOL> - The title changed: measure it and restart
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * [findDisplay 0, true] call PC_Dialogs_MainMenu_fnc_musicMarquee
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_reset", false, [false]]];

// Pause at each end (seconds) and scrolling speed (share of the screen width per second)
#define PAUSE 2
#define SPEED (0.025 * safeZoneW)

private _group = _display displayCtrl IDC_MUSIC_TITLE_GROUP;
if (isNull _group) exitWith {};
private _ctrl = _group controlsGroupCtrl IDC_MUSIC_TITLE;
(ctrlPosition _group) params ["", "", "_groupW", "_groupH"];

if (_reset) then {
	// Text as wide as its content (at least the group), back at the start
	private _width = (ctrlTextWidth _ctrl + 0.005) max _groupW;
	_ctrl ctrlSetPosition [0, 0, _width, _groupH];
	_ctrl ctrlCommit 0;
	_group setVariable [QGVAR(marquee), [0, diag_tickTime]];
};

private _overflow = ((ctrlPosition _ctrl) select 2) - _groupW;
if (_overflow <= 0.001) exitWith {};

(_group getVariable [QGVAR(marquee), [0, diag_tickTime]]) params ["_phase", "_since"];
private _now = diag_tickTime;

switch (_phase) do {
	// Waiting at the start, then slide to the end
	case 0: {
		if (_now > _since + PAUSE) then {
			_ctrl ctrlSetPosition [-_overflow, 0];
			_ctrl ctrlCommit (_overflow / SPEED);
			_group setVariable [QGVAR(marquee), [1, _now]];
		};
	};
	// Sliding: wait for the end of the animation
	case 1: {
		if (ctrlCommitted _ctrl) then {
			_group setVariable [QGVAR(marquee), [2, _now]];
		};
	};
	// Waiting at the end, then slide back to the start at the same speed
	case 2: {
		if (_now > _since + PAUSE) then {
			_ctrl ctrlSetPosition [0, 0];
			_ctrl ctrlCommit (_overflow / SPEED);
			_group setVariable [QGVAR(marquee), [3, _now]];
		};
	};
	// Sliding back: wait for the end of the animation, then the pause at the start again
	case 3: {
		if (ctrlCommitted _ctrl) then {
			_group setVariable [QGVAR(marquee), [0, _now]];
		};
	};
};
