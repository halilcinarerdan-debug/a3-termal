// ============================================================================
//  RTI - Gercekci Termal (tek PBO: rti_main)
//  Moduller: core (cekirdek), flash (namlu alevi), tiparam (termal goruntu)
//  NOT: config.cpp'yi ASCII tut (Mikero rapify / HEMTT icin en guvenlisi).
//  RHS / CUP / ACE bagimliligi yok.
// ============================================================================

class CfgPatches
{
    class rti_main
    {
        name = "RTI - Gercekci Termal";
        author = "RTI";
        url = "";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.08;
        requiredAddons[] = {"A3_Data_F", "cba_main"};
        version = 1.13;
        versionStr = "1.1.3";
        versionAr[] = {1,1,3};
    };
};

class CfgFunctions
{
    class RTI
    {
        tag = "RTI";

        // Cekirdek: yetenek tespiti, palet kutbu, zorlama (Zeus), teshis
        #include "core\CfgFunctions.hpp"

        // Kendi namlu alevim: tek karelik bant / tum goruntu parlamasi + geri tepme bulanikligi
        #include "flash\CfgFunctions.hpp"

        // Termal goruntu: sicak hedef vurgusu, isleme cozunurlugu, termalde cimen
        #include "tiparam\CfgFunctions.hpp"
    };
};

// CBA XEH: tum makinelerde (sunucu, istemci, HC) mod yuklenince calisir.
class Extended_PreInit_EventHandlers
{
    class rti_main
    {
        init = "call compile preprocessFileLineNumbers '\z\rti\addons\main\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers
{
    class rti_main
    {
        init = "call compile preprocessFileLineNumbers '\z\rti\addons\main\XEH_postInit.sqf'";
    };
};
