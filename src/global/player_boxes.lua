-- Player boxes: Update Time button and time calculation.
-- Part of the Global script (loaded via require from src/global/main.lua).

function player_box_onload()
    box = getObjectsWithAllTags( {"Box"})
    for b = 1, #box do
        color = return_object_player_color(box[b])
        if color ~= nil then
            buttonparam={
                click_function = "box_update_time",
                function_owner = Global,
                label          = "Update\nTime",
                position       = {-2.1,0.2,0.65},
                rotation       = {0,270,0},
                scale          = {2,2,2},
                width          = 700,
                height         = 350,
                font_size      = 150,
                color          = color,
                font_color     = "White",
                tooltip        = "Click to calculate time based on cards in hand. (Details in the button description.)\nRight Click to clear.",
            }
            box[b].createButton(buttonparam)
            buttonparam.label= "-"
            buttonparam.position = {-2.1,0.2,-1.5}
            buttonparam.width = 400
            box[b].createButton(buttonparam)
        end
    end
end

function box_update_time(obj, player_clicker_color, alt_click)
    if alt_click and (player_clicker_color == return_object_player_color(obj) or player_clicker_color == "Black" )then
        broadcastToColor("Time Cleared.", player_clicker_color, broadcast_tint)
        obj.editButton({index = 1, label = "-", tooltip = ""})
    elseif player_clicker_color == return_object_player_color(obj) or player_clicker_color == "Black"  then
        color = return_object_player_color(obj)
        hand_object = Player[color].getHandObjects(1)
        time = 0
        second_tokens = 0
        geartypes = {Gear1 = 50,Gear2=40,Gear3=30,Gear4=20,Gear5=15,Gear6=10,}

        for h=1, #hand_object do
            if hand_object[h].hasTag("Spare Tire Card") and hand_object[h].is_face_down then
                time= time + 60
            elseif hand_object[h].type == "Card" then
                for geartag , gearseconds in pairs(geartypes) do
                    if hand_object[h].hasTag(geartag) and hand_object[h].is_face_down then
                        time= time + gearseconds
                    elseif hand_object[h].hasTag(geartag) then
                        if string.find(hand_object[h].getGMNotes(),"SISU") then
                            time= time + gearseconds
                        else
                            time= time + 60
                        end
                    end
                end
            elseif string.find(hand_object[h].getName(),"second") then
                if hand_object[h].getQuantity()== -1 then
                    token_count = 1
                else
                    token_count = hand_object[h].getQuantity()
                end
                if string.find(hand_object[h].getName(),"5 seconds") then
                    second_tokens = second_tokens -5 * token_count
                elseif string.find(hand_object[h].getName(),"3 seconds") then
                    second_tokens = second_tokens -3 * token_count
                else
                    second_tokens = second_tokens -1 * token_count
                end
            end
        end
        if (time+second_tokens) < 0 then
            broadcastToColor("Really? Negative time? Well OK, Doctor Who, with your TARDIS going backwards in time.", player_clicker_color, broadcast_tint)
        elseif (time+second_tokens) >= 0 then
            minutes = math.floor((time+second_tokens)/60)
            seconds = math.floor((time+second_tokens)%60)
            text = "Accrued time =".. minutes..":"..string.format("%02d",seconds).."\n(includes Seconds tokens: "..second_tokens..")"

            broadcastToColor("Time Set.\n"..text, player_clicker_color, broadcast_tint)
            obj.editButton({index = 1, label = minutes..":"..string.format("%02d",seconds), tooltip = text})
        end
    end
end

function return_object_player_color(obj)
    colorlist = {"Purple", "Orange", "Green", "Blue", "Yellow", "Red"}
    for c=1, #colorlist do
        if obj.hasTag(colorlist[c]) then
            return colorlist[c]
        end
    end
    return nil
end
