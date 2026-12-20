#include "script_component.hpp"

// A mission (or the menu scene) starts: the opening sequence will play again on the next main menu
if (hasInterface) then {
	uiNamespace setVariable [QGVAR(introPlayed), false];
};
