/*
 * 16th Phoenix Company main menu (ported from the Adeptus main menu).
 * The vanilla controls are kept (the engine and RscDisplayMain.sqf need them) but hidden by fnc_onLoad,
 * which also wires hover effects and the Editor / Mods / Options / Profile / Quit buttons.
 * Positions come from the 1600x900 mockup (MX/MY/MW/MH in script_macros.hpp).
 */

class RscStandardDisplay;
class RscDisplayMain : RscStandardDisplay {
    delete Spotlight;
    onLoad = "[""onLoad"",_this,""RscDisplayMain"",'GUI'] call (uinamespace getvariable 'BIS_fnc_initDisplay'); _this call (uiNamespace getVariable 'PC_Dialogs_MainMenu_fnc_onLoad')";
    onUnload = "[""onUnload"",_this,""RscDisplayMain"",'GUI'] call (uinamespace getvariable 'BIS_fnc_initDisplay'); uiNamespace setVariable ['PC_Dialogs_sceneReadyAt', -1]";

    class ControlsBackground {
        // Background picture for a game launched without the 3D scene (-skipIntro).
        // Shown by default; the scene hides it every frame while it runs (fnc_initScene).
        class SUBCVAR(background) : RscPicture {
            idc = IDC_BACKGROUND;
            x = "safezoneX";
            y = "safezoneY";
            w = "safezoneW";
            h = "safezoneH";
            text = TEX(img1_co.paa);
        };
        // Opaque left side + soft fade over the 3D scene
        class SUBCVAR(leftSolid) : RscText {
            x = "safezoneX";
            y = MY(0);
            w = MW(640);
            h = MH(900);
            colorBackground[] = CO_BG;
        };
        class SUBCVAR(leftFade) : RscPicture {
            x = MX(640);
            y = MY(0);
            w = MW(240);
            h = MH(900);
            text = TEX(fade_left_ca.paa);
        };
        // Dark band behind the header, so the buttons stay readable over the scene
        class SUBCVAR(headerBg) : RscText {
            x = "safezoneX";
            y = MY(0);
            w = "safezoneW";
            h = MH(76);
            colorBackground[] = CO_BG_HEADER;
        };
        class SUBCVAR(headerLine) : RscText {
            x = "safezoneX";
            y = MY(76);
            w = "safezoneW";
            h = "pixelH";
            colorBackground[] = CO_LINE;
        };

        // Server rows: background, border, accent bar, texts and "join" picture
        #define SERVER_ROW(i,y0,color,tag,name,desc) \
            class SUBCVAR(DOUBLES(rowBg,i)) : RscText { \
                idc = IDC_ROW_BG(i); \
                x = MX(48); y = MY(y0); w = MW(544); h = MH(96); \
                colorBackground[] = CO_ROW; \
            }; \
            class SUBCVAR(DOUBLES(rowFrame,i)) : SUBCVAR(DOUBLES(rowBg,i)) { \
                idc = -1; \
                style = ST_FRAME; \
                colorBackground[] = CO_NONE; \
                colorText[] = CO_BORDER; \
            }; \
            class SUBCVAR(DOUBLES(rowAccent,i)) : RscText { \
                x = MX(68); y = MY(y0 + 18); w = MW(4); h = MH(60); \
                colorBackground[] = color; \
            }; \
            class SUBCVAR(DOUBLES(rowTag,i)) : RscText { \
                x = MX(88); y = MY(y0 + 14); w = MW(330); h = MH(20); \
                font = FONT_BOLD; sizeEx = MH(13); shadow = 0; \
                colorText[] = color; \
                text = SUBCSTRING(tag); \
            }; \
            class SUBCVAR(DOUBLES(rowName,i)) : SUBCVAR(DOUBLES(rowTag,i)) { \
                y = MY(y0 + 33); h = MH(30); \
                sizeEx = MH(24); \
                colorText[] = CO_WHITE; \
                text = SUBCSTRING(name); \
            }; \
            class SUBCVAR(DOUBLES(rowDesc,i)) : SUBCVAR(DOUBLES(rowTag,i)) { \
                y = MY(y0 + 62); h = MH(20); \
                font = FONT_REG; sizeEx = MH(15); \
                colorText[] = CO_MUTED; \
                text = SUBCSTRING(desc); \
            }; \
            class SUBCVAR(DOUBLES(rowJoin,i)) : RscPicture { \
                idc = IDC_ROW_JOIN(i); \
                x = MX(432); y = MY(y0 + 24); w = MW(140); h = MH(48); \
                text = TEX(btn_fill_ca.paa); \
                colorText[] = CO_BTN; \
            }; \
            class SUBCVAR(DOUBLES(rowJoinText,i)) : RscText { \
                x = MX(432); y = MY(y0 + 24); w = MW(140); h = MH(48); \
                style = ST_CENTER; font = FONT_BOLD; sizeEx = MH(16); shadow = 0; \
                colorText[] = CO_WHITE; \
                text = SUBCSTRING(join); \
            }; \
            /* "Last server" badge above the button, shown on the server joined last (fnc_onLoad) */ \
            class SUBCVAR(DOUBLES(rowLast,i)) : RscText { \
                idc = IDC_ROW_LAST(i); \
                x = MX(432); y = MY(y0 + 4); w = MW(140); h = MH(18); \
                style = ST_CENTER; font = FONT_BOLD; sizeEx = MH(11); shadow = 0; \
                colorText[] = CO_ACCENT; \
                text = SUBCSTRING(lastServer); \
            }

        SERVER_ROW(1,184,CO_ACCENT,tagMain,nameMain,descMain);

        // Player name panel (bottom right)
        class SUBCVAR(profileBg) : RscText {
            x = MX(1212);
            y = MY(798);
            w = MW(340);
            h = MH(66);
            colorBackground[] = CO_BG_PANEL;
        };
        class SUBCVAR(profileFrame) : SUBCVAR(profileBg) {
            style = ST_FRAME;
            colorBackground[] = CO_NONE;
            colorText[] = CO_BORDER;
        };
    };

    class Controls {
        delete Spotlight1;
        delete Spotlight2;
        delete Spotlight3;
        delete BackgroundSpotlightRight;
        delete BackgroundSpotlightLeft;
        delete BackgroundSpotlight;
        delete SpotlightNext;
        delete SpotlightPrev;

        // --- Header ---
        class SUBCVAR(logo) : RscPicture {
            x = MX(28);
            y = MY(2);
            w = MW(72);
            h = MH(72);
            style = ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            text = TEX(logo_ca.paa);
        };
        // Unit name, "COMPANY" in the accent color (BRAND_TEXT)
        class SUBCVAR(brand) : RscStructuredText {
            x = MX(96);
            y = MY(16);
            w = MW(700);
            h = MH(50);
            size = MH(42);
            text = BRAND_TEXT;
            shadow = 0;
            colorBackground[] = CO_NONE;
            class Attributes {
                font = FONT_BOLD;
                color = "#FFFFFF";
                align = "left";
                shadow = 0;
            };
        };

        // Vanilla actions, wired in fnc_onLoad (idc 6161 editor, 6162 mods, 6163 options, 6164 server browser, 6165 quit).
        // The profile is opened from the player name, bottom right.
        #define NAV_BUTTON(i,xpos,label) \
            class SUBCVAR(DOUBLES(nav,i)) : RscButton { \
                idc = 6160 + i; \
                x = MX(xpos); y = MY(16); w = MW(100); h = MH(44); \
                style = ST_CENTER; font = FONT_BOLD; sizeEx = MH(15); \
                text = SUBCSTRING(label); \
                BTN_FLAT(CO_MUTED); \
            }

        NAV_BUTTON(4,932,navServers);
        // Arsenal (dropdown: virtual arsenal, ACE arsenal), idc outside 6161-6165 (6166-6168 are taken)
        class SUBCVAR(navArsenal) : SUBCVAR(DOUBLES(nav,4)) {
            idc = IDC_NAV_ARSENAL;
            x = MX(1036);
            text = SUBCSTRING(navArsenal);
        };
        NAV_BUTTON(1,1140,navEditor);
        NAV_BUTTON(2,1244,navMods);
        NAV_BUTTON(3,1348,navOptions);
        NAV_BUTTON(5,1452,navQuit);

        // --- Left column ---
        // News panel: a simple HTML page from the website (NEWS_URL), loaded by fnc_onLoad.
        // Arma only renders basic HTML (h1-h6, p, br, b, a): the look comes from here, not from the page.
        class SUBCVAR(newsLabel) : RscText {
            idc = IDC_NEWS_LABEL;
            x = MX(42);
            y = MY(316);
            w = MW(560);
            h = MH(20);
            font = FONT_BOLD;
            sizeEx = MH(13);
            shadow = 0;
            colorText[] = CO_ACCENT;
            text = SUBCSTRING(newsLabel);
        };
        class SUBCVAR(news) : RscHTML {
            idc = IDC_NEWS;
            type = 9;
            style = 0;
            x = MX(48);
            y = MY(340);
            w = MW(544);
            h = MH(474);
            shadow = 0;
            colorBackground[] = CO_NONE;
            colorText[] = CO_TEXT;
            colorBold[] = CO_ACCENT;
            colorLink[] = CO_ACCENT;
            colorLinkActive[] = CO_WHITE;
            sizeEx = MH(16);
            #define NEWS_TAG(tag,tagFont,tagSize,tagAlign) \
                class tag { \
                    font = tagFont; \
                    fontBold = FONT_BOLD; \
                    sizeEx = MH(tagSize); \
                    align = tagAlign; \
                }
            // Titles in bold, like the rest of the menu
            NEWS_TAG(H1,FONT_BOLD,26,"left");
            NEWS_TAG(H2,FONT_BOLD,20,"left");
            NEWS_TAG(H3,FONT_BOLD,18,"left");
            NEWS_TAG(H4,FONT_BOLD,16,"left");
            NEWS_TAG(H5,FONT_REG,16,"left");
            NEWS_TAG(H6,FONT_REG,16,"left");
            NEWS_TAG(P,FONT_REG,16,"left");
        };
        // Shown instead of the news when the page cannot be loaded (no internet, site down)
        class SUBCVAR(newsFallback) : RscText {
            idc = IDC_NEWS_FALLBACK;
            style = ST_MULTI;
            x = MX(42);
            y = MY(340);
            w = MW(560);
            h = MH(60);
            font = FONT_REG;
            sizeEx = MH(16);
            shadow = 0;
            colorText[] = CO_MUTED;
            text = SUBCSTRING(newsFallback);
        };

        // Tagline ("ashes" highlighted in the accent color), text set by fnc_onLoad from the stringtable
        class SUBCVAR(tagline) : RscStructuredText {
            idc = IDC_TAGLINE;
            x = MX(42);
            y = MY(92);
            w = MW(600);
            h = MH(38);
            size = MH(26);
            text = "";
            shadow = 0;
            colorBackground[] = CO_NONE;
            class Attributes {
                font = FONT_BOLD;
                color = "#FFFFFF";
                align = "left";
                shadow = 0;
            };
        };
        class SUBCVAR(deploy) : RscText {
            x = MX(42);
            y = MY(136);
            w = MW(190);
            h = MH(32);
            font = FONT_BOLD;
            sizeEx = MH(25);
            shadow = 0;
            colorText[] = CO_WHITE;
            text = SUBCSTRING(deploy);
        };
        class SUBCVAR(deploySub) : RscText {
            x = MX(292);
            y = MY(141);
            w = MW(300);
            h = MH(28);
            style = ST_RIGHT;
            font = FONT_REG;
            sizeEx = MH(16);
            shadow = 0;
            colorText[] = CO_MUTED;
            text = SUBCSTRING(deploySub);
        };

        // Clickable server rows: the whole row is the button (on top of the row background)
        #define ROW_BUTTON(i,y0) \
            class SUBCVAR(DOUBLES(rowButton,i)) : RscButton { \
                idc = IDC_ROW_BUTTON(i); \
                x = MX(48); y = MY(y0); w = MW(544); h = MH(96); \
                text = ""; \
                tooltip = ""; \
                BTN_FLAT(CO_NONE); \
            }

        ROW_BUTTON(1,184);

        // Footer links: buttons with "url", like the vanilla main menu ("Unit" button). fnc_onLoad also sets the url
        // by script (ctrlSetURL), adds the hover color and logs each click in the RPT.
        #define LINK_BUTTON(i,xpos,width,label,linkColor,linkUrl) \
            class SUBCVAR(DOUBLES(link,i)) : RscButton { \
                idc = 6180 + i; \
                x = MX(xpos); y = MY(846); w = MW(width); h = MH(26); \
                style = ST_LEFT; font = FONT_BOLD; sizeEx = MH(14); \
                text = SUBCSTRING(label); \
                url = linkUrl; \
                tooltip = linkUrl; \
                onButtonClick = ""; \
                BTN_FLAT(linkColor); \
            }

        LINK_BUTTON(1,43,80,linkDiscord,CO_DISCORD,"https://discord.gg/QNSgQCd76q");
        LINK_BUTTON(2,129,80,linkSite,CO_MUTED,"https://phoenix-company.fr");

        // Options menu (opened by the OPTIONS button): one entry per vanilla options screen, hidden by default
        class SUBCVAR(optionsBg) : RscText {
            idc = IDC_OPTIONS_BG;
            x = MX(1328);
            y = MY(76);
            w = MW(140);
            h = MH(176);
            colorBackground[] = CO_BG_HEADER;
        };
        #define OPTION_BUTTON(i,label) \
            class SUBCVAR(DOUBLES(option,i)) : RscButton { \
                idc = IDC_OPTIONS_BG + i; \
                x = MX(1328); y = MY(76 + 4 + (i - 1) * 42); w = MW(140); h = MH(42); \
                style = ST_CENTER; font = FONT_BOLD; sizeEx = MH(15); \
                text = SUBCSTRING(label); \
                BTN_FLAT(CO_MUTED); \
            }

        OPTION_BUTTON(1,optionsVideo);
        OPTION_BUTTON(2,optionsAudio);
        OPTION_BUTTON(3,optionsControls);
        OPTION_BUTTON(4,optionsGame);

        // Arsenal dropdown (opened by the ARSENAL button), hidden by default. The ACE entry only shows with ACE.
        class SUBCVAR(arsenalBg) : SUBCVAR(optionsBg) {
            idc = IDC_ARSENAL_BG;
            x = MX(1016);
            w = MW(160);
            h = MH(92);
        };
        #define ARSENAL_BUTTON(i,label) \
            class SUBCVAR(DOUBLES(arsenal,i)) : RscButton { \
                idc = IDC_ARSENAL_BG + i; \
                x = MX(1016); y = MY(76 + 4 + (i - 1) * 42); w = MW(160); h = MH(42); \
                style = ST_CENTER; font = FONT_BOLD; sizeEx = MH(15); \
                text = SUBCSTRING(label); \
                BTN_FLAT(CO_MUTED); \
            }

        ARSENAL_BUTTON(1,arsenalVirtual);
        ARSENAL_BUTTON(2,arsenalAce);

        class SUBCVAR(version) : RscText {
            idc = IDC_VERSION;
            x = MX(392);
            y = MY(846);
            w = MW(200);
            h = MH(26);
            style = ST_RIGHT;
            font = FONT_REG;
            sizeEx = MH(14);
            shadow = 0;
            colorText[] = CO_DIM;
            text = "";
        };

        // --- Right: player name (opens the vanilla profile screen) ---
        class SUBCVAR(profileName) : RscText {
            idc = IDC_PROFILE_NAME;
            x = MX(1234);
            y = MY(810);
            w = MW(300);
            h = MH(42);
            font = FONT_BOLD;
            sizeEx = MH(26);
            shadow = 0;
            colorText[] = CO_WHITE;
            text = "";
        };
        class SUBCVAR(profileHint) : RscText {
            x = MX(1212);
            y = MY(804);
            w = MW(326);
            h = MH(18);
            style = ST_RIGHT;
            font = FONT_BOLD;
            sizeEx = MH(12);
            shadow = 0;
            colorText[] = CO_MUTED;
            text = SUBCSTRING(profileHint);
        };
        // Music bar, above the player name panel: current track, play / pause, next track (fnc_menuMusic).
        // Icons are white shapes tinted with colorText; the buttons over them are transparent.
        class SUBCVAR(musicBg) : RscText {
            x = MX(1212);
            y = MY(748);
            w = MW(340);
            h = MH(42);
            colorBackground[] = CO_BG_PANEL;
        };
        class SUBCVAR(musicFrame) : SUBCVAR(musicBg) {
            style = ST_FRAME;
            colorBackground[] = CO_NONE;
            colorText[] = CO_BORDER;
        };
        // Track title in a clipping group: a title too long scrolls inside it (fnc_musicMarquee)
        class SUBCVAR(musicTitleGroup) : RscControlsGroupNoScrollbars {
            idc = IDC_MUSIC_TITLE_GROUP;
            x = MX(1226);
            y = MY(748);
            w = MW(222);
            h = MH(42);
            class Controls {
                class SUBCVAR(musicTitle) : RscText {
                    idc = IDC_MUSIC_TITLE;
                    x = 0;
                    y = 0;
                    w = MW(222);
                    h = MH(42);
                    font = FONT_REG;
                    sizeEx = MH(14);
                    shadow = 0;
                    colorText[] = CO_MUTED;
                    text = "";
                };
            };
        };
        class SUBCVAR(musicToggleIcon) : RscPicture {
            idc = IDC_MUSIC_ICON;
            x = MX(1468);
            y = MY(759);
            w = MW(20);
            h = MH(20);
            style = ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            text = TEX(icon_pause_ca.paa);
            colorText[] = CO_MUTED;
        };
        class SUBCVAR(musicSkipIcon) : SUBCVAR(musicToggleIcon) {
            idc = IDC_MUSIC_SKIP_ICON;
            x = MX(1514);
            text = TEX(icon_next_ca.paa);
        };
        class SUBCVAR(musicToggle) : RscButton {
            idc = IDC_MUSIC;
            x = MX(1458);
            y = MY(749);
            w = MW(40);
            h = MH(40);
            text = "";
            BTN_FLAT(CO_NONE);
        };
        class SUBCVAR(musicSkip) : SUBCVAR(musicToggle) {
            idc = IDC_MUSIC_SKIP;
            x = MX(1504);
        };

        // The whole name panel opens the vanilla profile screen (fnc_onLoad)
        class SUBCVAR(profileButton) : RscButton {
            idc = IDC_PROFILE_BUTTON;
            x = MX(1212);
            y = MY(798);
            w = MW(340);
            h = MH(66);
            text = "";
            colorText[] = CO_NONE;
            colorDisabled[] = CO_NONE;
            colorBackground[] = CO_NONE;
            colorBackgroundActive[] = { 1, 1, 1, 0.05 };
            colorBackgroundDisabled[] = CO_NONE;
            colorFocused[] = { 1, 1, 1, 0.05 };
            colorShadow[] = CO_NONE;
            colorBorder[] = CO_NONE;
            shadow = 0;
            borderSize = 0;
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
        };

        // --- Opening sequence (fnc_introTick): black screen, logo + title, then the menu appears ---
        // Last in the list so they are drawn over everything
        class SUBCVAR(introBlack) : RscText {
            idc = IDC_INTRO_BLACK;
            x = "safezoneX";
            y = "safezoneY";
            w = "safezoneW";
            h = "safezoneH";
            colorBackground[] = { 0, 0, 0, 1 };
        };
        class SUBCVAR(introLogo) : RscPicture {
            idc = IDC_INTRO_LOGO;
            x = MX(760);
            y = MY(300);
            w = MW(80);
            h = MH(80);
            style = ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            text = TEX(logo_ca.paa);
        };
        class SUBCVAR(introTitle) : RscStructuredText {
            idc = IDC_INTRO_TITLE;
            x = MX(300);
            y = MY(440);
            w = MW(1000);
            h = MH(80);
            size = MH(56);
            text = BRAND_TEXT;
            shadow = 0;
            colorBackground[] = CO_NONE;
            class Attributes {
                font = FONT_BOLD;
                color = "#FFFFFF";
                align = "center";
                shadow = 0;
            };
        };
        class SUBCVAR(introLine) : RscText {
            idc = IDC_INTRO_LINE;
            x = MX(800);
            y = MY(526);
            w = MW(0);
            h = MH(3);
            colorBackground[] = CO_ACCENT;
        };
    };
};
