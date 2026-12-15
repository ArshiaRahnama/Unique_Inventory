MilitaryJobs = {
    police = true, sheriff = true, mt = true, detective = true, fbi = true, justice = true,
    offpolice = true, offsheriff = true, offmt = true, offdetective = true, offfbi = true, offjustice = true,
}

function IsMilitaryJob(jobName)
    return type(jobName) == 'string' and MilitaryJobs[jobName] == true
end

function IsMilitaryPlayer(xp)
    return xp ~= nil and xp.job ~= nil and IsMilitaryJob(xp.job.name)
end

exports('IsMilitaryJob', IsMilitaryJob)
