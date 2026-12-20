#include "..\script_component.hpp"
/*
 * Authors: Bragg
 * Description: Joins a server of the main menu.
 *              With a password saved for this server: connects at once (one click).
 *              Otherwise, or when asked (right click on the row): opens the password dialog.
 *
 * Arguments:
 * 0: _index <NUMBER> - Index of the server in MENU_SERVERS (script_macros.hpp), from 1
 * 1: _askPassword (default: false) <BOOL> - Always open the password dialog
 *
 * Return Value:
 * <NONE>
 *
 * Example:
 * [1] call PC_Dialogs_MainMenu_fnc_selectServer
 *
 * Public: No
 */

params [["_index", 1, [0]], ["_askPassword", false, [false]]];

TRACE_2("fnc_selectServer",_index,_askPassword);

private _server = MENU_SERVERS param [_index - 1, []];

// No server at this index (keyboard shortcut 1-3 with fewer servers): nothing to do
if (_server isEqualTo []) exitWith {
	TRACE_1("No server at index",_index);
};

_server params ["_address", "_port", "_name", "_id"];
uiNamespace setVariable [QGVAR(server), [_address, _port, _name, _id, _index]];
INFO_2("Server selected: %1:%2",_address,_port);

// Password of this server; the single password of older versions is used until one is saved per server
private _password = profileNamespace getVariable [
	PROFILE_PASSWORD + "_" + _id,
	profileNamespace getVariable [PROFILE_PASSWORD, ""]
];
private _remember = profileNamespace getVariable [PROFILE_REMEMBER, true];

if (!_askPassword && {_remember} && {_password isNotEqualTo ""}) exitWith {
	profileNamespace setVariable [PROFILE_LAST_SERVER, _index];
	saveProfileNamespace;
	INFO_2("Connecting to %1:%2",_address,_port);
	connectToServer [_address, _port, _password];
};

(findDisplay 0) createDisplay "RscCheckPassword";
