-- Mini-WRC Stage Selector by Roid: pick a rally and SS, load the track from Rekee data.
-- Stage data lives in src/data/wrc_stages.lua.

local STAGES = require("src/data/wrc_stages")

local curStage = 1
local curSS = 1

function onLoad()
    local xml = [[
<Panel scale="0.125,0.238" width="800" height="420" position="0,0,-55" rotation="0,0,180" color="#181A1F">
  <VerticalLayout padding="20,20,18,18" spacing="14" childForceExpandHeight="false">
    <Text fontSize="30" fontStyle="Bold" color="#F59E0B" minHeight="38">Mini-WRC Stage Selector by Roid</Text>
    <HorizontalLayout minHeight="84" spacing="12" childForceExpandWidth="false">
      <Button onClick="prevStage" minWidth="85" fontSize="36" fontStyle="Bold" color="#374151" textColor="#FFFFFF">&lt;</Button>
      <VerticalLayout flexibleWidth="1" childForceExpandHeight="false" spacing="4">
        <Text id="lblStageName" fontSize="28" fontStyle="Bold" color="#FFFFFF" minHeight="38">Stage</Text>
        <Text id="lblStageInfo" fontSize="18" color="#9CA3AF" minHeight="28">Info</Text>
      </VerticalLayout>
      <Button onClick="nextStage" minWidth="85" fontSize="36" fontStyle="Bold" color="#374151" textColor="#FFFFFF">&gt;</Button>
    </HorizontalLayout>
    <HorizontalLayout minHeight="68" spacing="12">
      <Button id="btnSS1" onClick="selSS1" fontSize="24" fontStyle="Bold" color="#2563EB" textColor="#FFFFFF">SS 1</Button>
      <Button id="btnSS2" onClick="selSS2" fontSize="24" fontStyle="Bold" color="#374151" textColor="#FFFFFF">SS 2</Button>
      <Button id="btnSS3" onClick="selSS3" fontSize="24" fontStyle="Bold" color="#374151" textColor="#FFFFFF">SS 3 (POWER)</Button>
    </HorizontalLayout>
    <Button id="btnLoad" onClick="loadSelectedTrack" minHeight="78" fontSize="28" fontStyle="Bold" color="#16A34A" textColor="#FFFFFF">LOAD TRACK</Button>
  </VerticalLayout>
</Panel>
]]
    self.UI.setXml(xml)
    Wait.frames(updateUI, 5)
end

function updateUI()
    local st = STAGES[curStage]
    local sub = st.ss[curSS]
    self.UI.setAttribute("lblStageName", "text", st.name)
    self.UI.setAttribute("lblStageInfo", "text", st.info)

    for i = 1, 3 do
        self.UI.setAttribute("btnSS"..i, "text", st.ss[i].title)
        self.UI.setAttribute("btnSS"..i, "color", (i == curSS) and "#2563EB" or "#374151")
    end

    local hasCode = (sub.code ~= nil and string.len(sub.code) > 20)
    local trackName = sub.title
    if hasCode then
        local parsedName = string.match(sub.code, '"Name"%s*:%s*"([^"]+)"')
        if parsedName and parsedName ~= "" then
            trackName = parsedName
        end
    end

    self.UI.setAttribute("btnLoad", "color", hasCode and "#16A34A" or "#6B7280")
    self.UI.setAttribute("btnLoad", "text", hasCode and ("LOAD " .. trackName) or ("NO CODE FOR " .. sub.title .. " YET"))
end

function prevStage() curStage = (curStage == 1) and #STAGES or (curStage - 1); curSS = 1; updateUI() end
function nextStage() curStage = (curStage == #STAGES) and 1 or (curStage + 1); curSS = 1; updateUI() end
function selSS1() curSS = 1; updateUI() end
function selSS2() curSS = 2; updateUI() end
function selSS3() curSS = 3; updateUI() end

function loadSelectedTrack(player)
    local st = STAGES[curStage]
    local sub = st.ss[curSS]
    if sub.code == nil or string.len(sub.code) < 20 then
        broadcastToAll("Code for " .. st.name .. " (" .. sub.title .. ") is empty!", "White")
        return
    end
    broadcastToAll("Loading: " .. st.name .. " - " .. sub.title, "White")
    Global.call("loadRekeeTrack", { json = sub.code, color = player.color })
end