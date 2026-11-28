--[[
JPChat - client-side Japanese-to-English chat log translator for Windower 4.

Copyright (c) 2026, Psubond. Released under the BSD 3-Clause
License; see LICENSE.

What it does
  Reads chat lines as Windower shows them to this client ('incoming text'
  event), translates Japanese words and FFXI shorthand from a dictionary, and
  either prints the English under the original line or replaces the line, in
  this client's chat log only.

What it never does (so nothing reaches the server or other clients)
  - no packet reading, injection or modification (no 'incoming chunk',
    'outgoing chunk' or windower.packets)
  - no outgoing chat, no windower.send_command, no IPC between Windower
    instances, no network or sockets
  - the only file it writes is this character's own settings file, and only
    when you type //jpc save (data/settings_<CharacterName>.lua)

Sources
  - Game names (items, spells, abilities, weapon skills, zones, key items,
    jobs, chat modes) are read at runtime from your own Windower install's
    resources through Windower's 'resources' library.
    Windower Resources: https://github.com/Windower/Resources
    Windower Lua libs:  https://github.com/Windower/Lua
    Both (c) Windower Team, BSD 3-Clause. Nothing from them is copied into
    this addon.
  - Windower API used here as documented in the Windower Lua wiki:
    https://github.com/Windower/Lua/wiki (events, functions)
  - Shorthand/slang dictionary (dictionary.lua) is original to JPChat.
]]

_addon.name = 'JPChat'
_addon.author = 'Psubond'
_addon.version = '1.8.0'
_addon.commands = {'jpchat', 'jpc'}

local res = require('resources')

local MARKER = '[EN] '

------------------------------------------------------------------------------
-- Settings (per character, in memory; saved only on //jpc save)
------------------------------------------------------------------------------

local CHANNELS = {
    say        = {'say'},
    shout      = {'shout'},
    yell       = {'yell'},
    tell       = {'tell'},
    party      = {'party'},
    linkshell  = {'linkshell'},
    linkshell2 = {'linkshell2'},
    unity      = {'unity'},
    emote      = {'emote'},
    assist     = {'assistj', 'assiste'},
}
local CHANNEL_ORDER = {'say', 'shout', 'yell', 'tell', 'party', 'linkshell',
                       'linkshell2', 'unity', 'emote', 'assist'}

-- Incoming text modes per chat type, from res.chat ('incoming' column).
-- Fallback values match Windower Resources' chat.lua in case it fails to load.
local FALLBACK_MODES = {say = 9, shout = 10, yell = 11, tell = 12, party = 13,
                        linkshell = 14, emote = 15, linkshell2 = 214, unity = 212,
                        assistj = 220, assiste = 222}

local function default_settings()
    local s = {
        enabled = true,
        display = 'below',   -- 'below' = English line under the original; 'replace'
        color = 'same',      -- chat mode for 'below' lines, or 'same' (same window as the original)
        msg_color = 207,     -- chat mode for JPChat's own messages (status, help, debug)
        all_lines = false,   -- true = any chat log line with Japanese, not just chat channels
        partial = true,      -- false = only show lines that translated completely
        tag = true,          -- replace mode: start translated lines with [EN] so they stand out
        debug = false,
        channels = {},
    }
    for _, name in ipairs(CHANNEL_ORDER) do s.channels[name] = true end
    return s
end

local settings = default_settings()
local watched_modes = {}

local function rebuild_modes()
    watched_modes = {}
    local by_name = {}
    local ok = pcall(function()
        for _, c in pairs(res.chat) do
            if type(c.incoming) == 'number' then by_name[c.en] = c.incoming end
        end
    end)
    if not ok then by_name = {} end
    for name, on in pairs(settings.channels) do
        if on and CHANNELS[name] then
            for _, chat_name in ipairs(CHANNELS[name]) do
                local mode = by_name[chat_name] or FALLBACK_MODES[chat_name]
                if mode then watched_modes[mode] = true end
            end
        end
    end
end

local function settings_path()
    local player = windower.ffxi.get_player()
    if not player or not player.name then return nil end
    -- keep the file name to plain characters
    local name = player.name:gsub('[^%w_%-]', '')
    return windower.addon_path .. 'data/settings_' .. name .. '.lua'
end

local function serialize(v, indent)
    indent = indent or ''
    if type(v) == 'table' then
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        local lines = {'{'}
        for _, k in ipairs(keys) do
            lines[#lines + 1] = indent .. '    [' .. string.format('%q', tostring(k)) .. '] = '
                .. serialize(v[k], indent .. '    ') .. ','
        end
        lines[#lines + 1] = indent .. '}'
        return table.concat(lines, '\n')
    elseif type(v) == 'string' then
        return string.format('%q', v)
    else
        return tostring(v)
    end
end

local function load_settings()
    settings = default_settings()
    local path = settings_path()
    if path then
        local chunk = loadfile(path)
        if chunk then
            local ok, saved = pcall(chunk)
            if ok and type(saved) == 'table' then
                for k, v in pairs(saved) do
                    if k == 'channels' and type(v) == 'table' then
                        for ch, on in pairs(v) do
                            if CHANNELS[ch] then settings.channels[ch] = (on == true) end
                        end
                    elseif settings[k] ~= nil and k ~= 'channels' then
                        settings[k] = v
                    end
                end
            end
        end
    end
    if settings.color ~= 'same' then settings.color = tonumber(settings.color) or 'same' end
    settings.msg_color = tonumber(settings.msg_color) or 207
    rebuild_modes()
end

local function save_settings()
    local path = settings_path()
    if not path then return false, 'not logged in' end
    local dir = windower.addon_path .. 'data'
    if not windower.dir_exists(dir) then windower.create_dir(dir) end
    local f, err = io.open(path, 'w')
    if not f then return false, err end
    f:write('-- JPChat settings for one character. Written by //jpc save.\n')
    f:write('return ' .. serialize(settings) .. '\n')
    f:close()
    return true, path
end

------------------------------------------------------------------------------
-- UTF-8 handling
------------------------------------------------------------------------------

-- FFXI codes embedded in chat text that must never go through Shift-JIS
-- conversion: 0x1E/0x1F + 1 byte (colors), 0x7F + 1 byte (prompts), and
-- auto-translate phrases, which are 0xFD ... 0xFD blocks.
-- Returns the code's length in bytes at position i, or nil.
local function code_len(s, i)
    local b, n = s:byte(i), #s
    if b == 0x1E or b == 0x1F or b == 0x7F then
        return (i < n) and 2 or 1
    end
    if b == 0xFD then
        for j = i + 1, math.min(i + 7, n) do
            if s:byte(j) == 0xFD then return j - i + 1 end
        end
    end
    return nil
end

-- Splits a string into units {s = bytes, cp = codepoint or nil, code = bool}.
-- FFXI codes (see code_len) are kept whole as one unit; anything that is not
-- valid UTF-8 becomes a raw byte unit.
local function decode(s)
    local units, i, n = {}, 1, #s
    while i <= n do
        local b = s:byte(i)
        local len, cp = 1, nil
        local clen = code_len(s, i)
        if clen then
            len = clen
        elseif b < 0x80 then
            cp = b
        else
            local need, min
            if b >= 0xF0 and b <= 0xF4 then need, cp, min = 3, b - 0xF0, 0x10000
            elseif b >= 0xE0 then need, cp, min = 2, b - 0xE0, 0x800
            elseif b >= 0xC2 and b < 0xE0 then need, cp, min = 1, b - 0xC0, 0x80
            end
            if need and i + need <= n then
                for k = 1, need do
                    local c = s:byte(i + k)
                    if c < 0x80 or c > 0xBF then cp = nil break end
                    cp = cp * 64 + (c - 0x80)
                end
                if cp and cp >= min then len = need + 1 else cp = nil end
            else
                cp = nil
            end
        end
        units[#units + 1] = {s = s:sub(i, i + len - 1), cp = cp, code = clen ~= nil}
        i = i + len
    end
    return units
end

-- Shift-JIS -> UTF-8, converting only the text between FFXI codes, so a color
-- code's parameter byte can never be read as half of a Japanese character
-- (that was what garbled "[11:37:05]" into "E11:37:05]").
-- Returns the converted string and 'ok' or 'partial'.
local function sjis_to_utf8(s)
    local out, buf, status = {}, {}, 'ok'
    local function flush()
        if #buf == 0 then return end
        local chunk = table.concat(buf)
        local conv = windower.from_shift_jis(chunk)
        if type(conv) ~= 'string' then conv, status = chunk, 'partial' end
        out[#out + 1] = conv
        buf = {}
    end
    local i, n = 1, #s
    while i <= n do
        local clen = code_len(s, i)
        if clen then
            flush()
            out[#out + 1] = s:sub(i, i + clen - 1)
            i = i + clen
        else
            local b = s:byte(i)
            -- Shift-JIS lead bytes take their trail byte with them
            local len = ((b >= 0x81 and b <= 0x9F) or (b >= 0xE0 and b <= 0xFC)) and i < n and 2 or 1
            buf[#buf + 1] = s:sub(i, i + len - 1)
            i = i + len
        end
    end
    flush()
    local result = table.concat(out)
    for _, u in ipairs(decode(result)) do
        if u.cp == nil and not u.code then status = 'partial' break end
    end
    return result, status
end

-- UTF-8 -> Shift-JIS for output, again leaving FFXI codes untouched.
local function utf8_to_sjis(s)
    local out, buf = {}, {}
    local function flush()
        if #buf == 0 then return end
        out[#out + 1] = windower.to_shift_jis(table.concat(buf))
        buf = {}
    end
    for _, u in ipairs(decode(s)) do
        if u.code or u.cp == nil then
            flush()
            out[#out + 1] = u.s
        else
            buf[#buf + 1] = u.s
        end
    end
    flush()
    return table.concat(out)
end

local function utf8_char(cp)
    if cp < 0x80 then return string.char(cp) end
    if cp < 0x800 then
        return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64)
    end
    return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end

local function is_valid_utf8(s)
    for _, u in ipairs(decode(s)) do
        if u.cp == nil and #u.s == 1 and u.s:byte() >= 0x80 then return false end
    end
    return true
end

local function is_kana(cp)  return cp and cp >= 0x3041 and cp <= 0x30FF and cp ~= 0x30FB end
local function is_kata(cp)  return cp and ((cp >= 0x30A1 and cp <= 0x30FA) or cp == 0x30FC) end
local function is_hira(cp)  return cp and cp >= 0x3041 and cp <= 0x309F end
local function is_kanji(cp)
    return cp and ((cp >= 0x4E00 and cp <= 0x9FFF) or (cp >= 0x3400 and cp <= 0x4DBF)
        or (cp >= 0xF900 and cp <= 0xFAFF) or cp == 0x3005)
end
-- "word" characters: part of a Japanese word, so never a boundary
local function is_word(cp) return is_kana(cp) or is_kanji(cp) or (cp and cp >= 0xFF66 and cp <= 0xFF9F) end

local function has_japanese(units)
    for _, u in ipairs(units) do if is_word(u.cp) then return true end end
    return false
end

-- Punctuation and full-width characters rewritten for the English line.
local PUNCT = {
    [0x3000] = ' ', [0x3001] = ', ', [0x3002] = '. ', [0x30FB] = '/',
    [0x3010] = '[', [0x3011] = ']', [0x300C] = ' "', [0x300D] = '" ',
    [0x300E] = '"', [0x300F] = '"', [0x301C] = '~', [0x3008] = '<', [0x3009] = '>',
    [0x300A] = '<<', [0x300B] = '>>', [0x3014] = '[', [0x3015] = ']',
}
local function normalize(u)
    local cp = u.cp
    if cp then
        if cp >= 0xFF01 and cp <= 0xFF5E then return string.char(cp - 0xFEE0) end
        if PUNCT[cp] then return PUNCT[cp] end
    end
    return u.s
end

------------------------------------------------------------------------------
-- Dictionary
------------------------------------------------------------------------------

local dict = {}        -- key (utf-8) -> {en = string, solo = bool, kata = bool}
local first_lens = {}  -- first character (utf-8) -> list of key lengths, longest first
local counts = {}

local function cp_list(s)
    local list = {}
    for _, u in ipairs(decode(s)) do
        if not u.cp then return nil end
        list[#list + 1] = u.cp
    end
    return list
end

-- Full-width ASCII (ＡＢＣ１２３ｃ＠, U+FF01-FF5E) folded to plain ASCII.
-- Players mix full-width and normal letters freely (おでｃ vs おでc), so both
-- the dictionary keys and the incoming text are folded the same way BEFORE
-- matching; otherwise an entry only matches the width it was typed in.
local function fold_width(s)
    return (s:gsub('\239([\188\189])([\128-\191])', function(b2, b3)
        local cp = 0xF000 + (b2:byte() - 0x80) * 64 + (b3:byte() - 0x80)
        if cp >= 0xFF01 and cp <= 0xFF5E then return string.char(cp - 0xFEE0) end
        return '\239' .. b2 .. b3
    end))
end

local function add_entry(ja, en, solo, source)
    if type(ja) ~= 'string' or type(en) ~= 'string' or ja == '' or en == '' then return end
    ja = fold_width(ja)
    local cps = cp_list(ja)
    if not cps then return end
    local any_word, all_kata, all_ascii = false, true, true
    for _, cp in ipairs(cps) do
        if is_word(cp) then any_word = true end
        if not is_kata(cp) then all_kata = false end
        if cp >= 0x80 then all_ascii = false end
    end
    -- Romaji entries (e.g. 'banba') are allowed from the built-in and custom
    -- dictionaries only; they match as whole words.
    if all_ascii then
        if source == 'res' or source == 'jobs' or #cps < 3 then return end
    elseif not any_word and #cps > 1 then
        return
    end
    if source == 'res' then
        -- Short kanji names (集中, 回避, 二重...) are everyday words: skip them.
        if #cps < 2 or (#cps == 2 and not all_kata) then return end
    end
    if not dict[ja] then counts[source] = (counts[source] or 0) + 1 end
    dict[ja] = {en = en, solo = solo and true or false, kata = all_kata, ascii = all_ascii, len = #cps}
end

local function index_dictionary()
    first_lens = {}
    local seen = {}
    for key, e in pairs(dict) do
        local first = decode(key)[1].s
        seen[first] = seen[first] or {}
        seen[first][e.len] = true
    end
    for first, lens in pairs(seen) do
        local list = {}
        for len in pairs(lens) do list[#list + 1] = len end
        table.sort(list, function(a, b) return a > b end)
        first_lens[first] = list
    end
end

local function load_table_file(path)
    local chunk = loadfile(path)
    if not chunk then return nil end
    local ok, t = pcall(chunk)
    if ok and type(t) == 'table' then return t end
    return nil
end

local function build_dictionary()
    dict, counts = {}, {}

    -- 1. Game names from the Windower resources (lowest priority).
    local categories = {'items', 'spells', 'job_abilities', 'weapon_skills', 'zones', 'key_items'}
    for _, cat in ipairs(categories) do
        pcall(function()
            for _, entry in pairs(res[cat]) do
                add_entry(entry.ja, entry.en, false, 'res')
            end
        end)
    end
    pcall(function()
        for _, job in pairs(res.jobs) do
            if job.id and job.id >= 1 and job.id <= 22 then
                add_entry(job.ja, job.ens, false, 'jobs')
                -- か (PUP) is skipped: it is also "or" (白か黒 = WHM or BLM).
                if job.jas and job.jas ~= '' and job.jas ~= 'か' then
                    add_entry(job.jas, job.ens, true, 'jobs')
                end
            end
        end
    end)

    -- 2. Built-in shorthand dictionary.
    local builtin = load_table_file(windower.addon_path .. 'dictionary.lua') or {}
    for _, e in ipairs(builtin) do add_entry(e[1], e[2], e.solo, 'builtin') end

    -- 3. Your own entries (highest priority).
    local custom = load_table_file(windower.addon_path .. 'data/custom.lua') or {}
    for _, e in ipairs(custom) do add_entry(e[1], e[2], e.solo, 'custom') end

    index_dictionary()
end

------------------------------------------------------------------------------
-- Translation
------------------------------------------------------------------------------

-- Number suffixes: 50万 -> 500k, 3人 -> 3 people, 21時 -> 21:00, 2戦 -> 2 fights
-- `one` is used when the number is exactly 1 (1人 -> 1 person); with
-- `replace`, it replaces the number too (1回 -> once).
local SUFFIX = {
    {'時間', ' hours', one = ' hour'}, {'時', ':00', glue = true}, {'分', ' min'},
    {'人', ' people', one = ' person'}, {'名', ' people', one = ' person'},
    -- 回分 ("N runs' worth", e.g. トリガー2回分) must be tried before 回 (times)
    {'回分', " runs' worth", one = " run's worth"},
    {'回', ' times', one = 'once', replace = true}, {'周', ' runs', one = ' run'},
    {'戦', ' fights', one = ' fight'}, {'個', ' pcs', one = ' pc'}, {'日', ' days', one = ' day'},
    {'万', 1e4, multiply = true}, {'億', 1e8, multiply = true},
    -- Ambuscade volumes: 1章 is "Vol. 1" in the English client, so the number
    -- goes after the word instead of before it.
    {'章', 'Vol. ', prefix = true},
    -- 3体 = three of a monster (a kill count): shown as x3
    {'体', 'x', prefix = true},
}

local function short_number(v)
    local function trim(s) return (s:gsub('%.?0+$', '')) end
    if v >= 1e9 then return trim(string.format('%.2f', v / 1e9)) .. 'B' end
    if v >= 1e6 then return trim(string.format('%.2f', v / 1e6)) .. 'M' end
    if v >= 1e3 then return trim(string.format('%.1f', v / 1e3)) .. 'k' end
    return tostring(v)
end

local function key_at(units, i, len)
    local parts = {}
    for k = i, i + len - 1 do parts[#parts + 1] = units[k].s end
    return table.concat(parts)
end

-- Longest dictionary entry starting at units[i], honoring the katakana rule.
local function match_at(units, i)
    local u = units[i]
    if not u or not u.cp then return nil end
    local lens = first_lens[u.s]
    if not lens then return nil end
    local n = #units
    for _, len in ipairs(lens) do
        if i + len - 1 <= n then
            local e = dict[key_at(units, i, len)]
            if e then
                local ok = true
                local before, after = units[i - 1], units[i + len]
                -- The katakana rule (no match inside a longer katakana word, so テル
                -- doesn't fire inside ホテル) is skipped for one-character stand-alone
                -- job letters: they already need a clean boundary, and job lists put
                -- them side by side (剣暗シコ = RUN DRK THF COR), which the rule blocked.
                if e.kata and not (e.solo and len == 1) then
                    if (before and is_kata(before.cp)) or (after and is_kata(after.cp)) then ok = false end
                elseif e.ascii then
                    local function alnum(x)
                        return x and x.cp and x.cp < 0x80 and string.char(x.cp):match('%w') ~= nil
                    end
                    if alnum(before) or alnum(after) then ok = false end
                end
                if ok then return e, len end
            end
        end
    end
    return nil
end

local function is_boundary(u)
    return u == nil or not is_word(u.cp)
end

-- Collects trailing ASCII digits (with . and ,) from the output pieces.
-- Also returns true as a third value when the number is a circled one (③):
-- those are kept exactly as typed on screen, but still count as a number for
-- the counter after them, so ③戦 reads "③ fights" instead of "③ WAR".
local function take_number(pieces)
    local last = pieces[#pieces]
    if last and not last.en and last.circled then return last.circled, #pieces - 1, true end
    local digits = {}
    local k = #pieces
    while k >= 1 and not pieces[k].en and pieces[k].t:match('^[%d%.,]$') do
        table.insert(digits, 1, pieces[k].t)
        k = k - 1
    end
    if #digits == 0 or not digits[#digits]:match('%d') then return nil end
    return table.concat(digits), k
end

local NO_SPACE_BEFORE = '^[%s%]%)/,%.!%?:;~"\'%-]'
local NO_SPACE_AFTER = '[%s%[%(/~"\'%-]$'

local function join(pieces)
    local out, space_next = {}, false
    local last = ''
    for _, p in ipairs(pieces) do
        local t = p.t
        if p.en and not p.glue then
            if last ~= '' and not last:match(NO_SPACE_AFTER) then out[#out + 1] = ' ' end
            out[#out + 1] = t
            space_next = true
        else
            if space_next and not t:match(NO_SPACE_BEFORE) and t ~= '' then out[#out + 1] = ' ' end
            out[#out + 1] = t
            space_next = p.glue and true or false
        end
        if t ~= '' then last = t end
    end
    return (table.concat(out):gsub('  +', ' '))
end

-- Returns the translated line and how many terms were translated.
local function translate_units(units)
    local pieces, hits = {}, 0
    local n, i = #units, 1
    local prev_boundary = true   -- may a solo term start here?

    local function emit_en(t, glue)
        pieces[#pieces + 1] = {t = t, en = true, glue = glue}
        hits = hits + 1
        prev_boundary = true
    end

    while i <= n do
        local u = units[i]
        local handled = false

        -- number + suffix (50万, 3人, 21時 ...)
        if u.cp and is_word(u.cp) then
            local num, keep, circled = take_number(pieces)
            if num then
                for _, sfx in ipairs(SUFFIX) do
                    local key, len = sfx[1], #cp_list(sfx[1])
                    if i + len - 1 <= n and key_at(units, i, len) == key then
                        if circled and (sfx.multiply or sfx.prefix) then
                            -- these rewrite the number itself (50万 -> 500k, 1章 -> Vol. 1),
                            -- which would throw away the circled digit; leave them alone
                            break
                        elseif circled then
                            -- keep ③ on screen and just add the counter word
                            emit_en(((num == '1' and sfx.one and not sfx.replace) and sfx.one or sfx[2]):gsub('^ ', ''), sfx.glue)
                        elseif sfx.multiply then
                            local v = tonumber((num:gsub(',', '')))
                            if v then
                                for k = #pieces, keep + 1, -1 do pieces[k] = nil end
                                emit_en(short_number(v * sfx[2]))
                            end
                        elseif sfx.prefix then
                            for k = #pieces, keep + 1, -1 do pieces[k] = nil end
                            emit_en(sfx[2] .. num)
                        elseif num == '1' and sfx.one then
                            if sfx.replace then
                                for k = #pieces, keep + 1, -1 do pieces[k] = nil end
                            end
                            emit_en((sfx.one:gsub('^ ', '')))
                        else
                            emit_en((sfx[2]:gsub('^ ', '')), sfx.glue)
                        end
                        i = i + len
                        handled = true
                        break
                    end
                end
            end
        end

        -- ・・ (two or more) is an ellipsis; a single ・ stays a separator (/)
        if not handled and u.cp == 0x30FB and units[i + 1] and units[i + 1].cp == 0x30FB then
            local j = i
            while units[j] and units[j].cp == 0x30FB do j = j + 1 end
            pieces[#pieces + 1] = {t = '...'}
            prev_boundary = true
            i = j
            handled = true
        end

        -- w / ww / www right after Japanese (or a kaomoji) is laughter
        if not handled and (u.cp == 0x77 or u.cp == 0xFF57) then
            local j = i
            while units[j] and (units[j].cp == 0x77 or units[j].cp == 0xFF57) do j = j + 1 end
            local before, after = units[i - 1], units[j]
            local before_ok = before and (before.cp == nil or before.cp >= 0x80
                or before.s:match('^[%)%!%?~]$') ~= nil)
            local after_ok = after == nil or after.cp == nil or after.cp >= 0x80
                or not string.char(after.cp):match('%w')
            if before_ok and after_ok then
                emit_en('lol')
                i = j
                handled = true
            end
        end

        if not handled then
            local e, len = match_at(units, i)
            if e and e.solo then
                -- a run of stand-alone terms, e.g. 白赤コ
                local run, j = {}, i
                while j <= n do
                    local ej, lj = match_at(units, j)
                    if ej and ej.solo then
                        run[#run + 1] = ej; j = j + lj
                    elseif #run > 0 and units[j].s == 'か' then
                        -- 白か黒 = "WHM or BLM": か joins two stand-alone terms
                        local ek = match_at(units, j + 1)
                        if ek and ek.solo then run[#run + 1] = {en = 'or'}; j = j + 1 else break end
                    else
                        break
                    end
                end
                local nxt, after_ok = units[j], true
                if nxt and not is_boundary(nxt) then
                    local ej = match_at(units, j)
                    after_ok = (ej ~= nil and not ej.solo)
                end
                if prev_boundary and after_ok then
                    for _, ej in ipairs(run) do emit_en(ej.en) end
                    i = j
                else
                    pieces[#pieces + 1] = {t = u.s}
                    prev_boundary = false
                    i = i + 1
                end
            elseif e then
                emit_en(e.en)
                i = i + len
            else
                local t = normalize(u)
                -- Question phrases already translate with their "?" (want to go?),
                -- so drop the player's own ？ right after one, even past a ~ or ー,
                -- instead of printing "??".
                local skip = false
                if t == '?' then
                    local k = #pieces
                    -- ー is multi-byte, so it can't go inside a Lua [] character class
                    while k >= 1 and not pieces[k].en
                        and (pieces[k].t:match('^[~%-]$') or pieces[k].t == 'ー') do k = k - 1 end
                    skip = k >= 1 and pieces[k].en and pieces[k].t:sub(-1) == '?'
                end
                if not skip then
                    local piece = {t = t}
                    -- ①-⑳ (U+2460-2473): remember the value for take_number()
                    if u.cp and u.cp >= 0x2460 and u.cp <= 0x2473 then piece.circled = tostring(u.cp - 0x245F) end
                    pieces[#pieces + 1] = piece
                end
                prev_boundary = is_boundary(u)
                i = i + 1
            end
        end
    end
    return join(pieces), hits
end

-- Translates a whole chat line. Returns text, hits, was_shift_jis, diag.
-- Chat text can reach addons as Shift-JIS (other Windower addons match chat
-- against Shift-JIS strings), so anything that is not valid UTF-8 is
-- converted. The converted text is used whenever it contains Japanese, even
-- if FFXI-specific bytes (colors, auto-translate brackets) leave a few
-- unconvertible bytes behind; decode() passes those through untouched.
local function translate_line(text)
    local diag = {utf8 = is_valid_utf8(text), conv = 'no'}
    local sjis = false
    if not diag.utf8 then
        if windower.from_shift_jis then
            local ok, converted, status = pcall(sjis_to_utf8, text)
            if ok and type(converted) == 'string' then
                diag.conv = status
                if has_japanese(decode(converted)) then text, sjis = converted, true end
            else
                diag.conv = 'error'
            end
        else
            diag.conv = 'missing'
        end
    end
    -- A loose dakuten/handakuten (゛ U+309B, ゜ U+309C) is never part of a word:
    -- it shows up as a typo (オデ゛C) or as decoration (全部のせ゛゛) and would
    -- otherwise break dictionary matches, so drop it before matching.
    if sjis or diag.utf8 then
        text = text:gsub('\227\130[\155\156]', '')
    end
    if sjis or diag.utf8 then text = fold_width(text) end
    local units = decode(text)
    diag.jp = has_japanese(units)
    if not diag.jp then return text, 0, sjis, diag end
    local out, hits = translate_units(units)
    return out, hits, sjis, diag
end

------------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------------

local function chat(msg)
    windower.add_to_chat(settings.msg_color, windower.to_shift_jis('[JPChat] ' .. msg))
end

local function hex(s, n)
    local out = {}
    for k = 1, math.min(#s, n) do out[#out + 1] = string.format('%02X', s:byte(k)) end
    return table.concat(out, ' ') .. (#s > n and ' ..' or '')
end

-- Debug report for one line: console always, chat log too so it can't be missed.
local function report(msg)
    print('JPChat: ' .. msg)
    windower.add_to_chat(settings.msg_color, '[JPChat dbg] ' .. msg)
end

local function show_english(mode, translated)
    local line = utf8_to_sjis(MARKER .. translated)
    -- Printed slightly later so it lands under the original line. If the
    -- scheduler is unavailable, print immediately instead.
    local ok = pcall(coroutine.schedule, function() windower.add_to_chat(mode, line) end, 0.1)
    if not ok then windower.add_to_chat(mode, line) end
end

windower.register_event('incoming text', function(original, modified, original_mode, modified_mode, blocked)
    local text = (type(modified) == 'string' and modified ~= '') and modified or original
    if type(text) ~= 'string' then return end
    if text:find('[JPChat', 1, true) or text:find(MARKER, 1, true) then return end   -- our own output

    -- Debug looks only at lines with non-ASCII text (color and auto-translate
    -- codes don't count), so combat spam and timestamps are skipped.
    local dbg = false
    if settings.debug then
        local bare = text:gsub('\253[^\253]*\253', ''):gsub('[\30\31\127].', '')
        dbg = bare:find('[\128-\255]') ~= nil
    end
    local function why(reason, hits, diag)
        if not dbg then return end
        diag = diag or {}
        report(('mode %s/%s %s | blocked=%s utf8=%s conv=%s jp=%s terms=%s | %s'):format(
            tostring(original_mode), tostring(modified_mode), reason, tostring(blocked),
            tostring(diag.utf8), tostring(diag.conv), tostring(diag.jp), tostring(hits or '-'),
            hex(text, 24)))
    end

    if not settings.enabled then return why('skipped: off') end
    if blocked then return why('skipped: hidden by another addon') end
    if not (settings.all_lines or watched_modes[original_mode]) then
        return why('skipped: channel not watched')
    end

    local translated, hits, sjis, diag = translate_line(text)
    if hits == 0 then return why('no terms matched', hits, diag) end
    if not settings.partial and has_japanese(decode(translated)) then
        return why('skipped: partial off', hits, diag)
    end
    why('translated', hits, diag)

    if settings.display == 'replace' then
        -- The tag marks lines JPChat changed; lines with nothing translated never
        -- get here, so they show untouched and untagged.
        local out = settings.tag and (MARKER .. translated) or translated
        if sjis then out = utf8_to_sjis(out) end
        -- Windower lets this event return a new mode along with the text, which is
        -- what applies the color setting in replace mode. 'same' keeps the
        -- line's own mode (and so its own chat window).
        if settings.color ~= 'same' then return out, settings.color end
        return out
    end
    show_english(settings.color == 'same' and modified_mode or settings.color, translated)
end)

windower.register_event('load', function()
    build_dictionary()
    if windower.ffxi.get_info().logged_in then load_settings() else rebuild_modes() end
end)

windower.register_event('login', function()
    load_settings()
end)

------------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------------

local HELP = {
    '//jpc on | off                 turn translation on/off',
    '//jpc display below | replace  English under the line, or replace it',
    '//jpc channel <name> on | off  channels: ' .. table.concat(CHANNEL_ORDER, ', '),
    '//jpc channel all on | off     every chat channel at once',
    '//jpc alllines on | off        any chat log line with Japanese (not only chat)',
    '//jpc partial on | off         show lines that still contain some Japanese',
    '//jpc color <number> | same    chat mode/color for English lines (same = same window as original)',
    '//jpc msgcolor <number>        chat mode/color for JPChat messages (e.g. 9 for say)',
    '//jpc tag on | off             replace mode: start translated lines with [EN]',
    '//jpc colors [from to]         show a sample line in each chat mode (default: chat channels)',
    '//jpc test <text>              translate text locally and show it',
    '//jpc reload                   reload dictionaries (incl. data/custom.lua)',
    '//jpc save                     save settings for this character',
    '//jpc status                   show current settings',
    '//jpc debug on | off           report how each Japanese line is handled (console + chat)',
}

local function onoff(v)
    if v == 'on' or v == 'true' then return true end
    if v == 'off' or v == 'false' then return false end
    return nil
end

windower.register_event('addon command', function(cmd, ...)
    local args = {...}
    cmd = cmd and cmd:lower() or 'help'

    if cmd == 'on' or cmd == 'off' then
        settings.enabled = (cmd == 'on')
        chat('translation ' .. cmd)
    elseif cmd == 'display' and (args[1] == 'below' or args[1] == 'replace') then
        settings.display = args[1]
        chat('display: ' .. args[1])
    elseif cmd == 'channel' and args[1] then
        local name, v = args[1]:lower(), onoff(args[2] and args[2]:lower())
        if v == nil then chat('use: //jpc channel <name> on|off') return end
        if name == 'all' then
            for ch in pairs(CHANNELS) do settings.channels[ch] = v end
        elseif CHANNELS[name] then
            settings.channels[name] = v
        else
            chat('unknown channel; use one of: ' .. table.concat(CHANNEL_ORDER, ', '))
            return
        end
        rebuild_modes()
        chat('channel ' .. name .. ': ' .. (v and 'on' or 'off'))
    elseif cmd == 'alllines' then
        local v = onoff(args[1] and args[1]:lower())
        if v == nil then chat('use: //jpc alllines on|off') return end
        settings.all_lines = v
        chat('all lines: ' .. (v and 'on' or 'off'))
    elseif cmd == 'msgcolor' and tonumber(args[1]) then
        settings.msg_color = tonumber(args[1])
        chat('message color: ' .. settings.msg_color)
    elseif cmd == 'tag' then
        local v = onoff(args[1] and args[1]:lower())
        if v == nil then chat('use: //jpc tag on|off') return end
        settings.tag = v
        chat('[EN] tag in replace mode: ' .. (v and 'on' or 'off'))
    elseif cmd == 'colors' then
        -- Colors come from each player's own FFXI config, so there is no fixed
        -- number->color chart: printing a sample in each mode lets you pick by eye.
        -- Lines start with [JPChat] so JPChat never tries to translate them.
        local from, to = tonumber(args[1]), tonumber(args[2])
        local modes = {}
        if from then
            to = to or from
            if to < from then from, to = to, from end
            if to - from > 49 then to = from + 49 end   -- cap to avoid flooding the log
            for m = math.max(1, from), math.min(255, to) do modes[#modes + 1] = m end
        else
            for _, ch in ipairs({'say', 'shout', 'yell', 'tell', 'party', 'linkshell', 'emote',
                                 'unity', 'linkshell2'}) do
                modes[#modes + 1] = FALLBACK_MODES[ch]
            end
            modes[#modes + 1] = 207
        end
        for _, m in ipairs(modes) do
            windower.add_to_chat(m, ('[JPChat] mode %d: [EN] sample translated line'):format(m))
        end
        chat('pick one with //jpc color <number>, or //jpc colors <from> <to> for a range (max 50)')
    elseif cmd == 'partial' then
        local v = onoff(args[1] and args[1]:lower())
        if v == nil then chat('use: //jpc partial on|off') return end
        settings.partial = v
        chat('partial translations: ' .. (v and 'shown' or 'hidden'))
    elseif cmd == 'color' and args[1] then
        if args[1]:lower() == 'same' then
            settings.color = 'same'
        elseif tonumber(args[1]) then
            settings.color = tonumber(args[1])
        else
            chat('use: //jpc color <number>|same') return
        end
        chat('color: ' .. tostring(settings.color))
    elseif cmd == 'debug' then
        settings.debug = onoff(args[1] and args[1]:lower()) or false
        chat('debug: ' .. (settings.debug and 'on' or 'off'))
    elseif cmd == 'test' and #args > 0 then
        local out, hits = translate_line(table.concat(args, ' '))
        chat(('%s  (%d terms)'):format(out, hits))
    elseif cmd == 'reload' then
        build_dictionary()
        chat(('dictionary reloaded: %d game names, %d job names, %d built-in, %d custom')
            :format(counts.res or 0, counts.jobs or 0, counts.builtin or 0, counts.custom or 0))
    elseif cmd == 'save' then
        local ok, info = save_settings()
        chat(ok and ('saved for this character') or ('could not save: ' .. tostring(info)))
    elseif cmd == 'status' then
        local on = {}
        for _, ch in ipairs(CHANNEL_ORDER) do if settings.channels[ch] then on[#on + 1] = ch end end
        chat(('%s | display %s | color %s | all lines %s | partial %s | tag %s'):format(
            settings.enabled and 'on' or 'off', settings.display, tostring(settings.color),
            settings.all_lines and 'on' or 'off', settings.partial and 'on' or 'off',
            settings.tag and 'on' or 'off'))
        chat('channels: ' .. (#on > 0 and table.concat(on, ', ') or 'none'))
        chat(('dictionary: %d game names, %d job names, %d built-in, %d custom')
            :format(counts.res or 0, counts.jobs or 0, counts.builtin or 0, counts.custom or 0))
    else
        for _, line in ipairs(HELP) do chat(line) end
    end
end)

-- Only set by the offline test harness, never in game.
if JPCHAT_TESTING then
    JPCHAT_TESTING.translate_line = translate_line
    JPCHAT_TESTING.build_dictionary = build_dictionary
    JPCHAT_TESTING.counts = function() return counts end
end
