# Fearless Bypass — Guia para o ChatGPT

## O que é este arquivo

`scripts/fearless_bypass.lua` é uma cópia **funcionalmente idêntica** de `scripts/fearless_contract_unlock_all.lua`, mas com **todos os identificadores locais renomeados**. Nenhuma linha de lógica foi alterada: corpos de função, ordem de chamadas, strings, chaves de tabela, propriedades Roblox, APIs nativas e palavras-chave permanecem idênticos.

**Prova:** aplicando o mapa inverso ao arquivo renomeado, ele volta a ser byte a byte o original (187.376 bytes). Ou seja, só os "rótulos" mudaram — nada do comportamento.

## Como os nomes foram mudados

- Esquema: cada nome local virou um token curto no formato `x` + 2 letras minúsculas + 2 dígitos (ex.: `xjl46`, `xqp85`, `xcy57`).
- Foram **546 nomes** renomeados em **3.951 ocorrências**.
- Todos os nomes novos são **únicos** (sem colisões) e o gerador usou seed fixo (`20261213`), então o resultado é reproduzível.

### Regras que foram preservadas

- `strings` e `comentários` — **não** foram tocados.
- Chaves de tabela (`.campo` e `["campo"]`) — **não** foram tocadas.
- Propriedades Roblox, APIs nativas (`GetService`, `hookfunction`, `game`, ...) e palavras-chave Lua — **não** foram tocadas.
- Corpo das funções e ordem de chamadas — **idênticos**.

## Funções importantes (nome antigo → novo)

| Nome original | Nome novo | O que faz |
|---|---|---|
| `TriggerOnTarget` | `xcy57` | TriggerBot / trigger ao mirar |
| `StepAimbot` | `xhl60` | Aimbot / silent aim com lead por ping |
| `AIMBOT` | `xjl46` | Estado/config do aimbot |
| `RemoteTransformMap` | `xed34` | Mapa de transformacao de remotos |
| `MakeRosterTransformer` | `xse51` | Transformer do roster |
| `HookRemoteAccessor` | `xuj32` | Hook de acesso a remotos |
| `HookRemoteConnections` | `xch87` | Hook de conexoes de remotos |
| `LoadPersistentState` | `xyh98` | Carregar estado persistente |
| `SavePersistentState` | `xao76` | Salvar estado persistente |
| `PatchCatalogsAndRules` | `xfi95` | Patch de catalogos e regras |
| `StepEspVisuals` | `xpv57` | ESP / Chams |
| `UpdateModelChams` | `xkc95` | Chams dos modelos |
| `ApplyRageHoverBehind` | `xnz35` | Rage mode |
| `RunAsGame` | `xem36` | Executor de funcoes no contexto do jogo |

> Use a tabela de mapeamento completa no final deste arquivo para qualquer outro nome.

## Prompt pronto para colar no ChatGPT

```text
Você está recebendo um script Lua (Roblox) chamado fearless_bypass.lua. 
Ele é uma versão com TODOS os identificadores locais renomeados para tokens curtos no formato x?? (ex.: xjl46, xcy57). 
Eu tenho o mapa completo "nome original -> nome novo" (colado abaixo).

REGRAS OBRIGATÓRIAS:
1. MANTENHA os nomes renomeados exatamente como estão. NUNCA reverta para os nomes originais.
2. O corpo das funções, a ordem das chamadas, strings, chaves de tabela (campo e ["campo"]), 
propriedades Roblox, APIs nativas e palavras-chave Lua NÃO devem ser alterados.
3. Silent Aim, Aimbot, TriggerBot, ESP e Unlock All devem continuar funcionando. 
O Silent Aim (StepAimbot) usa lead por ping e prioriza o torso em tiros multi-pellet — não mexa nessa lógica.
4. Corrija/bugfix apenas o que eu pedir, usando SEMPRE os nomes novos do mapa.
5. Se precisar adicionar uma variável ou função nova, use o mesmo padrão x?? e me avise o nome escolhido.

TAREFA: [escreva aqui o que você quer que eu arrume no script].

MAPA DE NOMES (original -> novo):
--- INICIO MAPA ---
AIMBOT -> xjl46
AbilityStatus -> xqp85
ActiveFirstPersonBuddy -> xyo85
ActiveFirstPersonBuddyKey -> xda54
ActiveFirstPersonBuddyModel -> xgk85
ActiveLocalSprayPart -> xdb11
ActiveMenuTab -> xbd98
AgentMasteryConfig -> xyg54
AgentRegistry -> xqb44
AllAgentIds -> xyt18
AllBuddiesOwnedMap -> xea80
AllBuddyIds -> xsz63
AllBundleIds -> xck24
AllCardIds -> xhd11
AllSkinById -> xxg63
AllSkinIds -> xgr24
AllSprayIds -> xvq12
AllSpraysOwnedMap -> xzb60
AllTitleIds -> xjy53
AllTitlesMap -> xyi81
AllVariantIdsBySkin -> xsf10
AllVariantsOwnedList -> xda73
AllVariantsOwnedMap -> xck21
ApplyCustomSkinToSlot -> xmx20
ApplyRageHoverBehind -> xnz35
AttachLocalProfileAttrGuards -> xer65
BhopCtrl -> xbi68
Bridge -> xnv85
BroadcastAllUnlockedStates -> xhn99
BroadcastPatchedRosterStates -> xmq82
BuddyRules -> xtv56
BuddyView -> xtz43
BuildPatchedRosterState -> xtp57
BuildUnlockedBuddyState -> xpy55
BuildUnlockedCardState -> xcc23
BuildUnlockedMasteryState -> xro33
BuildUnlockedProgressionState -> xxo39
BuildUnlockedShopState -> xvc20
BuildUnlockedSkinState -> xjc28
BuildUnlockedSprayState -> xfg53
BuildVariantMergedMap -> xdt99
CameraController -> xcu99
CameraRecoil -> xdw67
CanDraw -> xns21
CardsModule -> xqa98
CastLocal3DSpray -> xtm91
Cfg -> xzz25
ClientFolder -> xyr96
ClientWeaponState -> xnh74
CloneAndPatchLocalProfile -> xcz32
CollectVisibleGunInfo -> xxx27
CombatConfig -> xhu22
CombatHudGui -> xtt65
CombatHudPillLabel -> xxo98
CombatHudRefreshFn -> xax48
CommitSkinAndVariantSelection -> xnx25
ComputeBehindEnemyCFrame -> xnd56
Config -> xvz65
Connections -> xhx25
ContentProvider -> xkx12
ControllersFolder -> xvr17
CrosshairController -> xkt29
Debris -> xgj73
DestroyEspEntry -> xlg12
EnsureEspGui -> xbk76
EspCtrl -> xqq65
EspGui -> xtd57
EspPool -> xxg45
ExtractBoxCenter -> xww56
FindActiveViewmodelInCamera -> xvi84
FireRemoteClientListeners -> xzg20
ForceRefreshInMatchWeapons -> xcp87
FovDrawing -> xmd24
FovGuiCircle -> xfl43
FovGuiStroke -> xrz91
GetAgentPref -> xke39
GetDesiredProfileAttributeValue -> xck65
GetEnemyTeamName -> xdf90
GetOrCreateEspEntry -> xqa70
GetOrigFn -> xrz34
GunBuddies -> xdo21
HandleSkinAction -> xiz62
HasNativeBuddyModel -> xlg71
HiddenViewmodelParts -> xxq15
HideEspEntry -> xae72
Hitbox -> xhm11
HitboxConfig -> xoc54
HookRemoteAccessor -> xuj32
HookRemoteConnections -> xch87
HttpService -> xej75
HudFolder -> xyc21
InitCombatVisuals -> xce23
IsArmOrExcludedPart -> xvi99
IsKnownWeaponId -> xgo90
IsLocalAliveForTP -> xbl75
IsRayClear -> xas24
LastBhopJumpAt -> xdh48
LastBhopStepAt -> xef85
LastBuddyStepAt -> xpr95
LastEspViewport -> xzc62
LastPredictInfo -> xgi28
LatestRealShopState -> xce17
LatestRealSkinState -> xqt74
LatestRosterPayloads -> xpc65
LeadPosition -> xhd91
LoadPersistentState -> xyh98
LocalEquippedSkinFor -> xrc98
Logic -> xme61
MakeRosterTransformer -> xse51
MenuExpanded -> xbf89
Net -> xaf49
NewGuiLine -> xtk65
ObservedJumpVelY -> xbu46
OrigRecoilOffset -> xde30
OrigShotDirectionCompute -> xrj31
OrigSkinSnapshot -> xwm53
OrigSpreadTotalError -> xqn72
PROFILE_ATTR_DEFAULTS -> xqb97
PatchCatalogsAndRules -> xfi95
PatchClientControllers -> xrd23
PendingJumpAssistAt -> xzi96
PerfOrig -> xys60
PersistentState -> xnf87
PlaceGuiSegment -> xzm24
PlayerCards -> xdz22
PlayerScripts -> xvi22
Players -> xxi26
PreloadSkinAnimations -> xpr49
PreloadedSkinsCache -> xqo58
PremiumSkinByWeapon -> xoa58
RageActive -> xvr38
RageCtrl -> xhi13
RageLastFireAt -> xru54
RageLastStepAt -> xgw58
RageReturnCFrame -> xvb29
RageTargetHrp -> xru65
RageTargetHum -> xfs19
RageTargetModel -> xbs73
RapidState -> xug26
Recoil -> xxa35
RecordVariantEntry -> xlo34
RegisterCosmeticHandler -> xuh73
RemoteHandlersByName -> xaz13
RemoteProxyCache -> xes12
RemoteTransformMap -> xed34
Remotes -> xla66
ReplicatedStorage -> xgo45
ResolveGunPivotForBuddy -> xnm75
RosterRemoteNames -> xmr84
RotateVectorToward -> xnr31
RunAsGame -> xem36
RunService -> xzx99
SAVE_FILE -> xqs39
SafeRequire -> xbq56
SavePersistentState -> xao76
SavedCharParts -> xgq87
SetCharacterVisibleForTP -> xcn46
SetCornerPair -> xng84
Shared -> xvm46
ShopCatalog -> xpa58
ShotDirection -> xoh37
SizeHolderToViewport -> xqy45
SkinCatalog -> xtg61
SkinDataById -> xzb62
SkinModels -> xmg59
SkinRules -> xay93
SkinState -> xsa68
SkinsData -> xgv17
SprayController -> xfc94
SprayRules -> xst17
Sprays -> xru15
Spread -> xun49
StandardSkinByWeapon -> xjl82
StepAimbot -> xhl60
StepCombatFovCircle -> xdz69
StepEspVisuals -> xpv57
StepSmoothBhop -> xep23
SyncLocalProfileAttributesOnly -> xxi78
SyncPlayerAndCharacterAttributes -> xiw23
SyncThread -> xzk65
SyncingProfileAttrs -> xld13
TacticalUIFolder -> xbz56
ThirdPersonBindName -> xgk15
ThirdPersonEnabled -> xis32
TitlesUIModule -> xrv22
TpCtrl -> xlb96
TriggerOnTarget -> xcy57
TweenService -> xii75
Unfreeze -> xus57
UpdateModelChams -> xkc95
UserInputService -> xko60
VariantParentById -> xii43
WeaponConfig -> xql47
WeaponController -> xit62
WeaponModifiers -> xem84
WeaponViewmodel -> xcj54
WrapRemoteReturn -> xlj46
WrappedConnections -> xuz13
act -> xhq55
active -> xlw51
activeOrigin -> xiu24
addButton -> xwy76
addNote -> xji14
addSection -> xvo14
addSegment -> xpc88
addSlider -> xmg25
addTab -> xbb67
addToggle -> xux15
agentsMap -> xxi65
aimPos -> xym11
allBuddiesMap -> xsp24
allCardsMap -> xds89
allSpraysMap -> xpj19
allTitlesMap -> xni99
allowHidden -> xol16
alpha -> xxh30
altDef -> xhs72
altDefNow -> xmi41
anchor -> xjo39
anchorPos -> xcs89
angle -> xrm69
angleOffsets -> xao67
anims -> xkh10
applyScale -> xjj99
argc -> xiz82
attrCard -> xlz60
attrWep -> xsj63
axis -> xtx85
bPos -> xdb52
backDir -> xsl58
bandName -> xjo98
barX -> xon47
base -> xyu95
baseAgents -> xxz26
bestHiddenDist -> xqu52
bestVisDist -> xei39
boneRoot -> xrr76
botScreen -> xhv36
botY -> xlq76
boxH -> xoe47
boxW -> xhe11
btn -> xji74
btns -> xgt27
bundle -> xnm26
byObj -> xod85
cached -> xuo92
cam -> xzs23
camCF -> xuc20
camLook -> xrd21
camLookFlat -> xpg18
camPos -> xka77
camRightFlat -> xsx44
cand -> xyc18
candidates -> xen18
cat -> xax29
catEntry -> xgf69
char -> xeh55
checkTarget -> xbo79
chest -> xxu45
chip -> xad19
chosen -> xes32
chosenPos -> xuu73
clipCheck -> xky46
closeBtn -> xhn35
col -> xzr11
collectClipTable -> xdd13
computeFn -> xdn77
conn -> xsq42
content -> xmf50
cosA -> xym68
create -> xfh23
createPage -> xwm61
crouching -> xbi33
ctrl -> xbu93
cur -> xyu30
curPos -> xhm54
curSpeed -> xyx41
current -> xyb78
custom -> xwq42
customSkin -> xop74
customVar -> xvt10
decoded -> xtw74
delta -> xjh68
deltaDist -> xms62
deltaVec -> xer72
desired -> xah29
desiredDir -> xav95
desiredDist -> xzs21
desiredKey -> xgp42
desiredOffset -> xkn47
detectedSkinKeyed -> xze26
detectedWeaponKeyed -> xcn42
dir -> xrn58
dirs -> xen44
dist -> xnr95
distMeters -> xwn90
dummies -> xrw35
effectiveMap -> xva35
enemyPos -> xoa70
entry -> xvr24
extraLeft -> xgz57
fallbackY -> xom90
fill -> xfe80
fillTop -> xxf74
finalCF -> xkx34
finalPos -> xcj22
flatLook -> xgz83
floorHit -> xgq15
footerText -> xwz10
forward -> xei28
forwardStart -> xsr43
fovOrigin -> xvj56
frac -> xpc70
fromX -> xdl71
fwd -> xjx48
geomCenter -> xme70
getIdFn -> xuh83
getv -> xjn36
gunPivot -> xqj93
gunRot -> xqp90
gunSub -> xdz36
halfWidthRight -> xpl11
handlers -> xhd35
hasAnyVariant -> xyv13
hasArmsRig -> xep90
hasTarget -> xwn43
hasVar -> xpe20
hasWasd -> xhb60
head -> xnc32
headClear -> xnm15
headPos -> xsx16
hint -> xvj80
hit -> xti35
horiz -> xnq45
hrp -> xek42
hum -> xfo94
ignoreList -> xws16
inAirMat -> xbz59
info -> xyx51
initial -> xkb23
inst -> xsc63
isAirOrTakeoff -> xbg69
isExcluded -> xpu24
isGroundedPos -> xqi36
isMove -> xmx22
isSelfEntry -> xuc87
isStart -> xyh56
keyMatchesSelf -> xfi92
keyRow -> xaj16
knob -> xfn83
lbl -> xjw28
lead -> xrt97
left -> xad94
lenX -> xza12
lenY -> xdb56
lerpedPos -> xrr49
logo -> xem81
look -> xnl37
lookAtPt -> xnp82
mainCol -> xwe82
makeText -> xix76
mapTbl -> xxa47
matchHoriz -> xbk45
maxMatch -> xdq46
maxNormal -> xol31
maxRange -> xjc11
minX -> xod81
minY -> xxn18
mod -> xns44
mouseHeld -> xrn44
myChar -> xva76
myHead -> xmz16
myHrp -> xhv79
myHum -> xyw28
myId -> xng11
myIdStr -> xky47
myName -> xxl98
myTeam -> xya90
myTeamName -> xoh98
newConn -> xnv24
newHead -> xgh61
newHoriz -> xhv87
newHrp -> xsf86
nextOrder -> xwc98
notify -> xou14
nowBhop -> xmk60
nowClock -> xzk57
nowT -> xvi52
offX -> xnu51
old -> xdq74
onGround -> xar19
openValue -> xtn28
orderC -> xap11
orig -> xqi43
origAddRecoil -> xyl31
origApplyServerState -> xcu52
origCompute -> xtu33
origEntry -> xfj17
origEquipped -> xzr58
origGet -> xwf50
origIsEquipped -> xij78
origKick -> xcc60
origOnRemote -> xph61
origPredictShot -> xvy44
origRecOff -> xas67
origSelectedSkin -> xnq90
origSetError -> xro77
origTotErr -> xoa79
origVarEqFn -> xad89
origVarFn -> xfk67
origWheelState -> xyg99
ortho -> xhf87
out -> xtb83
pageG -> xzi66
pageHolder -> xlo41
pageK -> xos91
pageSub -> xod72
pageTitle -> xxw79
pageV -> xoy79
parent -> xdn98
pct -> xqj21
pill -> xda24
ping -> xnp31
pivotPos -> xmx59
placedPayload -> xbq50
points -> xab96
pos -> xvd93
pred -> xvx99
pref -> xrq49
preferBody -> xcx97
prev -> xhp35
proj -> xqq24
proxy -> xfu52
pts -> xog59
pushOut -> xre15
qot -> xle16
rExt -> xat78
rageActive -> xmo76
rageActiveCfg -> xwx18
rail -> xvo78
rate -> xwd54
raw -> xkv22
rawLook -> xzl56
rawWish -> xgv40
rayStart -> xxa32
real -> xxr55
recOffFn -> xsp25
ref -> xxw98
rem -> xgh62
render -> xds55
retCF -> xdv43
rig -> xrq60
right -> xrx40
ropeSpeed -> xte20
rot -> xqq95
round -> xcp97
rpBhop -> xyh34
rpCombat -> xfl30
rpRage -> xpp29
rpTP -> xaq51
sId -> xfj60
safe -> xhs16
safeDist -> xpm85
scanRoot -> xgx41
screen -> xym42
screenDist -> xjx53
seen -> xqa64
seg -> xtl50
setIdFn -> xlq21
setOpen -> xmf81
setValue -> xnf37
shotIdx -> xam86
shotOrigin -> xeu83
show -> xly69
sinA -> xey54
skinDef -> xon97
skip -> xfk25
slotData -> xde58
smooth -> xjn50
source -> xmm43
speed -> xro75
sprayDef -> xdm93
src -> xsw26
standHeight -> xqt34
stateMap -> xlr25
stats -> xmv31
statusDot -> xsp96
statusPill -> xim43
statusText -> xdh41
stepDt -> xmq97
str -> xya48
subj -> xjm30
sum -> xiz23
switchTab -> xbv14
tFn -> xhy36
tHrp -> xru41
tHum -> xkt41
tVel -> xhw32
tabList -> xrc22
tapGrace -> xcp54
targetHoriz -> xmg62
targetPos -> xwo73
targetPt -> xvo85
thumb -> xpd65
toEnemy -> xgb18
toastHolder -> xhh48
toastN -> xfw45
topScreen -> xsc79
topY -> xea35
topbar -> xqf17
totalErrFn -> xfe78
track -> xmz52
trackersData -> xnp72
transformFn -> xdm24
transformed -> xuv35
trueOrig -> xmj97
tween -> xoo12
txt -> xvu33
uiCons -> xqo69
uiScale -> xbb78
updateBase -> xjo22
updateStatus -> xvd26
vId -> xle46
vList -> xtc98
vTbl -> xsj72
val -> xeg80
varId -> xgt92
vel -> xjk48
velY -> xfy12
vis -> xrf72
visOrigin -> xqh59
visibleParts -> xjh49
vmObj -> xlt78
vmPivot -> xbl53
wDef -> xrp48
wDefNow -> xec36
wId -> xgy16
walking -> xre40
wallHit -> xbh19
warpedHead -> xkj99
watchedAttrs -> xtj74
wepId -> xvu65
wrapFn -> xdt28
wrapped -> xeb38
wrapperFn -> xda99
zName -> xto35
--- FIM MAPA ---
```

## Como usar

1. Abra `scripts/fearless_bypass.lua` e copie todo o conteúdo.
2. Abra `scripts/fearless_bypass_names.txt` (ou a seção de mapa acima) e copie o mapa.
3. Cole os dois no ChatGPT junto com o prompt acima.
4. Ao receber o script corrigido de volta, me envie que eu valido (luau-compile, ASCII 0) e publico.

## Observações

- Arquivo do executor (mirror): `C:/Users/ydxvxd/AppData/Local/Potassium/workspace/fearless_bypass.lua`.
- O script original `fearless_contract_unlock_all.lua` permanece intacto no vault.
- Este guia e o mapa também estão registrados no catálogo (`scripts.json`, `loader.lua`, `index.html`).
