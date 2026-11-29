# JPChat

By **Psubond**.

A Windower 4 addon that translates Japanese in your chat log into English,
using a dictionary of FFXI terms and common chat shorthand. It covers every
player chat channel, and each one can be switched on or off.

```
Playername : 【募集】オーメン 白 赤 コ @2 テルください
[EN] Playername : [Recruiting] Omen WHM RDM COR @2 please send a tell

Seller : 売ります アレキサンドライト 1個50万ギル 応相談 テルで
[EN] Seller : Selling Alexandrite 1 pc 500k gil negotiable by tell
```

## Install

1. Copy the `JPChat` folder into `Windower/addons/`.
2. In game: `//lua load jpchat` (or add it to your init script).

For multiboxing, load it on each character that should translate. It does not
need to be loaded on every client.

## Compatibility

**Don't run JPChat and Windower's Translate addon at the same time.** Both
rewrite Japanese chat, and Translate changes lines before JPChat sees them
(for example, it turns katakana into romaji and some words into auto-translate
phrases), so JPChat ends up with little or nothing it can match. Unload
Translate (`//lua unload translate`) and take its `lua load translate` line out
of your startup script before using JPChat.

## Client-side only

- It only reads the text Windower is about to show in this client's chat log
  (the `incoming text` event).
- It never reads, injects or changes packets, never sends chat or commands,
  and makes no network connections.
- It has no IPC, so instances never talk to each other. Each client's
  translations and settings are its own, which keeps it safe alongside
  Sandbox when multiboxing.
- The only file it writes is `data/settings_<CharacterName>.lua`, and only
  when you type `//jpc save`. Each character gets its own file, so two clients
  never write the same file.

Nothing it does is visible to the server, because the server never receives
anything from it. Third-party tools are still against Square Enix's terms of
service, and that applies to Windower as a whole.

## Commands (`//jpc` or `//jpchat`)

| Command | What it does |
|---|---|
| `on` / `off` | Turn translation on or off |
| `display below` / `display replace` | Print English under the line (default), or replace the line with it |
| `channel <name> on/off` | say, shout, yell, tell, party, linkshell, linkshell2, unity, emote, assist |
| `channel all on/off` | All channels at once |
| `alllines on/off` | Translate any chat-log line containing Japanese, not just player chat |
| `partial on/off` | Off hides English lines that still contain some untranslated Japanese |
| `color same` / `color <number>` | Chat mode for English lines, in both display modes. Default `same`: each English line uses the same mode as the line it translates, so it lands in the same chat window. The mode sets the color **and** which log window the line goes to, and colors depend on your own FFXI settings |
| `colors` / `colors <from> <to>` | Print a sample line in each chat-channel mode (or in a range, up to 50 at a time) so you can pick a color by eye |
| `tag on/off` | Replace mode: start translated lines with `[EN]` (default on). Lines with nothing translated are never tagged |
| `msgcolor <number>` | Chat mode for JPChat's own messages (status, help, debug); default 207. Use a mode your conversation window shows (e.g. 9) to see them there |
| `test <text>` | Translate text locally and show the result |
| `reload` | Reload the dictionaries, including `data/custom.lua` |
| `save` | Save settings for this character |
| `status` | Show settings and dictionary size |
| `debug on/off` | For every chat line containing Japanese, report the mode, encoding, match count and first bytes, in the console and the chat log. For troubleshooting only, since it is noisy |

## How translation works

Entries are looked up longest match first, in this order (later ones win):

1. **Game names** from your Windower resources: items, spells, abilities,
   weapon skills, zones and key items (about 27,000 names). Names shorter than
   three characters are skipped unless they are katakana, because short kanji
   names (集中, 回避, 二重) are also everyday words.
2. **Job names** from the resources, including the one-character shorthand
   (戦 白 黒 赤 シ ナ 暗 獣 詩 狩 侍 忍 竜 召 青 コ 踊 学 風 剣).
3. **Built-in shorthand** in `dictionary.lua`: recruiting, trading, content
   names, times and common phrases.
4. **Your entries** in `data/custom.lua` (copy `data/custom_example.lua` to
   start). Add `when = {'word'}` to an entry to use it only in lines that also
   contain that word, e.g. `{ '金', 'Kin', solo = true, when = {'オーメン'} }`.

Rules that cut down on mistranslations:

- **One-character shorthand only fires when it stands alone.** 白 赤 コ, 白赤コ@2
  and 白か黒 ("WHM or BLM") translate. 白い (white) does not.
- **Katakana entries don't fire inside longer katakana words.** テル (tell) is
  not translated inside ホテル (hotel). One-character job letters are the
  exception, so job lists like 剣暗シコ (RUN DRK THF COR) still translate.
- **Numbers with counters:** 50万 becomes 500k, 1,500万 becomes 15M, 3人
  becomes 3 people, 21時 becomes 21:00, 2戦 becomes 2 fights, and 1章 becomes
  Vol. 1. Circled numbers stay as typed but still count: ③戦 becomes ③ fights.
- **Some words depend on the content.** The Omen floor-5 bosses are named
  after shogi pieces: 歩 Fu, 香車 Kyou, 桂馬 Kei, 銀 Gin, 金 Kin, 王 Ou. The
  full names always translate. The one-character forms (香 桂 銀 金 王) are
  everyday words, so they become boss names only in a line that mentions
  Omen (オーメン). Anywhere else 銀 is still "Silver".
- Full-width letters and digits match the same as normal ones (おでｃ = おでc),
  and Japanese punctuation is converted (＠３ to @3, 【】 to [ ]).

## Limits

This is a dictionary, not a full translator. Recruiting and trading messages
come out well. Ordinary conversation keeps its Japanese grammar, for example
`AFK します, right away I'll be back`. Player names, LS names and wordplay
stay as written. Use `partial off` if half-translated lines are more noise
than help.

## Known issues

- **Grammar particles** (で, を, ので, ね and so on) stay in Japanese, so
  sentences read as key words with some Japanese mixed in.
- **Words not yet identified:** 台場, ライニング, ムバカ and きこあけ have been
  seen in yells but are left untranslated until their meaning is confirmed.
- **Job letters glued to an unknown word** (for example 剣黒学風 right after で)
  stay in Japanese, because the stand-alone rule that keeps 白い from becoming
  "WHM" also blocks them.

## Sources

- Windower Resources, for game names at runtime: https://github.com/Windower/Resources
- Windower Lua libraries and API wiki: https://github.com/Windower/Lua,
  https://github.com/Windower/Lua/wiki
- BG Wiki, for English names of the Omen bosses and Escutcheons:
  https://www.bg-wiki.com/ffxi/Category:Omen
- `dictionary.lua` is original to JPChat.

License: BSD 3-Clause (see `LICENSE`).
