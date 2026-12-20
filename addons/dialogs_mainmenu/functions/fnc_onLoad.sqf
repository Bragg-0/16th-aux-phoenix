#include "..\script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"
/*
 * Authors: Bragg
 * Description: Sets up the 16th main menu after the vanilla RscDisplayMain script has run:
 *              hides the vanilla controls, fills the dynamic texts and wires buttons and hover effects.
 *
 * Arguments:
 * 0: _display <DISPLAY> - The main menu display
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * [findDisplay 0] call PC_Dialogs_MainMenu_fnc_onLoad
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

TRACE_1("fnc_onLoad",_display);

if (isNull _display) exitWith {};

// Kept for functions called while the menu loads (findDisplay 0 does not find it yet)
uiNamespace setVariable [QGVAR(display), _display];

// Hide every vanilla control. They stay in the display because the engine and RscDisplayMain.sqf use them.
// They are also moved off screen: the vanilla script shows the menu titles again on its own (ctrlShow true),
// but never moves them back.
private _fnc_hideVanilla = {
	params ["_display"];
	{
		if ((ctrlClassName _x) find "PC_Dialogs_MainMenu_" != 0) then {
			// Only touch what needs it: this also runs every frame from the scene (fnc_initScene)
			if (ctrlShown _x) then {
				_x ctrlShow false;
			};
			// Also fully transparent: when Arma rebuilds the menu (back from the profile screen...) its script shows
			// some controls again (e.g. the "Unit" icon), but never makes them opaque again
			if (ctrlFade _x < 1) then {
				_x ctrlSetFade 1;
				_x ctrlCommit 0;
			};
			if (isNull ctrlParentControlsGroup _x && {(ctrlPosition _x) select 0 > -9}) then {
				_x ctrlSetPosition [-10, -10, 0.01, 0.01];
				_x ctrlCommit 0;
			};
		};
	} forEach allControls _display;
};
_display setVariable [QGVAR(hideVanilla), _fnc_hideVanilla];
[_display] call _fnc_hideVanilla;

// The vanilla script shows some of them again when a child display (options, editor...) closes
// (the profile name is refreshed too: it may have been changed in the profile screen)
_display displayAddEventHandler ["ChildDestroyed", {
	params ["_display"];
	[_display] call (_display getVariable QGVAR(hideVanilla));
	(_display displayCtrl IDC_PROFILE_NAME) ctrlSetText toUpper profileName;
}];

// Dynamic texts
(_display displayCtrl IDC_PROFILE_NAME) ctrlSetText toUpper profileName;
(_display displayCtrl IDC_VERSION) ctrlSetText format ["16th Phoenix Company %1", QUOTE(VERSION_STR)];
(_display displayCtrl IDC_TAGLINE) ctrlSetStructuredText parseText format [
	"%1 <t color='%4'>%2</t> %3",
	LSUBLSTRING(tagline1), LSUBLSTRING(taglineHighlight), LSUBLSTRING(tagline2), HEX_ACCENT
];

// News panel: page from the website (NEWS_URL, none: fallback text only). The fallback text stays until
// the page is loaded (checked now, then on the menu mouse events in case the page arrives a bit later).
private _ctrlNews = _display displayCtrl IDC_NEWS;
if (NEWS_URL != "") then {
	_ctrlNews htmlLoad NEWS_URL;
};
private _fnc_checkNews = {
	params ["_display"];
	private _loaded = ctrlHTMLLoaded (_display displayCtrl IDC_NEWS);
	(_display displayCtrl IDC_NEWS_FALLBACK) ctrlShow !_loaded;
	_loaded
};
_display setVariable [QGVAR(checkNews), _fnc_checkNews];
if (!([_display] call _fnc_checkNews) && {NEWS_URL != ""}) then {
	{
		_display displayAddEventHandler [_x, {
			params ["_display"];
			if ([_display] call (_display getVariable QGVAR(checkNews))) then {
				_display displayRemoveEventHandler [_thisEvent, _thisEventHandler];
			};
		}];
	} forEach ["MouseMoving", "MouseHolding"];
};

// Player name panel: opens the vanilla profile screen
(_display displayCtrl IDC_PROFILE_BUTTON) ctrlAddEventHandler ["ButtonClick", {
	[ctrlParent (_this select 0), 109] call UIFUNC(openVanilla);
}];

// Server rows: hover + click
{
	private _ctrl = _display displayCtrl IDC_ROW_BUTTON(_x);
	_ctrl ctrlAddEventHandler ["MouseEnter", {[_this select 0, true] call UIFUNC(setHover)}];
	_ctrl ctrlAddEventHandler ["MouseExit", {[_this select 0, false] call UIFUNC(setHover)}];
	// Click: join (at once when the password is saved). Right click: always ask for the password.
	_ctrl ctrlAddEventHandler ["ButtonClick", {[ctrlIDC (_this select 0) - 6100] call UIFUNC(selectServer)}];
	_ctrl ctrlAddEventHandler ["MouseButtonUp", {
		params ["_ctrl", "_button"];
		if (_button == 1) then {
			[ctrlIDC _ctrl - 6100, true] call UIFUNC(selectServer);
		};
	}];
	_ctrl ctrlSetTooltip format [LSUBLSTRING(joinTooltip), _x];

	// "Last server" badge
	(_display displayCtrl IDC_ROW_LAST(_x)) ctrlShow (_x == profileNamespace getVariable [PROFILE_LAST_SERVER, -1]);
} forEach ([1, 2, 3] select [0, count MENU_SERVERS]);

// Music: on / off and next track
["ensure"] call UIFUNC(menuMusic);
["button"] call UIFUNC(menuMusic);
{
	_x params ["_idc", "_action", "_icon"];
	private _ctrl = _display displayCtrl _idc;
	_ctrl setVariable [QGVAR(musicAction), _action];
	_ctrl setVariable [QGVAR(musicIcon), _icon];
	// Hover: the icon under the transparent button turns white (unless the button is disabled)
	_ctrl ctrlAddEventHandler ["MouseEnter", {
		params ["_ctrl"];
		if (ctrlEnabled _ctrl) then {((ctrlParent _ctrl) displayCtrl (_ctrl getVariable QGVAR(musicIcon))) ctrlSetTextColor ARR_WHITE};
	}];
	_ctrl ctrlAddEventHandler ["MouseExit", {
		params ["_ctrl"];
		if (ctrlEnabled _ctrl) then {((ctrlParent _ctrl) displayCtrl (_ctrl getVariable QGVAR(musicIcon))) ctrlSetTextColor ARR_MUTED};
	}];
	_ctrl ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable QGVAR(musicAction)] call UIFUNC(menuMusic)}];
} forEach [[IDC_MUSIC, "toggle", IDC_MUSIC_ICON], [IDC_MUSIC_SKIP, "next", IDC_MUSIC_SKIP_ICON]];
(_display displayCtrl IDC_MUSIC_SKIP) ctrlSetTooltip LSUBLSTRING(musicNext);
// Long titles scroll: ticked by the scene every frame, and here by the mouse (game without scene)
{
	_display displayAddEventHandler [_x, {[_this select 0] call UIFUNC(musicMarquee); ["retry"] call UIFUNC(menuMusic)}];
} forEach ["MouseMoving", "MouseHolding"];

// Keyboard shortcuts: 1-3 (or numpad) join a server, Shift + number asks for the password,
// M plays / pauses the music, N next track. Keys with Ctrl or Alt are left to the game.
_display displayAddEventHandler ["KeyDown", {
	params ["", "_key", "_shift", "_ctrl", "_alt"];
	if (_ctrl || {_alt}) exitWith {false};
	private _server = [[DIK_1, DIK_2, DIK_3], [DIK_NUMPAD1, DIK_NUMPAD2, DIK_NUMPAD3]] findIf {_key in _x};
	if (_server >= 0) exitWith {
		private _index = ([[DIK_1, DIK_2, DIK_3], [DIK_NUMPAD1, DIK_NUMPAD2, DIK_NUMPAD3]] select _server) find _key;
		[_index + 1, _shift] call UIFUNC(selectServer);
		true
	};
	if (_key == DIK_M) exitWith {["toggle"] call UIFUNC(menuMusic); true};
	if (_key == DIK_N) exitWith {["next"] call UIFUNC(menuMusic); true};
	false
}];

// Dropdowns (OPTIONS, ARSENAL): hidden until their button is clicked, only one open at a time.
// The ACE arsenal entry only shows when ACE is loaded.
private _hasAce = isClass (configFile >> "CfgPatches" >> "ace_arsenal");
if (!_hasAce) then {
	private _ctrlBg = _display displayCtrl IDC_ARSENAL_BG;
	(ctrlPosition _ctrlBg) params ["_x", "_y", "_w", "_h"];
	_ctrlBg ctrlSetPosition [_x, _y, _w, _h / 2];
	_ctrlBg ctrlCommit 0;
};
_display setVariable [QGVAR(dropdowns), [
	[IDC_OPTIONS_BG, [0, 1, 2, 3, 4]],
	[IDC_ARSENAL_BG, [0, 1] + ([[], [2]] select _hasAce)]
]];
// Opens the dropdown of this background idc (-1: closes all)
private _fnc_showDropdown = {
	params ["_display", "_open"];
	{
		_x params ["_bgIdc", "_offsets"];
		private _show = _bgIdc == _open;
		{(_display displayCtrl (_bgIdc + _x)) ctrlShow _show} forEach _offsets;
	} forEach (_display getVariable [QGVAR(dropdowns), []]);
};
_display setVariable [QGVAR(showDropdown), _fnc_showDropdown];
[_display, -1] call _fnc_showDropdown;

// Header buttons and dropdown entries. Action: a vanilla button idc (opened by fnc_openVanilla),
// ["dropdown", background idc] to toggle a dropdown, or ["mission", path] to start a mission (arsenals).
{
	_x params ["_idc", "_action"];
	private _ctrl = _display displayCtrl _idc;
	_ctrl setVariable [QGVAR(action), _action];
	_ctrl ctrlSetTextColor ARR_MUTED;
	_ctrl ctrlAddEventHandler ["MouseEnter", {(_this select 0) ctrlSetTextColor ARR_WHITE}];
	_ctrl ctrlAddEventHandler ["MouseExit", {(_this select 0) ctrlSetTextColor ARR_MUTED}];
	_ctrl ctrlAddEventHandler ["ButtonClick", {
		params ["_ctrl"];
		private _display = ctrlParent _ctrl;
		private _action = _ctrl getVariable QGVAR(action);
		private _fnc_showDropdown = _display getVariable QGVAR(showDropdown);
		if (_action isEqualType []) exitWith {
			_action params ["_type", "_value"];
			if (_type == "dropdown") exitWith {
				[_display, [_value, -1] select (ctrlShown (_display displayCtrl _value))] call _fnc_showDropdown;
			};
			[_display, -1] call _fnc_showDropdown;
			playMission ["", _value];
		};
		[_display, -1] call _fnc_showDropdown;
		[_display, _action] call UIFUNC(openVanilla);
	}];
} forEach [
	[6161, 142],                                        // Editor
	[6162, 140],                                        // Mods (vanilla "Expansions" screen)
	[6163, ["dropdown", IDC_OPTIONS_BG]],               // Options
	[6164, 105],                                        // Server browser
	[6165, 106],                                        // Quit
	[IDC_NAV_ARSENAL, ["dropdown", IDC_ARSENAL_BG]],    // Arsenal
	[IDC_OPTIONS_BG + 1, 301],                          // Video
	[IDC_OPTIONS_BG + 2, 302],                          // Audio
	[IDC_OPTIONS_BG + 3, 303],                          // Controls
	[IDC_OPTIONS_BG + 4, 307],                          // Game
	// Same missions as the vanilla and ACE main menu buttons
	[IDC_ARSENAL_BG + 1, ["mission", "\A3\Missions_F_Bootcamp\Scenarios\Arsenal.VR"]],
	[IDC_ARSENAL_BG + 2, ["mission", "\z\ace\addons\arsenal\missions\Arsenal.VR"]]
];

// Footer links: url set by script too (must be whitelisted in CfgCommands, see config.cpp), and hover color
{
	_x params ["_idc", "_url", "_color"];
	private _ctrl = _display displayCtrl _idc;
	_ctrl ctrlSetURL _url;
	_ctrl setVariable [QGVAR(linkColor), _color];
	_ctrl ctrlAddEventHandler ["MouseEnter", {(_this select 0) ctrlSetTextColor ARR_WHITE}];
	_ctrl ctrlAddEventHandler ["MouseExit", {(_this select 0) ctrlSetTextColor ((_this select 0) getVariable QGVAR(linkColor))}];
} forEach [
	[6181, "https://discord.gg/QNSgQCd76q", ARR_DISCORD],
	[6182, "https://phoenix-company.fr", ARR_MUTED]
];

// Opening sequence: menu elements hidden now, played by fnc_introTick. The scene ticks it every frame;
// these mouse events tick it too, for a game launched without the scene (-skipIntro).
// Played once per return to the main menu: Arma rebuilds the menu when some screens close (profile...),
// it then shows up directly. Reset by XEH_postInit when a mission (or the menu scene) starts.
if (uiNamespace getVariable [QGVAR(introPlayed), false]) then {
	{(_display displayCtrl _x) ctrlShow false} forEach [IDC_INTRO_BLACK, IDC_INTRO_LOGO, IDC_INTRO_TITLE, IDC_INTRO_LINE];
	_display setVariable [QGVAR(introStage), 7];
} else {
	[_display] call UIFUNC(playIntro);
	{
		_display displayAddEventHandler [_x, {[_this select 0] call UIFUNC(introTick)}];
	} forEach ["MouseMoving", "MouseHolding"];
};

