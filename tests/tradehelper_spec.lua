require("tests.mocks.wow_api")

local function load()
    dofile("Core.lua")
    MageTools:InitDB()
    dofile("Data.lua")
    dofile("TradeHelper.lua")
    local TH = MageTools.modules["TradeHelper"]
    TH:Init()
    return TH
end

describe("TradeHelper whispers", function()
    local TH, sent, savedSend

    before_each(function()
        _G.MageToolsDB = nil
        sent = {}
        savedSend = _G.SendChatMessage
        _G.SendChatMessage = function(msg, chatType, lang, target)
            sent[#sent + 1] = { msg = msg, chatType = chatType, target = target }
        end
        TH = load()
    end)

    after_each(function()
        _G.SendChatMessage = savedSend
        _G.issecretvalue = nil
        _G.C_ChatInfo.InChatMessagingLockdown = nil
    end)

    it("queues a water request and replies with the queue position", function()
        TH:OnEvent("CHAT_MSG_WHISPER", "water pls", "Bob-Realm")
        assert.are.equal(1, TH:GetQueueSize())
        assert.are.equal(1, #sent)
        assert.are.equal("Bob", sent[1].target)
        assert.are.equal("WHISPER", sent[1].chatType)
        assert.are.equal("You're queued for water. 0 ahead of you.", sent[1].msg)
    end)

    it("says Enjoy! when a player is served", function()
        TH:OnEvent("CHAT_MSG_WHISPER", "food and water", "Bob-Realm")
        TH:RemoveFromQueue(1)
        assert.are.equal(0, TH:GetQueueSize())
        assert.are.equal("Enjoy!", sent[2].msg)
    end)

    it("ignores a whisper whose text is secret", function()
        local secret = {}
        _G.issecretvalue = function(v) return v == secret end
        assert.has_no.errors(function()
            TH:OnEvent("CHAT_MSG_WHISPER", secret, "Bob-Realm")
        end)
        assert.are.equal(0, TH:GetQueueSize())
        assert.are.equal(0, #sent)
    end)

    it("ignores a party message whose sender is secret", function()
        MageToolsDB.listenPartyChat = true
        local secret = {}
        _G.issecretvalue = function(v) return v == secret end
        assert.has_no.errors(function()
            TH:OnEvent("CHAT_MSG_PARTY", "water", secret)
        end)
        assert.are.equal(0, TH:GetQueueSize())
    end)

    it("still queues but does not whisper back during a chat messaging lockdown", function()
        _G.C_ChatInfo.InChatMessagingLockdown = function() return true end
        TH:OnEvent("CHAT_MSG_WHISPER", "water", "Bob-Realm")
        assert.are.equal(1, TH:GetQueueSize())
        TH:RemoveFromQueue(1)
        assert.are.equal(0, #sent)
    end)

    it("does not reply when auto-reply is off", function()
        MageToolsDB.autoReply = false
        TH:OnEvent("CHAT_MSG_WHISPER", "water", "Bob-Realm")
        assert.are.equal(1, TH:GetQueueSize())
        assert.are.equal(0, #sent)
    end)
end)
