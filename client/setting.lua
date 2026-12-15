function saveUISetting()
    SetResourceKvp('inventory:setting', json.encode(settings))
end

RegisterNUICallback('inventory:blurState', function(state)

    if state == 'on' then
        TriggerScreenblurFadeIn()
    else
        TriggerScreenblurFadeOut()
    end

end)
