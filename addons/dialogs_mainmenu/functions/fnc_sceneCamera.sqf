#include "..\script_component.hpp"
/*
 * Authors: Bragg
 * Description: Camera of the main menu scene: it travels along the scene's paths, one after the other, in a loop.
 *              Each path is three objects of the scene (3DEN, Variable Name), numbered from 0:
 *              "startPos_N" (start), "endPos_N" (end) and "targetPos_N" (where the camera looks).
 *              Each path fades in from black at its start and out to black just before its end.
 *              Without any path, the camera stays at "cam_pos".
 *              - "create": creates the camera (called by fnc_initScene).
 *              - "tick": fades and starts the next path when the previous one is over (called every frame by the scene).
 *              Driven every frame rather than with sleep: "time" may not run in the menu scene.
 *
 * Arguments:
 * 0: _action <STRING> - "create" or "tick"
 * 1: _fov (default: 0.75) <NUMBER> - Camera field of view, for "create"
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * ["create", 0.75] call (uiNamespace getVariable "PC_Dialogs_MainMenu_fnc_sceneCamera")
 *
 * Public: No
 */

params [["_action", "", [""]], ["_fov", 0.75, [0]]];

// Camera speed (meters per second), black fade duration, and how long before the end of a path it fades out
#define SPEED 2
#define FADE 0.5
#define FADE_OUT_BEFORE 1

switch (_action) do {
	case "create": {
		// Paths of the scene: startPos_0 / endPos_0 / targetPos_0, startPos_1...
		private _path = [];
		private _i = 0;
		while {!isNil {missionNamespace getVariable format ["startPos_%1", _i]}} do {
			private _points = ["startPos_%1", "endPos_%1", "targetPos_%1"] apply {missionNamespace getVariable [format [_x, _i], objNull]};
			if (objNull in _points) exitWith {
				WARNING_1("Main menu scene: path %1 is incomplete, paths stop there",_i);
			};
			_path pushBack (_points apply {getPosATL _x});
			_i = _i + 1;
		};

		private _anchor = missionNamespace getVariable ["cam_pos", objNull];
		private _start = switch (true) do {
			case (_path isNotEqualTo []): {(_path select 0) select 0};
			case (!isNull _anchor): {getPosATL _anchor};
			default {[]};
		};
		if (_start isEqualTo []) exitWith {
			WARNING("Main menu scene: no path and no cam_pos, no camera");
		};

		private _cam = "camera" camCreate _start;
		_cam cameraEffect ["internal", "back"];
		_cam camPrepareFov _fov;
		// No depth of field: the whole scene stays sharp
		_cam camPrepareFocus [-1, -1];
		if (_path isEqualTo []) then {
			// No path: look the way cam_pos faces
			private _dir = getDir _anchor;
			_cam camPrepareTarget (_start vectorAdd [(sin _dir) * 100, (cos _dir) * 100, 0]);
		};
		_cam camCommitPrepared 0;
		showCinemaBorder false;

		// [camera, paths, current path (-1: none yet), its start time, its duration, faded out]
		missionNamespace setVariable [QGVAR(camera), [_cam, _path, -1, 0, 0, true]];
	};
	case "tick": {
		(missionNamespace getVariable [QGVAR(camera), []]) params [["_cam", objNull], ["_path", []], "_index", "_startedAt", "_duration", "_fadedOut"];
		if (isNull _cam || {_path isEqualTo []}) exitWith {};
		private _now = diag_tickTime;

		// End of the current path (or none yet): next one, from black
		if (_index < 0 || {camCommitted _cam}) exitWith {
			_index = (_index + 1) mod count _path;
			(_path select _index) params ["_start", "_end", "_target"];
			_duration = (_start distance _end) / SPEED;

			_cam camSetPos _start;
			_cam camSetTarget _target;
			_cam camCommit 0;
			_cam camPreparePos _end;
			_cam camPrepareTarget _target;
			_cam camCommitPrepared _duration;

			QGVAR(sceneFade) cutText ["", "BLACK IN", FADE, true];
			missionNamespace setVariable [QGVAR(camera), [_cam, _path, _index, _now, _duration, false]];
		};

		// Shortly before the end of the path: fade out to black
		if (!_fadedOut && {_now > _startedAt + ((_duration - FADE_OUT_BEFORE) max 0)}) then {
			QGVAR(sceneFade) cutText ["", "BLACK OUT", FADE, true];
			missionNamespace setVariable [QGVAR(camera), [_cam, _path, _index, _startedAt, _duration, true]];
		};
	};
};
