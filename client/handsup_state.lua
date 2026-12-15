CreateThread(function()
    local last = nil
    while true do
        Wait(500)
        local ped = PlayerPedId()
        local up = IsEntityPlayingAnim(ped, 'missfra1mcs_2_crew_react', 'handsup_standing_base', 3)
            or IsEntityPlayingAnim(ped, 'missminuteman_1ig_2', 'handsup_base', 3)
        up = up and true or false
        if up ~= last then
            last = up
            LocalPlayer.state:set('handsup', up, true)
        end
    end
end)
