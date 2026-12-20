#include "..\script_component.hpp"
/*
 * Authors: Bragg
 * Description: Music of the main menu, with the player's on / off choice (kept in the profile).
 *              Played by the menu itself, so it also plays without the 3D scene (-skipIntro).
 *              Tracks: every CfgMusic class of the categories in MENU_MUSIC_CATEGORIES (script_macros.hpp),
 *              in random order, never the same one twice in a row.
 *              - "ensure": starts the music if it is on and nothing is playing (menu load, scene start).
 *                Does nothing when a track already plays, so reopening the menu does not cut it.
 *              - "retry": starts again if the start was ignored (see there).
 *              - "toggle": play / pause button. Pause keeps the position: play resumes the same track there.
 *              - "next": NEXT button, another track right away.
 *              - "button": updates the icons and the current track title.
 *
 * Arguments:
 * 0: _action <STRING> - "ensure", "retry", "toggle", "next" or "button"
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * ["ensure"] call (uiNamespace getVariable "PC_Dialogs_MainMenu_fnc_menuMusic")
 *
 * Public: No
 */

params [["_action", "", [""]]];

// Start retries: count and delay between them (seconds)
#define MUSIC_RETRIES 3
#define MUSIC_RETRY_DELAY 2

// Tracks of the categories, read once from the config (missing music mod: empty list, silent menu)
if (isNil {uiNamespace getVariable QGVAR(musicTracks)}) then {
	private _categories = MENU_MUSIC_CATEGORIES apply {toLower _x};
	private _tracks = [];
	{
		if (toLower getText (_x >> "musicClass") in _categories) then {
			_tracks pushBack configName _x;
		};
	} forEach ("true" configClasses (configFile >> "CfgMusic"));
	uiNamespace setVariable [QGVAR(musicTracks), _tracks];
};

// Random track, never the one that just played
private _fnc_play = {
	private _tracks = uiNamespace getVariable [QGVAR(musicTracks), []];
	if (_tracks isEqualTo []) exitWith {};
	private _last = uiNamespace getVariable [QGVAR(musicLast), ""];
	private _track = selectRandom ([_tracks - [_last], _tracks] select (count _tracks < 2));
	uiNamespace setVariable [QGVAR(musicLast), _track];
	0 fadeMusic 1;
	playMusic _track;
	["button"] call UIFUNC(menuMusic);
};
uiNamespace setVariable [QGVAR(musicPlay), _fnc_play];

private _on = profileNamespace getVariable [PROFILE_MUSIC, true];

switch (_action) do {
	case "ensure": {
		// Next track when one ends. Music event handlers belong to the running mission (scene or none):
		// added once per mission.
		if (isNil {missionNamespace getVariable QGVAR(musicEH)}) then {
			missionNamespace setVariable [QGVAR(musicEH), addMusicEventHandler ["MusicStop", {
				params ["_stopped"];
				// Only the end of the current track: a track replaced by NEXT also raises the event
				if (profileNamespace getVariable [PROFILE_MUSIC, true] && {_stopped == uiNamespace getVariable [QGVAR(musicLast), ""]}) then {
					call (uiNamespace getVariable [QGVAR(musicPlay), {}]);
				};
			}]];
		};
		if (_on && {getMusicPlayedTime == 0}) then {
			call _fnc_play;
			uiNamespace setVariable [QGVAR(musicRetry), [diag_tickTime, 0]];
		};
	};
	// Called by the menu mouse events and the scene: when the game ignored the first start (menu still
	// loading, no scene), start again. A few tries only, a few seconds apart, until the music really plays.
	case "retry": {
		(uiNamespace getVariable [QGVAR(musicRetry), []]) params [["_lastTry", -1], ["_tries", 0]];
		if (_lastTry < 0) exitWith {};
		if (!_on || {getMusicPlayedTime > 0} || {_tries >= MUSIC_RETRIES}) exitWith {
			uiNamespace setVariable [QGVAR(musicRetry), []];
		};
		if (diag_tickTime > _lastTry + MUSIC_RETRY_DELAY) then {
			call _fnc_play;
			uiNamespace setVariable [QGVAR(musicRetry), [diag_tickTime, _tries + 1]];
		};
	};
	case "toggle": {
		_on = !_on;
		profileNamespace setVariable [PROFILE_MUSIC, _on];
		saveProfileNamespace;
		if (_on) then {
			// Resume the paused track where it stopped, else a new one
			(uiNamespace getVariable [QGVAR(musicPaused), []]) params [["_track", ""], ["_position", 0]];
			uiNamespace setVariable [QGVAR(musicPaused), []];
			if (_track != "" && {_track == uiNamespace getVariable [QGVAR(musicLast), ""]}) then {
				0 fadeMusic 1;
				playMusic [_track, _position];
			} else {
				call _fnc_play;
			};
		} else {
			uiNamespace setVariable [QGVAR(musicPaused), [uiNamespace getVariable [QGVAR(musicLast), ""], getMusicPlayedTime]];
			playMusic "";
		};
		["button"] call UIFUNC(menuMusic);
	};
	case "next": {
		if (_on) then {
			call _fnc_play;
		};
	};
	case "button": {
		// The menu stores itself in onLoad: findDisplay 0 does not find it yet while it loads
		private _display = uiNamespace getVariable [QGVAR(display), displayNull];
		if (isNull _display) then {_display = findDisplay 0};
		// Play / pause icon shows the action of the button; NEXT is greyed while paused
		(_display displayCtrl IDC_MUSIC_ICON) ctrlSetText ([TEX(icon_play_ca.paa), TEX(icon_pause_ca.paa)] select _on);
		(_display displayCtrl IDC_MUSIC) ctrlSetTooltip ([LSUBLSTRING(musicPlay), LSUBLSTRING(musicPause)] select _on);
		(_display displayCtrl IDC_MUSIC_SKIP) ctrlEnable _on;
		(_display displayCtrl IDC_MUSIC_SKIP_ICON) ctrlSetTextColor ([ARR_DIM, ARR_MUTED] select _on);
		// Title of the current track (CfgMusic "name"), also shown while paused
		private _track = uiNamespace getVariable [QGVAR(musicLast), ""];
		private _title = ["", getText (configFile >> "CfgMusic" >> _track >> "name")] select (_track != "");
		private _ctrlTitle = (_display displayCtrl IDC_MUSIC_TITLE_GROUP) controlsGroupCtrl IDC_MUSIC_TITLE;
		if (ctrlText _ctrlTitle != _title) then {
			_ctrlTitle ctrlSetText _title;
			_ctrlTitle ctrlSetTooltip _title;
			[_display, true] call UIFUNC(musicMarquee);
		};
	};
};
