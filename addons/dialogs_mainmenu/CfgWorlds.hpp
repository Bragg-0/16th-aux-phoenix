// Every map shows the 16th main menu scene. Each map keeps its real parent class (second value), otherwise the
// game reports "updating base class". Parents must be declared above their children.
// After adding or removing map mods, fnc_exportWorlds lists the maps still missing here.
#define MENU_CUTSCENES cutscenes[] = { QCVAR(intro1_VR) }
#define WORLD_CUTSCENE(map,terrain) \
    class map : terrain {           \
        MENU_CUTSCENES;            \
    }

class CfgWorlds {
    class CAWorld;
    initWorld = "VR";
    demoWorld = "VR";

    // Arma 3
    WORLD_CUTSCENE(VR,CAWorld);
    WORLD_CUTSCENE(Stratis,CAWorld);
    WORLD_CUTSCENE(Altis,CAWorld);
    WORLD_CUTSCENE(Tanoa,CAWorld);
    WORLD_CUTSCENE(Malden,CAWorld);
    WORLD_CUTSCENE(Enoch,CAWorld);

    // 3AS
    WORLD_CUTSCENE(3as_Tatooine,Stratis);
    WORLD_CUTSCENE(3AS_Sullust,Altis);
    WORLD_CUTSCENE(Kamino,CAWorld);
    WORLD_CUTSCENE(3AS_Orto_Plut,CAWorld);
    WORLD_CUTSCENE(Space2,CAWorld);

    // Operation TREBUCHET
    WORLD_CUTSCENE(OPTRE_Gridlock,Stratis);
    WORLD_CUTSCENE(OPTRE_Harvest,CAWorld);
    WORLD_CUTSCENE(OPTRE_iberius,Stratis);
    WORLD_CUTSCENE(OPTRE_Kholo,CAWorld);
    WORLD_CUTSCENE(OPTRE_Madrigal,CAWorld);
    WORLD_CUTSCENE(OPTRE_Roost,CAWorld);
    WORLD_CUTSCENE(OPTRE_Sandstorm,Stratis);
    WORLD_CUTSCENE(OPTRE_Phobos,Altis);
    WORLD_CUTSCENE(Blood_OPTRE,CAWorld);
    WORLD_CUTSCENE(OPTRE_EridanusSecundus,Stratis);

    // Legion Studios
    WORLD_CUTSCENE(lsb_terrain_geonosis2,CAWorld);
    WORLD_CUTSCENE(lsb_terrain_geonosis,CAWorld);
    WORLD_CUTSCENE(lsb_terrain_endor,CAWorld);
    WORLD_CUTSCENE(lsb_terrain_mimban,CAWorld);
    WORLD_CUTSCENE(lsb_terrain_scarif,CAWorld);
    WORLD_CUTSCENE(Jabiim,CAWorld);

    // Gliese 581x, Miranda, LV-426
    WORLD_CUTSCENE(egl_gliese,CAWorld);
    WORLD_CUTSCENE(egl_gliese581xeast,CAWorld);
    WORLD_CUTSCENE(egl_gliese581xnorth,CAWorld);
    WORLD_CUTSCENE(egl_gliese581xsouth,CAWorld);
    WORLD_CUTSCENE(egl_lv426,CAWorld);
    WORLD_CUTSCENE(egl_miranda,CAWorld);

    // Other maps
    WORLD_CUTSCENE(jns_Ritov,CAWorld);
    WORLD_CUTSCENE(Rugosa,CAWorld);
    WORLD_CUTSCENE(TKE_Ext_Europa,CAWorld);
    WORLD_CUTSCENE(TKE_Ext_Ganymede,CAWorld);
};
