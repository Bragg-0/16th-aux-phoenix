#include "script_component.hpp"

class CfgPatches {
    class SUBADDON {
        author = AUTHOR;
        authors[] = { "Bragg" };
        url = ECSTRING(main,url);
        name = COMPONENT_NAME;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = { QUOTE(ADDON) };
        units[] = {
            // Regs
                #define CHARACTERS_TYPE Regs
                QECVARF(Shiny,P2),
                QECVARF(Shiny,P2_Pilot),
                QECVARF(Trooper,P2),
                QECVARF(Trooper,P2_Pilot),
                QECVARF(Shiny,P2_ARF),
                QECVARF(Trooper,P2_ARF),
                #undef CHARACTERS_TYPE

            // Customs
                #define CHARACTERS_TYPE Customs
                // template "QECVARF(1337,P2)"
                QECVARF(36,P2),
                QECVARF(Alrhik,P2),
                QECVARF(Apo,P2),
                QECVARF(Enclide,P2),
                QECVARF(Ijaat,P2),
                QECVARF(Mirshko,P2),
                QECVARF(Saber,P2),
                QECVARF(Tango,P2),
                QECVARF(Welf,P2_Pilot),
                #undef CHARACTERS_TYPE
        };
        weapons[] = {
            // Regs
                #define CHARACTERS_TYPE Regs
                QECVAR(Shiny,P2),
                QECVAR(Shiny,P2_Pilot),
                QECVAR(Trooper,P2),
                QECVAR(Trooper,P2_Pilot),
                QECVAR(Shiny,P2_ARF),
                QECVAR(Trooper,P2_ARF),
                #undef CHARACTERS_TYPE

            // Customs
                #define CHARACTERS_TYPE Customs
                // template "QECVAR(1337,P2)"
                QECVAR(36,P2),
                QECVAR(Alrhik,P2),
                QECVAR(Apo,P2),
                QECVAR(Enclide,P2),
                QECVAR(Ijaat,P2),
                QECVAR(Mirshko,P2),
                QECVAR(Saber,P2),
                QECVAR(Tango,P2),
                QECVAR(Welf,P2_Pilot),
                #undef CHARACTERS_TYPE
        };
        VERSION_CONFIG;
    };
};

class CfgVehicles {
    class Headgear_Base_F;
    #include "CfgVehicles_Regs.hpp"
    #include "CfgVehicles_Customs.hpp"
};

class CfgWeapons {
    CLASS_INHERITANCE(ls_gar_phase2_helmet);
    CLASS_INHERITANCE(ls_gar_phase2Pilot_helmet);
    CLASS_INHERITANCE(ls_gar_phase2ARF_helmet);
    #include "CfgWeapons_Regs.hpp"
    #include "CfgWeapons_Customs.hpp"
};
