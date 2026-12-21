/*
    Fonksiyon: RTI_fnc_target
    Çalışma yeri: İstemci

    Test / teşhis araçlarının hedef nesnesi. Zeus ekranında cursorObject BOŞ döner; bu yüzden sırayla:
      1) Zeus'ta seçili ilk nesne (tıklayıp seç)
      2) Zeus'ta farenin üstünde olduğu nesne
      3) cursorObject (nişangah / normal görüş)
      4) bindiğin araç

    Parametreler: yok
    Dönüş: OBJECT (bulunamazsa objNull)
*/

private _zeus = objNull;

if (!isNull curatorCamera) then {
    private _sel = (curatorSelected select 0) select {!isNull _x};

    if (_sel isNotEqualTo []) then {
        _zeus = _sel select 0;
    } else {
        private _over = curatorMouseOver;
        if ((_over param [0, ""]) isEqualTo "OBJECT") then {_zeus = _over param [1, objNull]};
    };
};

if (!isNull _zeus) exitWith {_zeus};
if (!isNull cursorObject) exitWith {cursorObject};
if ((vehicle player) isNotEqualTo player) exitWith {vehicle player};

objNull
