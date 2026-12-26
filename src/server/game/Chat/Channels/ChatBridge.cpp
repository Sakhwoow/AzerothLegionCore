/*
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#include "ChatBridge.h"
#include "AsyncCallbackProcessor.h"
#include "Channel.h"
#include "ChannelMgr.h"
#include "ChatPackets.h"
#include "Config.h"
#include "DatabaseEnv.h"
#include "Player.h"
#include "QueryCallback.h"
#include "SharedDefines.h"
#include "Util.h"
#include "WorldSession.h"
#include <cstdlib>
#include <sstream>
#include <string>

namespace
{
    constexpr uint32 POLL_INTERVAL_MS = 1000;
    constexpr uint32 LOGIN_JOIN_DELAY_MS = 5000;

    QueryCallbackProcessor _queries;
    uint32 _pollTimeLeft = 0;
    bool _polling = false;

    bool IsBridgeEnabled()
    {
        static bool const enabled = sConfigMgr->GetBoolDefault("Chat.Bridge.Enable", false);
        return enabled && ChatBridge::IsWorldGeneralEnabled();
    }

    // WoW chat escapes (|c colours, |H links, |T textures) would let outside users fake item links: no '|' at all
    std::string Clean(std::string const& text, size_t maxLength)
    {
        std::string out;
        for (char c : text)
        {
            if (c == '|')
                c = '/';
            else if (c == '\r' || c == '\n' || c == '\t')
                c = ' ';
            out += c;
        }
        if (utf8length(out) > maxLength)
            utf8truncate(out, maxLength);
        return out;
    }

    // «Общий» can sit in a chat window of its own that shows no system messages (the player's saved chat settings). A system
    // line would land in another window for such a player, so they get a channel message instead.
    bool KeepsGeneralApart(Player const* player)
    {
        std::istringstream settings(player->GetSession()->GetAccountData(PER_CHARACTER_CHAT_CACHE)->Data);
        std::string const& general = ChatBridge::WorldGeneralName();
        bool inWindow = false, inMessages = false, inChannels = false;
        bool visible = false, hasGeneral = false, hasSystem = false;
        bool apart = false, together = false;

        for (std::string line; std::getline(settings, line); )
        {
            while (!line.empty() && (line.back() == '\r' || line.back() == ' '))
                line.pop_back();

            if (line.rfind("WINDOW ", 0) == 0)
            {
                inWindow = true;
                inMessages = inChannels = visible = hasGeneral = hasSystem = false;
            }
            else if (!inWindow)
                continue;
            else if (line == "SHOWN 1" || (line.rfind("DOCKED ", 0) == 0 && line != "DOCKED 0"))
                visible = true;
            else if (line == "MESSAGES")
                inMessages = true;
            else if (line == "CHANNELS")
                inChannels = true;
            else if (line == "END")
            {
                if (inMessages || inChannels)
                    inMessages = inChannels = false;
                else
                {
                    inWindow = false;
                    if (visible && hasGeneral)
                        (hasSystem ? together : apart) = true;
                }
            }
            else if (inMessages && line == "SYSTEM")
                hasSystem = true;
            else if (inChannels && (line == general || line == "General"))
                hasGeneral = true;
            else if (line.rfind("ZONECHANNELS ", 0) == 0 && (std::strtoull(line.c_str() + 13, nullptr, 10) & 1))
                hasGeneral = true;
        }

        return apart && !together;
    }

    // A message that did not come from this world: "[1. Общий][ВКонтакте] Name: text", the same on every realm.
    void Post(std::string const& sender, std::string const& text, std::string const& src, bool gm)
    {
        // "vk:Name" and "tg:Name" come from the VKontakte and Telegram chats; src names the other sources
        std::string who = sender;
        char const* label = "Лаунчер";
        char const* color = "ffd100";
        if (who.compare(0, 3, "vk:") == 0)
        {
            who.erase(0, 3);
            label = "ВКонтакте";
            color = "7ba3d6";
        }
        else if (who.compare(0, 3, "tg:") == 0)
        {
            who.erase(0, 3);
            label = "Telegram";
            color = "2aabee";
        }
        else if (src == "forum") { label = "Форум"; color = "ff9f40"; }
        else if (src == "pve")   { label = "Forever PvE"; color = "8fd460"; }
        else if (src == "hc")    { label = "Forever HC"; color = "ff6b5b"; }
        else if (src == "x1")    { label = "WotLK Classic x1"; color = "ffffff"; }
        else if (src == "x3")    { label = "WotLK TBC x3"; color = "ff8fcb"; }
        else if (src == "x5")    { label = "WotLK x5"; color = "4fe3a5"; }
        else if (src == "tst")   { label = "WotLK Test"; color = "ff4040"; }
        else if (src == "cls")   { label = "Classic 1.12"; color = "8c96ff"; }

        std::string name = Clean(who, 20);
        if (gm && name.compare(0, 3, "GM ") == 0)
            name.erase(0, 3);
        std::string const body = Clean(text, 255);
        if (name.empty() || body.empty())
            return;

        // line is the usual view, a system message. from and message are the channel variant of the same line, for those
        // who keep General in a window of its own. The Keeper of Azeroth is shown by name only.
        std::string line = "|cffffc0c0[1. " + ChatBridge::WorldGeneralName() + "]|r|cff" + color + "[" + label + "]|r ";
        std::string from = label;
        std::string message;
        if (src == "keeper")
        {
            line = "|cffffc0c0[1. " + ChatBridge::WorldGeneralName() + "]|r|cff5ec8ff[" + name + "]|r|cffffc0c0: " + body + "|r";
            from = name;
            message = body;
        }
        else if (gm)
        {
            line += "|cff5ec8ffGM " + name + ":|r |cffffc0c0" + body + "|r";
            message = "|cff5ec8ffGM " + name + ":|r " + body;
        }
        else
        {
            line += "|cffffc0c0" + name + ": " + body + "|r";
            message = name + ": " + body;
        }

        // one manager for both factions with cross-faction channels, else one per faction
        ChannelMgr* done = nullptr;
        for (Team team : { ALLIANCE, HORDE })
        {
            ChannelMgr* mgr = ChannelMgr::ForTeam(team);
            if (!mgr || mgr == done)
                continue;
            done = mgr;
            if (Channel* channel = mgr->GetChannel(ChatBridge::GENERAL_CHANNEL_ID, std::string(), nullptr, false))
            {
                channel->SystemLine(line, [](Player const* listener) { return KeepsGeneralApart(listener); });
                channel->SayAs(from, message, [](Player const* listener) { return !KeepsGeneralApart(listener); });
            }
        }
    }
}

bool ChatBridge::IsWorldGeneralEnabled()
{
    static bool const enabled = sConfigMgr->GetBoolDefault("Chat.WorldGeneral.Enable", false);
    return enabled;
}

std::string const& ChatBridge::WorldGeneralName()
{
    static std::string const name = sConfigMgr->GetStringDefault("Chat.WorldGeneral.Name", "Общий");
    return name;
}

bool ChatBridge::IsWorldGeneralName(std::string const& name)
{
    std::wstring left;
    std::wstring right;
    if (!Utf8toWStr(name, left) || !Utf8toWStr(WorldGeneralName(), right))
        return false;

    wstrToLower(left);
    wstrToLower(right);
    return left == right;
}

void ChatBridge::JoinWorldGeneralOnLogin(Player* player)
{
    if (!IsWorldGeneralEnabled() || player->GetSession()->IsBotSession())
        return;

    // The client asks for General by itself while it loads, unless it left the channel once. The delay lets it go first.
    // The event belongs to the player and dies with it.
    player->m_Events.AddDelayedEvent(LOGIN_JOIN_DELAY_MS, [player]()
    {
        if (ChannelMgr* mgr = ChannelMgr::ForTeam(player->GetTeam()))
            if (Channel* channel = mgr->GetJoinChannel(GENERAL_CHANNEL_ID, std::string()))
                channel->JoinChannel(player, "");
    });
}

void ChatBridge::QueueGameMessage(Player const* player, std::string const& text)
{
    if (!IsBridgeEnabled())
        return;

    std::string name = player->GetName();
    std::string message = text;
    CharacterDatabase.EscapeString(name);
    CharacterDatabase.EscapeString(message);
    CharacterDatabase.PExecute("INSERT INTO chat_bridge_out (sent_at, guid, account, name, race, class, team, level, message) "
        "VALUES (UNIX_TIMESTAMP(), %llu, %u, '%s', %u, %u, %u, %u, '%s')",
        static_cast<unsigned long long>(player->GetGUID().GetCounter()), player->GetSession()->GetAccountId(), name.c_str(),
        uint32(player->getRace()), uint32(player->getClass()), uint32(player->GetTeam() == HORDE ? 1 : 0), uint32(player->getLevel()),
        message.c_str());
}

void ChatBridge::Update(uint32 diff)
{
    if (!IsBridgeEnabled())
        return;

    _queries.ProcessReadyCallbacks();

    if (_pollTimeLeft > diff)
    {
        _pollTimeLeft -= diff;
        return;
    }

    _pollTimeLeft = POLL_INTERVAL_MS;

    if (_polling)
        return;

    _polling = true;

    _queries.AddCallback(CharacterDatabase.AsyncQuery("SELECT id, sender, message, src, gm FROM chat_bridge_in ORDER BY id LIMIT 50")
        .WithCallback([](QueryResult result)
    {
        _polling = false;
        if (!result)
            return;

        uint64 lastId = 0;
        do
        {
            Field* fields = result->Fetch();
            lastId = fields[0].GetUInt64();
            Post(fields[1].GetString(), fields[2].GetString(), fields[3].GetString(), fields[4].GetUInt8() != 0);
        } while (result->NextRow());

        // the rows are gone as soon as they are posted
        CharacterDatabase.PExecute("DELETE FROM chat_bridge_in WHERE id <= %llu", static_cast<unsigned long long>(lastId));
    }));
}
