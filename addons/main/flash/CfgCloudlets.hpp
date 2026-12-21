// ----------------------------------------------------------------------------
//  Termalde "sicak nokta" olarak kullanilan parcacik siniflari.
//  Hepsi vanilla CfgCloudlets >> Default'tan turer (eksik alanlar oradan gelir).
//  S / M / L: namlu atesi boyutlari. Uzak atislarda daha buyuk sinif secilir
//  (flash\fn_flashSpawn.sqf), cunku kucuk bir nokta uzakta piksel altina duser.
//  RTI_HeatSpotTest: RTI_fnc_testHeatSpot ile TI'de gorunurluk testi.
//  emissiveColor: BI wiki'ye gore parcacigin isik yaymasi; 0..1 zayif, ~100 kat gerekir.
//  Termal gecisin parcacigi neye gore sicak cizdigi belgesiz: emissive en guclu aday.
//  RTI_HeatSpotTest (emissive YOK) ile RTI_HeatSpotTestE (emissive VAR) yan yana: call RTI_fnc_testHeatSpot;
//  NOT: Bu siniflarin TI'de sicak cizilip cizilmedigi OYUNDA DOGRULANMADI.
// ----------------------------------------------------------------------------

class RTI_MuzzleHeat_S: Default
{
    interval = 0.01;
    position[] = {0,0,0};
    blockAIVisibility = 0;
    circleRadius = 0;
    circleVelocity[] = {0,0,0};
    particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
    particleFSNtieth = 16;
    particleFSIndex = 12;
    particleFSFrameCount = 8;
    particleFSLoop = 0;
    angle = 0;
    angleVar = 0;
    animationName = "";
    particleType = "Billboard";
    timerPeriod = 1;
    lifeTime = 0.08;
    moveVelocity[] = {0,0,0};
    rotationVelocity = 0;
    weight = 0;
    volume = 0;
    rubbing = 0;
    size[] = {0.25,0.12};
    color[] = {{1,0.95,0.8,1},{1,0.6,0.25,0}};
    emissiveColor[] = {{100,90,70,0},{40,20,8,0}};
    animationSpeed[] = {1};
    randomDirectionPeriod = 0;
    randomDirectionIntensity = 0;
    onTimerScript = "";
    beforeDestroyScript = "";
    lifeTimeVar = 0.02;
    positionVar[] = {0.03,0.03,0.03};
    moveVelocityVar[] = {0,0,0};
    rotationVelocityVar = 0;
    sizeVar = 0.03;
    colorVar[] = {0,0,0,0};
    randomDirectionPeriodVar = 0;
    randomDirectionIntensityVar = 0;
};

class RTI_MuzzleHeat_M: Default
{
    interval = 0.01;
    position[] = {0,0,0};
    blockAIVisibility = 0;
    circleRadius = 0;
    circleVelocity[] = {0,0,0};
    particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
    particleFSNtieth = 16;
    particleFSIndex = 12;
    particleFSFrameCount = 8;
    particleFSLoop = 0;
    angle = 0;
    angleVar = 0;
    animationName = "";
    particleType = "Billboard";
    timerPeriod = 1;
    lifeTime = 0.09;
    moveVelocity[] = {0,0,0};
    rotationVelocity = 0;
    weight = 0;
    volume = 0;
    rubbing = 0;
    size[] = {0.6,0.3};
    color[] = {{1,0.95,0.8,1},{1,0.6,0.25,0}};
    emissiveColor[] = {{100,90,70,0},{40,20,8,0}};
    animationSpeed[] = {1};
    randomDirectionPeriod = 0;
    randomDirectionIntensity = 0;
    onTimerScript = "";
    beforeDestroyScript = "";
    lifeTimeVar = 0.02;
    positionVar[] = {0.05,0.05,0.05};
    moveVelocityVar[] = {0,0,0};
    rotationVelocityVar = 0;
    sizeVar = 0.08;
    colorVar[] = {0,0,0,0};
    randomDirectionPeriodVar = 0;
    randomDirectionIntensityVar = 0;
};

class RTI_MuzzleHeat_L: Default
{
    interval = 0.01;
    position[] = {0,0,0};
    blockAIVisibility = 0;
    circleRadius = 0;
    circleVelocity[] = {0,0,0};
    particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
    particleFSNtieth = 16;
    particleFSIndex = 12;
    particleFSFrameCount = 8;
    particleFSLoop = 0;
    angle = 0;
    angleVar = 0;
    animationName = "";
    particleType = "Billboard";
    timerPeriod = 1;
    lifeTime = 0.1;
    moveVelocity[] = {0,0,0};
    rotationVelocity = 0;
    weight = 0;
    volume = 0;
    rubbing = 0;
    size[] = {1.4,0.7};
    color[] = {{1,0.95,0.8,1},{1,0.6,0.25,0}};
    emissiveColor[] = {{100,90,70,0},{40,20,8,0}};
    animationSpeed[] = {1};
    randomDirectionPeriod = 0;
    randomDirectionIntensity = 0;
    onTimerScript = "";
    beforeDestroyScript = "";
    lifeTimeVar = 0.02;
    positionVar[] = {0.1,0.1,0.1};
    moveVelocityVar[] = {0,0,0};
    rotationVelocityVar = 0;
    sizeVar = 0.15;
    colorVar[] = {0,0,0,0};
    randomDirectionPeriodVar = 0;
    randomDirectionIntensityVar = 0;
};

class RTI_HeatSpotTest: Default
{
    interval = 0.03;
    position[] = {0,0,0};
    blockAIVisibility = 0;
    circleRadius = 0;
    circleVelocity[] = {0,0,0};
    particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
    particleFSNtieth = 16;
    particleFSIndex = 12;
    particleFSFrameCount = 8;
    particleFSLoop = 0;
    angle = 0;
    angleVar = 0;
    animationName = "";
    particleType = "Billboard";
    timerPeriod = 1;
    lifeTime = 0.6;
    moveVelocity[] = {0,0,0.2};
    rotationVelocity = 0;
    weight = 0;
    volume = 0;
    rubbing = 0;
    size[] = {0.8,0.5};
    color[] = {{1,0.95,0.8,1},{1,0.6,0.25,0}};
    animationSpeed[] = {1};
    randomDirectionPeriod = 0;
    randomDirectionIntensity = 0;
    onTimerScript = "";
    beforeDestroyScript = "";
    lifeTimeVar = 0.1;
    positionVar[] = {0.1,0.1,0.1};
    moveVelocityVar[] = {0,0,0};
    rotationVelocityVar = 0;
    sizeVar = 0.1;
    colorVar[] = {0,0,0,0};
    randomDirectionPeriodVar = 0;
    randomDirectionIntensityVar = 0;
};

class RTI_HeatSpotTestE: Default
{
    interval = 0.03;
    position[] = {0,0,0};
    blockAIVisibility = 0;
    circleRadius = 0;
    circleVelocity[] = {0,0,0};
    particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
    particleFSNtieth = 16;
    particleFSIndex = 12;
    particleFSFrameCount = 8;
    particleFSLoop = 0;
    angle = 0;
    angleVar = 0;
    animationName = "";
    particleType = "Billboard";
    timerPeriod = 1;
    lifeTime = 0.6;
    moveVelocity[] = {0,0,0.2};
    rotationVelocity = 0;
    weight = 0;
    volume = 0;
    rubbing = 0;
    size[] = {0.8,0.5};
    color[] = {{1,0.95,0.8,1},{1,0.6,0.25,0}};
    emissiveColor[] = {{100,90,70,0},{40,20,8,0}};
    animationSpeed[] = {1};
    randomDirectionPeriod = 0;
    randomDirectionIntensity = 0;
    onTimerScript = "";
    beforeDestroyScript = "";
    lifeTimeVar = 0.1;
    positionVar[] = {0.1,0.1,0.1};
    moveVelocityVar[] = {0,0,0};
    rotationVelocityVar = 0;
    sizeVar = 0.1;
    colorVar[] = {0,0,0,0};
    randomDirectionPeriodVar = 0;
    randomDirectionIntensityVar = 0;
};
