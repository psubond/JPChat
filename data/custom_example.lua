--[[
Your own JPChat dictionary.

Copy this file to data/custom.lua (same folder) and add entries. Save it as
UTF-8. Your entries override the built-in dictionary and the game names.
After editing, type //jpc reload in game.

  { 'Japanese', 'English' }
  { 'Japanese', 'English', solo = true }   -- only when it stands alone

The entries below are examples. Check each one against what you actually see
in chat before relying on it.
]]

return {
    { 'ソーティ', 'Sortie' },
    { '黒門', 'Black Gate' },     -- example of a custom shorthand
}
