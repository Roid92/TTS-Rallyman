local curStage = 1
local curSS = 1

local STAGES = {
    {
        name = "1. MCO - Rallye Monte-Carlo",
        info = "65% Asphalt / 35% Snow | 40 tiles | 2 Services",
        ss = {
            { title = "SS 1", code = [==[{"Name":"MCO-SS1 Monte Carlo 1","Tuiles":[{"X":52,"Y":55,"Orientation":1,"TuileId":"301A"},{"X":52,"Y":56,"Orientation":2,"TuileId":"318A"},{"X":51,"Y":54,"Orientation":2,"TuileId":"314B"},{"X":50,"Y":53,"Orientation":0,"TuileId":"315B"},{"X":51,"Y":53,"Orientation":5,"TuileId":"309B"},{"X":52,"Y":54,"Orientation":2,"TuileId":"311A"},{"X":52,"Y":53,"Orientation":4,"TuileId":"321A"},{"X":51,"Y":52,"Orientation":1,"TuileId":"310A"},{"X":51,"Y":51,"Orientation":0,"TuileId":"322A"},{"X":52,"Y":51,"Orientation":5,"TuileId":"316A"},{"X":53,"Y":52,"Orientation":2,"TuileId":"302A"},{"X":53,"Y":53,"Orientation":2,"TuileId":"201B"},{"X":51,"Y":55,"Orientation":5,"TuileId":"418A"},{"X":52,"Y":52,"Orientation":5,"TuileId":"326B"},{"X":53,"Y":54,"Orientation":0,"TuileId":"902A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"MCO-SS2 Monte Carlo 2","Tuiles":[{"X":53,"Y":50,"Orientation":1,"TuileId":"301A"},{"X":52,"Y":51,"Orientation":1,"TuileId":"311A"},{"X":53,"Y":51,"Orientation":5,"TuileId":"317A"},{"X":54,"Y":52,"Orientation":4,"TuileId":"322A"},{"X":53,"Y":53,"Orientation":2,"TuileId":"313A"},{"X":52,"Y":52,"Orientation":0,"TuileId":"312A"},{"X":52,"Y":54,"Orientation":1,"TuileId":"320A"},{"X":52,"Y":55,"Orientation":2,"TuileId":"310B"},{"X":54,"Y":54,"Orientation":3,"TuileId":"316B"},{"X":54,"Y":53,"Orientation":5,"TuileId":"315B"},{"X":55,"Y":54,"Orientation":5,"TuileId":"302B"},{"X":53,"Y":52,"Orientation":5,"TuileId":"326A"},{"X":52,"Y":53,"Orientation":4,"TuileId":"419A"},{"X":53,"Y":54,"Orientation":0,"TuileId":"326B"},{"X":55,"Y":55,"Orientation":2,"TuileId":"201B"},{"X":53,"Y":55,"Orientation":5,"TuileId":"904B"},{"X":54,"Y":55,"Orientation":0,"TuileId":"902B"},{"X":51,"Y":53,"Orientation":4,"TuileId":"904A"},{"X":52,"Y":50,"Orientation":0,"TuileId":"902A"},{"X":51,"Y":51,"Orientation":0,"TuileId":"901a"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"MCO-SS3 Monte Carlo 3","Tuiles":[{"X":53,"Y":52,"Orientation":3,"TuileId":"313B"},{"X":53,"Y":49,"Orientation":5,"TuileId":"311A"},{"X":54,"Y":50,"Orientation":4,"TuileId":"322A"},{"X":53,"Y":51,"Orientation":1,"TuileId":"317A"},{"X":54,"Y":52,"Orientation":4,"TuileId":"316A"},{"X":52,"Y":53,"Orientation":0,"TuileId":"312A"},{"X":53,"Y":54,"Orientation":2,"TuileId":"302A"},{"X":52,"Y":52,"Orientation":3,"TuileId":"314B"},{"X":51,"Y":52,"Orientation":2,"TuileId":"308B"},{"X":50,"Y":51,"Orientation":5,"TuileId":"301B"},{"X":53,"Y":50,"Orientation":1,"TuileId":"325A"},{"X":53,"Y":53,"Orientation":3,"TuileId":"326A"},{"X":52,"Y":51,"Orientation":1,"TuileId":"326B"},{"X":53,"Y":55,"Orientation":2,"TuileId":"905A"},{"X":51,"Y":51,"Orientation":0,"TuileId":"902B"},{"X":54,"Y":54,"Orientation":4,"TuileId":"902A"},{"X":54,"Y":51,"Orientation":0,"TuileId":"904A"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "2. BRA - Rally Brazil",
        info = "57% Gravel / 43% Asphalt | 47 tiles | 1 Service",
        ss = {
            { title = "SS 1", code = [==[{"Name":"BRA-SS1 Mateiros","Tuiles":[{"X":55,"Y":51,"Orientation":4,"TuileId":"210B"},{"X":53,"Y":51,"Orientation":1,"TuileId":"216B"},{"X":54,"Y":51,"Orientation":0,"TuileId":"215A"},{"X":54,"Y":50,"Orientation":0,"TuileId":"209B"},{"X":55,"Y":49,"Orientation":4,"TuileId":"229B"},{"X":55,"Y":50,"Orientation":3,"TuileId":"218B"},{"X":55,"Y":47,"Orientation":3,"TuileId":"302A"},{"X":52,"Y":51,"Orientation":1,"TuileId":"208A"},{"X":54,"Y":47,"Orientation":0,"TuileId":"324A"},{"X":54,"Y":48,"Orientation":1,"TuileId":"322A"},{"X":53,"Y":49,"Orientation":4,"TuileId":"201A"},{"X":53,"Y":52,"Orientation":2,"TuileId":"223B"},{"X":54,"Y":52,"Orientation":3,"TuileId":"226B"},{"X":53,"Y":50,"Orientation":4,"TuileId":"202B"},{"X":56,"Y":50,"Orientation":4,"TuileId":"903A"},{"X":56,"Y":48,"Orientation":3,"TuileId":"902A"},{"X":55,"Y":52,"Orientation":3,"TuileId":"221B"},{"X":55,"Y":48,"Orientation":5,"TuileId":"311A"},{"X":54,"Y":49,"Orientation":2,"TuileId":"318A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"BRA-SS2 Paragominas","Tuiles":[{"X":52,"Y":53,"Orientation":4,"TuileId":"202B"},{"X":52,"Y":54,"Orientation":1,"TuileId":"209B"},{"X":52,"Y":55,"Orientation":2,"TuileId":"223A"},{"X":53,"Y":55,"Orientation":3,"TuileId":"210B"},{"X":53,"Y":54,"Orientation":0,"TuileId":"220A"},{"X":54,"Y":54,"Orientation":3,"TuileId":"208A"},{"X":54,"Y":52,"Orientation":4,"TuileId":"214B"},{"X":53,"Y":53,"Orientation":2,"TuileId":"212B"},{"X":53,"Y":52,"Orientation":1,"TuileId":"221B"},{"X":53,"Y":51,"Orientation":4,"TuileId":"206B"},{"X":54,"Y":50,"Orientation":0,"TuileId":"225A"},{"X":55,"Y":51,"Orientation":5,"TuileId":"203B"},{"X":54,"Y":53,"Orientation":1,"TuileId":"204B"},{"X":54,"Y":51,"Orientation":5,"TuileId":"216B"},{"X":55,"Y":52,"Orientation":4,"TuileId":"224A"},{"X":55,"Y":50,"Orientation":5,"TuileId":"232B"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"BRA-SS3 Barra do Garças","Tuiles":[{"X":53,"Y":53,"Orientation":1,"TuileId":"301A"},{"X":53,"Y":55,"Orientation":2,"TuileId":"321A"},{"X":54,"Y":55,"Orientation":5,"TuileId":"209A"},{"X":55,"Y":55,"Orientation":1,"TuileId":"214A"},{"X":55,"Y":54,"Orientation":1,"TuileId":"311A"},{"X":55,"Y":52,"Orientation":5,"TuileId":"319A"},{"X":54,"Y":51,"Orientation":0,"TuileId":"232B"},{"X":55,"Y":51,"Orientation":5,"TuileId":"308A"},{"X":56,"Y":53,"Orientation":2,"TuileId":"302A"},{"X":56,"Y":52,"Orientation":2,"TuileId":"314A"},{"X":53,"Y":54,"Orientation":1,"TuileId":"309A"},{"X":54,"Y":54,"Orientation":5,"TuileId":"904A"},{"X":55,"Y":56,"Orientation":2,"TuileId":"216A"},{"X":55,"Y":53,"Orientation":4,"TuileId":"322A"},{"X":56,"Y":54,"Orientation":4,"TuileId":"210B"},{"X":54,"Y":52,"Orientation":1,"TuileId":"212B"},{"X":54,"Y":53,"Orientation":0,"TuileId":"902A"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "3. ITA - Rally di Sardegna",
        info = "76% Gravel / 24% Asphalt | 37 tiles | 2 Services",
        ss = {
            { title = "SS 1", code = [==[{"Name":"ITA-SS1 Sardegna 1","Tuiles":[{"X":54,"Y":54,"Orientation":3,"TuileId":"218A"},{"X":53,"Y":53,"Orientation":3,"TuileId":"904A"},{"X":54,"Y":52,"Orientation":3,"TuileId":"225A"},{"X":52,"Y":54,"Orientation":1,"TuileId":"212B"},{"X":52,"Y":53,"Orientation":1,"TuileId":"206B"},{"X":54,"Y":51,"Orientation":4,"TuileId":"308A"},{"X":54,"Y":50,"Orientation":5,"TuileId":"322A"},{"X":53,"Y":52,"Orientation":0,"TuileId":"217A"},{"X":53,"Y":50,"Orientation":0,"TuileId":"307A"},{"X":53,"Y":54,"Orientation":3,"TuileId":"215B"},{"X":53,"Y":51,"Orientation":0,"TuileId":"903A"},{"X":52,"Y":50,"Orientation":0,"TuileId":"318A"},{"X":52,"Y":51,"Orientation":4,"TuileId":"208B"},{"X":52,"Y":52,"Orientation":1,"TuileId":"203A"},{"X":54,"Y":53,"Orientation":1,"TuileId":"202B"},{"X":51,"Y":53,"Orientation":1,"TuileId":"201A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"ITA-SS2 Sardegna 2","Tuiles":[{"X":55,"Y":53,"Orientation":2,"TuileId":"206B"},{"X":56,"Y":48,"Orientation":5,"TuileId":"211A"},{"X":55,"Y":52,"Orientation":5,"TuileId":"203A"},{"X":56,"Y":52,"Orientation":4,"TuileId":"903B"},{"X":57,"Y":52,"Orientation":4,"TuileId":"208B"},{"X":56,"Y":49,"Orientation":2,"TuileId":"202A"},{"X":56,"Y":54,"Orientation":2,"TuileId":"215A"},{"X":57,"Y":54,"Orientation":4,"TuileId":"217B"},{"X":56,"Y":53,"Orientation":1,"TuileId":"218A"},{"X":56,"Y":55,"Orientation":2,"TuileId":"210B"},{"X":54,"Y":51,"Orientation":5,"TuileId":"201B"},{"X":55,"Y":50,"Orientation":5,"TuileId":"902A"},{"X":55,"Y":51,"Orientation":4,"TuileId":"904A"},{"X":55,"Y":49,"Orientation":1,"TuileId":"317A"},{"X":56,"Y":50,"Orientation":5,"TuileId":"314A"},{"X":56,"Y":51,"Orientation":2,"TuileId":"303A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"ITA-SS3 Sardegna 3","Tuiles":[{"X":52,"Y":53,"Orientation":1,"TuileId":"215B"},{"X":52,"Y":56,"Orientation":4,"TuileId":"202B"},{"X":53,"Y":56,"Orientation":1,"TuileId":"229B"},{"X":53,"Y":58,"Orientation":1,"TuileId":"302A"},{"X":52,"Y":59,"Orientation":4,"TuileId":"905B"},{"X":53,"Y":57,"Orientation":4,"TuileId":"319A"},{"X":53,"Y":53,"Orientation":2,"TuileId":"226B"},{"X":52,"Y":57,"Orientation":0,"TuileId":"902A"},{"X":52,"Y":58,"Orientation":4,"TuileId":"904A"},{"X":53,"Y":55,"Orientation":1,"TuileId":"206B"},{"X":52,"Y":55,"Orientation":1,"TuileId":"207B"},{"X":53,"Y":54,"Orientation":4,"TuileId":"219A"},{"X":54,"Y":54,"Orientation":4,"TuileId":"224B"},{"X":52,"Y":54,"Orientation":1,"TuileId":"219B"},{"X":53,"Y":52,"Orientation":5,"TuileId":"211A"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "4. POL - Rally Poland",
        info = "76% Gravel / 24% Asphalt | SS2-SS5-SS7 | 1 Service",
        ss = {
            { title = "SS 2", code = [==[{"Name":"POL-SS2 Krzywe","Tuiles":[{"X":57,"Y":55,"Orientation":3,"TuileId":"205A"},{"X":56,"Y":55,"Orientation":2,"TuileId":"217B"},{"X":55,"Y":52,"Orientation":0,"TuileId":"223B"},{"X":54,"Y":53,"Orientation":2,"TuileId":"219A"},{"X":53,"Y":51,"Orientation":5,"TuileId":"216A"},{"X":53,"Y":52,"Orientation":3,"TuileId":"208A"},{"X":52,"Y":52,"Orientation":1,"TuileId":"211A"},{"X":52,"Y":51,"Orientation":4,"TuileId":"218A"},{"X":52,"Y":50,"Orientation":2,"TuileId":"207A"},{"X":51,"Y":49,"Orientation":5,"TuileId":"203A"},{"X":56,"Y":52,"Orientation":4,"TuileId":"310A"},{"X":55,"Y":53,"Orientation":1,"TuileId":"309A"},{"X":52,"Y":49,"Orientation":4,"TuileId":"902A"},{"X":54,"Y":52,"Orientation":2,"TuileId":"204A"},{"X":56,"Y":54,"Orientation":2,"TuileId":"206B"},{"X":58,"Y":55,"Orientation":3,"TuileId":"202A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 5", code = [==[{"Name":"POL-SS5 Mikołajki","Tuiles":[{"X":52,"Y":50,"Orientation":0,"TuileId":"311A"},{"X":53,"Y":50,"Orientation":5,"TuileId":"208A"},{"X":54,"Y":52,"Orientation":2,"TuileId":"231A"},{"X":53,"Y":51,"Orientation":2,"TuileId":"205A"},{"X":54,"Y":53,"Orientation":4,"TuileId":"221A"},{"X":54,"Y":54,"Orientation":1,"TuileId":"318A"},{"X":55,"Y":54,"Orientation":3,"TuileId":"322A"},{"X":53,"Y":52,"Orientation":4,"TuileId":"309A"},{"X":52,"Y":51,"Orientation":2,"TuileId":"304A"},{"X":52,"Y":53,"Orientation":1,"TuileId":"307A"},{"X":56,"Y":54,"Orientation":1,"TuileId":"210A"},{"X":56,"Y":52,"Orientation":5,"TuileId":"219A"},{"X":56,"Y":53,"Orientation":4,"TuileId":"223A"},{"X":57,"Y":54,"Orientation":0,"TuileId":"203B"},{"X":58,"Y":54,"Orientation":3,"TuileId":"201A"},{"X":55,"Y":53,"Orientation":1,"TuileId":"305A"},{"X":52,"Y":54,"Orientation":1,"TuileId":"301A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 7", code = [==[{"Name":"POL-SS7 Miłki","Tuiles":[{"X":51,"Y":51,"Orientation":0,"TuileId":"202A"},{"X":52,"Y":51,"Orientation":3,"TuileId":"214A"},{"X":53,"Y":51,"Orientation":3,"TuileId":"218A"},{"X":55,"Y":50,"Orientation":2,"TuileId":"205A"},{"X":56,"Y":51,"Orientation":0,"TuileId":"206A"},{"X":57,"Y":51,"Orientation":5,"TuileId":"209B"},{"X":58,"Y":52,"Orientation":2,"TuileId":"217A"},{"X":55,"Y":51,"Orientation":2,"TuileId":"223A"},{"X":54,"Y":51,"Orientation":0,"TuileId":"903A"},{"X":58,"Y":51,"Orientation":0,"TuileId":"905A"},{"X":54,"Y":49,"Orientation":5,"TuileId":"213B"},{"X":54,"Y":50,"Orientation":1,"TuileId":"207A"},{"X":59,"Y":52,"Orientation":0,"TuileId":"203B"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "5. FIN - Rally Finland",
        info = "100% Gravel | 38 tiles | 2 Services",
        ss = {
            { title = "SS 1", code = [==[{"Name":"FIN-SS1 Ouninpohja","Tuiles":[{"X":50,"Y":54,"Orientation":2,"TuileId":"228B"},{"X":49,"Y":53,"Orientation":5,"TuileId":"207A"},{"X":49,"Y":52,"Orientation":1,"TuileId":"225A"},{"X":50,"Y":52,"Orientation":2,"TuileId":"903A"},{"X":51,"Y":50,"Orientation":0,"TuileId":"223A"},{"X":52,"Y":50,"Orientation":3,"TuileId":"204B"},{"X":53,"Y":50,"Orientation":3,"TuileId":"216B"},{"X":52,"Y":51,"Orientation":0,"TuileId":"904A"},{"X":55,"Y":54,"Orientation":3,"TuileId":"201A"},{"X":54,"Y":54,"Orientation":0,"TuileId":"203B"},{"X":53,"Y":54,"Orientation":0,"TuileId":"231A"},{"X":52,"Y":54,"Orientation":3,"TuileId":"206B"},{"X":51,"Y":54,"Orientation":3,"TuileId":"205B"},{"X":52,"Y":49,"Orientation":2,"TuileId":"202B"},{"X":51,"Y":53,"Orientation":4,"TuileId":"902A"},{"X":49,"Y":51,"Orientation":0,"TuileId":"217A"},{"X":50,"Y":51,"Orientation":3,"TuileId":"232A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"FIN-SS2 Oksjärvi","Tuiles":[{"X":54,"Y":51,"Orientation":2,"TuileId":"202B"},{"X":53,"Y":52,"Orientation":0,"TuileId":"208A"},{"X":51,"Y":52,"Orientation":5,"TuileId":"209B"},{"X":50,"Y":52,"Orientation":3,"TuileId":"226A"},{"X":55,"Y":52,"Orientation":3,"TuileId":"216B"},{"X":49,"Y":52,"Orientation":3,"TuileId":"204B"},{"X":54,"Y":52,"Orientation":0,"TuileId":"205B"},{"X":51,"Y":53,"Orientation":2,"TuileId":"223B"},{"X":47,"Y":51,"Orientation":2,"TuileId":"203B"},{"X":52,"Y":53,"Orientation":3,"TuileId":"222B"},{"X":47,"Y":50,"Orientation":5,"TuileId":"201A"},{"X":54,"Y":53,"Orientation":2,"TuileId":"903B"},{"X":48,"Y":52,"Orientation":2,"TuileId":"218A"},{"X":49,"Y":51,"Orientation":3,"TuileId":"904A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"FIN-SS3 Kakaristo","Tuiles":[{"X":54,"Y":54,"Orientation":0,"TuileId":"205A"},{"X":53,"Y":55,"Orientation":4,"TuileId":"208A"},{"X":55,"Y":54,"Orientation":3,"TuileId":"217A"},{"X":53,"Y":56,"Orientation":1,"TuileId":"223B"},{"X":53,"Y":58,"Orientation":1,"TuileId":"228A"},{"X":54,"Y":60,"Orientation":2,"TuileId":"232A"},{"X":53,"Y":59,"Orientation":2,"TuileId":"206B"},{"X":53,"Y":54,"Orientation":0,"TuileId":"212A"},{"X":55,"Y":53,"Orientation":1,"TuileId":"207A"},{"X":54,"Y":55,"Orientation":5,"TuileId":"902A"},{"X":56,"Y":52,"Orientation":0,"TuileId":"218A"},{"X":57,"Y":52,"Orientation":0,"TuileId":"202B"},{"X":56,"Y":60,"Orientation":3,"TuileId":"203A"},{"X":55,"Y":60,"Orientation":0,"TuileId":"204A"},{"X":57,"Y":60,"Orientation":1,"TuileId":"905A"},{"X":53,"Y":57,"Orientation":4,"TuileId":"230B"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "6. NZL - Rally New Zealand",
        info = "94% Gravel / 6% Asphalt | 49 tiles | 2 Services",
        ss = {
            { title = "SS 1", code = [==[{"Name":"NZL-SS1 Te Hutewai","Tuiles":[{"X":50,"Y":59,"Orientation":1,"TuileId":"213A"},{"X":51,"Y":59,"Orientation":3,"TuileId":"223A"},{"X":52,"Y":58,"Orientation":4,"TuileId":"204A"},{"X":51,"Y":55,"Orientation":1,"TuileId":"218A"},{"X":52,"Y":54,"Orientation":4,"TuileId":"202A"},{"X":52,"Y":57,"Orientation":4,"TuileId":"225A"},{"X":51,"Y":58,"Orientation":1,"TuileId":"305A"},{"X":51,"Y":56,"Orientation":5,"TuileId":"309A"},{"X":51,"Y":57,"Orientation":4,"TuileId":"319A"},{"X":50,"Y":56,"Orientation":0,"TuileId":"224A"},{"X":50,"Y":57,"Orientation":4,"TuileId":"216A"},{"X":49,"Y":57,"Orientation":1,"TuileId":"210A"},{"X":50,"Y":58,"Orientation":3,"TuileId":"208A"},{"X":49,"Y":58,"Orientation":2,"TuileId":"229A"},{"X":52,"Y":56,"Orientation":5,"TuileId":"231B"},{"X":48,"Y":57,"Orientation":5,"TuileId":"209B"},{"X":47,"Y":57,"Orientation":3,"TuileId":"203B"},{"X":47,"Y":58,"Orientation":3,"TuileId":"902A"},{"X":48,"Y":58,"Orientation":2,"TuileId":"903A"},{"X":46,"Y":57,"Orientation":0,"TuileId":"201A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"NZL-SS2 Waipu Gorge","Tuiles":[{"X":53,"Y":59,"Orientation":0,"TuileId":"225A"},{"X":55,"Y":57,"Orientation":4,"TuileId":"222A"},{"X":54,"Y":59,"Orientation":3,"TuileId":"229A"},{"X":55,"Y":58,"Orientation":1,"TuileId":"205A"},{"X":54,"Y":57,"Orientation":1,"TuileId":"207A"},{"X":52,"Y":55,"Orientation":3,"TuileId":"208A"},{"X":51,"Y":55,"Orientation":0,"TuileId":"216B"},{"X":53,"Y":54,"Orientation":4,"TuileId":"211A"},{"X":52,"Y":54,"Orientation":3,"TuileId":"203B"},{"X":51,"Y":54,"Orientation":0,"TuileId":"201A"},{"X":54,"Y":56,"Orientation":0,"TuileId":"903A"},{"X":53,"Y":60,"Orientation":1,"TuileId":"221A"},{"X":53,"Y":61,"Orientation":5,"TuileId":"202B"},{"X":54,"Y":60,"Orientation":0,"TuileId":"902A"},{"X":53,"Y":56,"Orientation":5,"TuileId":"224A"},{"X":52,"Y":56,"Orientation":2,"TuileId":"209A"},{"X":54,"Y":58,"Orientation":2,"TuileId":"213B"},{"X":55,"Y":56,"Orientation":5,"TuileId":"210A"},{"X":53,"Y":57,"Orientation":2,"TuileId":"206A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"NZL-SS3 Puhoi","Tuiles":[{"X":57,"Y":54,"Orientation":5,"TuileId":"223A"},{"X":57,"Y":56,"Orientation":3,"TuileId":"216B"},{"X":56,"Y":56,"Orientation":2,"TuileId":"225A"},{"X":54,"Y":54,"Orientation":0,"TuileId":"209A"},{"X":54,"Y":55,"Orientation":0,"TuileId":"903A"},{"X":57,"Y":55,"Orientation":2,"TuileId":"228A"},{"X":58,"Y":55,"Orientation":0,"TuileId":"202B"},{"X":56,"Y":54,"Orientation":0,"TuileId":"210B"},{"X":55,"Y":54,"Orientation":5,"TuileId":"230B"},{"X":54,"Y":56,"Orientation":4,"TuileId":"222A"},{"X":53,"Y":56,"Orientation":0,"TuileId":"902A"},{"X":52,"Y":55,"Orientation":4,"TuileId":"203A"},{"X":52,"Y":56,"Orientation":1,"TuileId":"229A"},{"X":55,"Y":55,"Orientation":2,"TuileId":"231A"},{"X":56,"Y":55,"Orientation":2,"TuileId":"207A"},{"X":52,"Y":57,"Orientation":2,"TuileId":"208A"},{"X":53,"Y":54,"Orientation":3,"TuileId":"905A"},{"X":53,"Y":55,"Orientation":1,"TuileId":"227A"},{"X":53,"Y":57,"Orientation":3,"TuileId":"232A"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "7. GBR - Wales Rally",
        info = "100% Gravel | 48 tiles | 2 Services",
        ss = {
            { title = "SS 1", code = [==[{"Name":"GBR-SS1 Wales Rally 1","Tuiles":[{"X":51,"Y":56,"Orientation":4,"TuileId":"202B"},{"X":51,"Y":55,"Orientation":0,"TuileId":"208B"},{"X":52,"Y":56,"Orientation":4,"TuileId":"207B"},{"X":52,"Y":55,"Orientation":4,"TuileId":"210B"},{"X":51,"Y":57,"Orientation":1,"TuileId":"211B"},{"X":52,"Y":57,"Orientation":3,"TuileId":"230B"},{"X":53,"Y":56,"Orientation":0,"TuileId":"225B"},{"X":54,"Y":56,"Orientation":5,"TuileId":"223B"},{"X":54,"Y":57,"Orientation":3,"TuileId":"219A"},{"X":53,"Y":58,"Orientation":4,"TuileId":"226B"},{"X":52,"Y":59,"Orientation":1,"TuileId":"216B"},{"X":53,"Y":57,"Orientation":0,"TuileId":"218B"},{"X":53,"Y":59,"Orientation":3,"TuileId":"224B"},{"X":54,"Y":58,"Orientation":0,"TuileId":"227B"},{"X":55,"Y":58,"Orientation":3,"TuileId":"203A"},{"X":56,"Y":58,"Orientation":3,"TuileId":"201A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"GBR-SS2 Wales Rally 2","Tuiles":[{"X":55,"Y":54,"Orientation":0,"TuileId":"202B"},{"X":54,"Y":54,"Orientation":0,"TuileId":"204A"},{"X":53,"Y":54,"Orientation":0,"TuileId":"210B"},{"X":53,"Y":55,"Orientation":3,"TuileId":"211A"},{"X":52,"Y":55,"Orientation":0,"TuileId":"207A"},{"X":51,"Y":55,"Orientation":2,"TuileId":"209B"},{"X":51,"Y":54,"Orientation":2,"TuileId":"215A"},{"X":50,"Y":53,"Orientation":0,"TuileId":"216A"},{"X":51,"Y":53,"Orientation":5,"TuileId":"225A"},{"X":52,"Y":54,"Orientation":2,"TuileId":"219B"},{"X":52,"Y":53,"Orientation":0,"TuileId":"217B"},{"X":53,"Y":53,"Orientation":0,"TuileId":"226A"},{"X":55,"Y":53,"Orientation":5,"TuileId":"218B"},{"X":56,"Y":54,"Orientation":4,"TuileId":"228B"},{"X":55,"Y":55,"Orientation":3,"TuileId":"230A"},{"X":54,"Y":56,"Orientation":2,"TuileId":"201A"},{"X":54,"Y":55,"Orientation":0,"TuileId":"203A"},{"X":54,"Y":53,"Orientation":0,"TuileId":"231B"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"GBR-SS3 Wales Rally 3","Tuiles":[{"X":53,"Y":51,"Orientation":2,"TuileId":"202B"},{"X":54,"Y":52,"Orientation":3,"TuileId":"210A"},{"X":53,"Y":52,"Orientation":0,"TuileId":"211B"},{"X":53,"Y":53,"Orientation":2,"TuileId":"215B"},{"X":54,"Y":54,"Orientation":3,"TuileId":"213A"},{"X":53,"Y":54,"Orientation":0,"TuileId":"220B"},{"X":53,"Y":55,"Orientation":3,"TuileId":"219B"},{"X":52,"Y":55,"Orientation":0,"TuileId":"216B"},{"X":53,"Y":56,"Orientation":2,"TuileId":"217B"},{"X":54,"Y":56,"Orientation":5,"TuileId":"221A"},{"X":54,"Y":57,"Orientation":3,"TuileId":"212A"},{"X":53,"Y":57,"Orientation":3,"TuileId":"214B"},{"X":52,"Y":57,"Orientation":2,"TuileId":"218B"},{"X":51,"Y":55,"Orientation":1,"TuileId":"209A"},{"X":52,"Y":54,"Orientation":4,"TuileId":"203A"},{"X":52,"Y":56,"Orientation":2,"TuileId":"231B"},{"X":52,"Y":53,"Orientation":1,"TuileId":"PODIUM"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    },
    {
        name = "8. ITA - Rally di Sanremo",
        info = "96% Asphalt / 4% Gravel | 47 tiles | 1 Service",
        ss = {
            { title = "SS 1", code = [==[{"Name":"ITA-SS1 Bajardo","Tuiles":[{"X":58,"Y":53,"Orientation":1,"TuileId":"305a"},{"X":59,"Y":52,"Orientation":4,"TuileId":"308a-2"},{"X":58,"Y":51,"Orientation":5,"TuileId":"310a"},{"X":58,"Y":52,"Orientation":4,"TuileId":"305a-1"},{"X":57,"Y":53,"Orientation":2,"TuileId":"310a-1"},{"X":56,"Y":53,"Orientation":1,"TuileId":"209B"},{"X":57,"Y":54,"Orientation":3,"TuileId":"211B"},{"X":54,"Y":54,"Orientation":0,"TuileId":"201A"},{"X":55,"Y":53,"Orientation":2,"TuileId":"903A"},{"X":55,"Y":55,"Orientation":0,"TuileId":"901b"},{"X":56,"Y":55,"Orientation":3,"TuileId":"902A"},{"X":58,"Y":56,"Orientation":5,"TuileId":"305a-2"},{"X":57,"Y":55,"Orientation":0,"TuileId":"313a"},{"X":58,"Y":55,"Orientation":3,"TuileId":"310a-2"},{"X":58,"Y":57,"Orientation":5,"TuileId":"301A"},{"X":56,"Y":54,"Orientation":0,"TuileId":"306A"},{"X":55,"Y":54,"Orientation":0,"TuileId":"302A"},{"X":58,"Y":54,"Orientation":1,"TuileId":"309A"},{"X":57,"Y":52,"Orientation":5,"TuileId":"310A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 2", code = [==[{"Name":"ITA-SS2 Monte Bignone","Tuiles":[{"X":51,"Y":53,"Orientation":5,"TuileId":"903B"},{"X":53,"Y":54,"Orientation":5,"TuileId":"904A"},{"X":53,"Y":55,"Orientation":0,"TuileId":"904B"},{"X":54,"Y":52,"Orientation":3,"TuileId":"902A"},{"X":53,"Y":53,"Orientation":0,"TuileId":"901b"},{"X":54,"Y":51,"Orientation":0,"TuileId":"902B"},{"X":55,"Y":51,"Orientation":1,"TuileId":"301A"},{"X":55,"Y":52,"Orientation":1,"TuileId":"304A"},{"X":54,"Y":53,"Orientation":1,"TuileId":"306A"},{"X":54,"Y":56,"Orientation":0,"TuileId":"313A"},{"X":52,"Y":55,"Orientation":2,"TuileId":"314A"},{"X":54,"Y":57,"Orientation":4,"TuileId":"316A"},{"X":54,"Y":58,"Orientation":2,"TuileId":"315A"},{"X":53,"Y":57,"Orientation":2,"TuileId":"305A"},{"X":53,"Y":56,"Orientation":2,"TuileId":"307A"},{"X":52,"Y":54,"Orientation":1,"TuileId":"320A"},{"X":52,"Y":53,"Orientation":4,"TuileId":"307a-1"},{"X":53,"Y":52,"Orientation":4,"TuileId":"302A"},{"X":54,"Y":54,"Orientation":1,"TuileId":"317A"},{"X":54,"Y":55,"Orientation":2,"TuileId":"321A"},{"X":55,"Y":55,"Orientation":4,"TuileId":"312A"},{"X":55,"Y":56,"Orientation":3,"TuileId":"319A"}],"lowResWidth":2480,"lowResHeight":1748}]==] },
            { title = "SS 3", code = [==[{"Name":"ITA-SS3 Coldirodi","Tuiles":[{"X":53,"Y":55,"Orientation":2,"TuileId":"309a-2"},{"X":53,"Y":54,"Orientation":0,"TuileId":"412A"},{"X":54,"Y":54,"Orientation":3,"TuileId":"310a-2"},{"X":52,"Y":55,"Orientation":0,"TuileId":"413A"},{"X":52,"Y":54,"Orientation":5,"TuileId":"316a-2"},{"X":51,"Y":54,"Orientation":0,"TuileId":"310a-1"},{"X":55,"Y":55,"Orientation":0,"TuileId":"301A"},{"X":54,"Y":55,"Orientation":3,"TuileId":"305a-3"},{"X":56,"Y":57,"Orientation":3,"TuileId":"905A"},{"X":54,"Y":56,"Orientation":0,"TuileId":"904A"},{"X":52,"Y":56,"Orientation":2,"TuileId":"903A"},{"X":55,"Y":56,"Orientation":0,"TuileId":"902A"},{"X":56,"Y":56,"Orientation":0,"TuileId":"901b"},{"X":55,"Y":57,"Orientation":3,"TuileId":"302A"},{"X":54,"Y":57,"Orientation":0,"TuileId":"307A"},{"X":53,"Y":57,"Orientation":0,"TuileId":"314A"},{"X":52,"Y":57,"Orientation":1,"TuileId":"318A"},{"X":53,"Y":56,"Orientation":4,"TuileId":"324A"},{"X":53,"Y":53,"Orientation":5,"TuileId":"312A"},{"X":51,"Y":55,"Orientation":2,"TuileId":"317A"}],"lowResWidth":2480,"lowResHeight":1748}]==] }
        }
    }
}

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
        broadcastToAll("Code for " .. st.name .. " (" .. sub.title .. ") is empty!", "Red")
        return
    end
    broadcastToAll("Loading: " .. st.name .. " - " .. sub.title, "Green")
    Global.call("loadRekeeTrack", { json = sub.code, color = player.color })
end