#include "script_component.hpp"

class CfgPatches {
    class SUBADDON {
        author = AUTHOR;
        authors[] = { "Bragg" };
        url = ECSTRING(main,url);
        name = COMPONENT_NAME;
        addonRootClass = QUOTE(ADDON);
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = { QUOTE(ADDON), "cba_main", "A3_Ui_F", "A3_Data_F_Enoch_Loadorder", "OPTRE_Loadorder", "3AS_Main_Loadorder" };
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

#include "CfgWorlds.hpp"

#include "CfgMissions.hpp"

// Links of the main menu: Arma only accepts URLs from whitelisted addresses (empty url otherwise)
class CfgCommands {
    allowedHTMLLoadURIs[] += {
        "https://phoenix-company.fr*",
        "https://discord.gg/*"
    };
};

class RscButton;
class RscHTML;
class RscCheckBox;
class RscControlsGroupNoScrollbars;
class RscEdit;
class RscPicture;
class RscStructuredText;
class RscText;
#include "rsc\checkPassword.hpp"
#include "rsc\mainMenu.hpp"
