local ClientCommands = {}

function ClientCommands.showHelp()
    local lines = {
        "#FFD700=== Mochi Roleplay ===",
        "#FFFFFF/help - Bantuan",
        "#FFFFFF/me [aksi]",
        "#FFFFFF/do [deskripsi]",
        "#FFFFFF/ooc [msg]",
        "#FFFFFF/b [msg]",
        "#FFFFFF/inv - Inventory",
        "#FFFFFF/sms [nomor] [pesan]",
        "#FFFFFF/advert [pesan] ($50)",
        "#FFFFFF/report [pesan]",
        "#FFFFFF/logout",
        "#FFFFFF/job [nama]",
        "#FFFFFF/quitjob",
        "#FFFFFF/lock",
        "#FFFFFF/skin [id]"
    }
    for _, line in ipairs(lines) do
        outputChatBox(line, 255, 255, 255, true)
    end
end

addCommandHandler("help", ClientCommands.showHelp)
