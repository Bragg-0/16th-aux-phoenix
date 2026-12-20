showChat false;
enableEnvironment false;
showCinemaBorder false;
showHUD false;
setAperture -1;
setViewDistance 200;

"colorCorrections" ppEffectAdjust [1, 1, 0, [0, 0, 0, 0], [0, 0, 0, 0.24], [1, 1, 1, 0], [0.7, 0.7, 0, 0, -0.1, 0.4, 0.8]];
"colorCorrections" ppEffectEnable true;
"colorCorrections" ppEffectCommit 0;

// Camera along the corridors (startPos_N / endPos_N / targetPos_N), opening sequence, menu helpers.
// The music is played by the menu itself (fnc_menuMusic).
// The first value is this scene's class in CfgMissions >> Cutscenes (see CfgMissions.hpp), the second the field of view.
["PC_Dialogs_intro1_VR", 0.75] call (uiNamespace getVariable "PC_Dialogs_MainMenu_fnc_initScene");
