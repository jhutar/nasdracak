-- cards.lua — Pandoc Lua filter: ::: dndspell ::: blocks -> A6 card boxes.
--
-- Companion to tools/dnd-templating/template/card.latex and
-- template/dndcards.sty. Run TOGETHER with boxes.lua (dndmonster/dnditem
-- keep working unchanged on cards). The adventure pipeline is untouched.
--
-- Format (mirrors the dndmonster div from boxes.lua):
--
--   ::: dndspell
--   name: Vicious Mockery
--   level: 0
--   school: Enchantment
--   casting_time: 1 action
--   range: 60 feet
--   components: V
--   duration: Instantaneous
--   concentration: false
--   ritual: false
--   damage: 1d4 psychic
--   save: WIS
--   save_success: none
--
--   ---
--   Body: regular markdown (description).
--   :::
--
-- Keys: name (required), level, school, casting_time, range, components,
-- duration, concentration, ritual, damage, save, save_success.
-- Metadata becomes \DndSpell* commands; the body stays real markdown.
--
-- New card types later = add a div handler here + an env in dndcards.sty
-- (the page border in card.latex comes for free).

-- Escape a plain string for use inside a LaTeX argument.
local function esc(s)
  s = s:gsub('\\', '\\\\')
  s = s:gsub('{', '\\{')
  s = s:gsub('}', '\\}')
  s = s:gsub('#', '\\#')
  s = s:gsub('%$', '\\$')
  s = s:gsub('%&', '\\&')
  s = s:gsub('%%', '\\%')
  s = s:gsub('~~', '\\textasciitilde{}')
  s = s:gsub('_', '\\textunderscore')
  s = s:gsub('%^', '\\textasciicircum')
  s = s:gsub('|', '\\textbar{}')
  return s
end

-- Concatenate plain text of inlines (emph/strong flattened, breaks -> \n).
local function textof(inls, a, b)
  local buf = {}
  local function add(x)
    if x.t == 'Str' then
      buf[#buf + 1] = x.text
    elseif x.t == 'Space' then
      buf[#buf + 1] = ' '
    elseif x.t == 'LineBreak' or x.t == 'SoftBreak' then
      buf[#buf + 1] = '\n'
    elseif x.t == 'Emph' or x.t == 'Strong' or x.t == 'Strikeout' then
      for _, y in ipairs(x.c) do add(y) end
    elseif x.t == 'Code' then
      buf[#buf + 1] = x.text
    end
  end
  for i = a, b do
    if i <= #inls and i >= 1 then add(inls[i]) end
  end
  return table.concat(buf)
end

-- Plain text of a Para/Plain block.
local function blocktext(el)
  if el.t == 'Para' or el.t == 'Plain' then
    return textof(el.c, 1, #el.c)
  end
  return ''
end

-- Localized card chrome: spell metadata labels, subtitle, badges and the
-- save strip. The active variant is picked from the input filename -- the
-- repo convention for a Czech variant is `*-cz.md` (cf. adventure-cz.md);
-- everything else renders English. (Pandoc runs Div callbacks before Meta,
-- so the frontmatter `lang:` is not yet available inside this filter; the
-- template still reads it for babel/hyphenation.) Czech terms mirror
-- template/dndczech.sty and the adventure translations.
local STRINGS = {
  english = {
    meta = {
      casting_time = 'Casting Time',
      range = 'Range',
      components = 'Components',
      duration = 'Duration',
    },
    cantrip = 'Cantrip',
    level = 'Level ',
    tags = { concentration = 'Concentration', ritual = 'Ritual' },
    damage = 'Damage:',
    saving_throw = 'SAVING THROW',
    dc_formula = 'DC = 8 + Spellcasting Ability Modifier + Proficiency Bonus',
    on_success = 'On a successful save:',
    success = { none = 'no effect', half = 'half damage' },
    ability = { STR='STR', DEX='DEX', CON='CON', INT='INT', WIS='WIS', CHA='CHA' },
  },
  czech = {
    meta = {
      casting_time = 'Sesílací čas',
      range = 'Dosah',
      components = 'Komponenty',
      duration = 'Trvání',
    },
    cantrip = 'Kantrip',
    level = 'Úroveň ',
    tags = { concentration = 'Soustředění', ritual = 'Rituál' },
    damage = 'Poškození:',
    saving_throw = 'ZÁCHRANNÝ HOD',
    dc_formula = 'DC = 8 + Modifikátor sesílací vlastnosti + Bonus za zdatnost',
    on_success = 'Při úspěšném záchranném hodu:',
    success = { none = 'žádný účinek', half = 'poloviční poškození' },
    ability = { STR='SÍLA', DEX='ZRUK', CON='KON', INT='INT', WIS='MUD', CHA='KAR' },
  },
}
-- Document language for the card chrome.
local function detect_lang()
  local files = PANDOC_STATE and PANDOC_STATE.input_files or {}
  local name = files[1] and tostring(files[1]) or ''
  if name:match('%-cz%.md$') then return 'czech' end
  return 'english'
end
local S = STRINGS[detect_lang()]

-- Metadata rows, in this fixed display order (label text localized via S.meta).
local META_ORDER = { 'casting_time', 'range', 'components', 'duration' }

-- Split leading 'key: value' lines off the block text; return keys + the
-- index of the first non-key line (mirrors boxes.lua dndmonster parsing).
local function parse_keys(lines)
  local keys = {}
  local i = 1
  while lines[i] do
    local k, v = lines[i]:match('^([%a_]+)%s*:%s*(.*)$')
    if not k then break end
    keys[k] = v
    i = i + 1
  end
  return keys, i
end

local function div(div)
  local cls = div.classes[1]
  if not cls or cls ~= 'dndspell' or #div.content == 0 then return nil end

  local first = div.content[1]
  if not (first and (first.t == 'Para' or first.t == 'Plain')) then
    pandoc.log.warn('dndspell: first block must be plain key: value lines')
    return nil
  end
  local lines = {}
  for line in (blocktext(first) .. '\n'):gmatch('([^\n]*)\n') do
    lines[#lines + 1] = line
  end
  local keys = parse_keys(lines)
  if not keys.name then
    pandoc.log.warn('dndspell: missing required key "name"')
    return nil
  end

  -- body = everything after the key block (optional '---' separator skipped)
  local body = {}
  local start = 2
  if div.content[start] and div.content[start].t == 'HorizontalRule' then
    start = start + 1
  end
  for j = start, #div.content do body[#body + 1] = div.content[j] end

  local mid = pandoc.List{}

  -- subtitle: "Cantrip · Enchantment" / "Level 2 · Evocation"
  local sub = {}
  if keys.level == '0' then
    sub[#sub + 1] = S.cantrip
  elseif keys.level then
    sub[#sub + 1] = S.level .. keys.level
  end
  if keys.school then sub[#sub + 1] = keys.school end
  if #sub > 0 then
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndSpellSubtitle{' .. esc(table.concat(sub, ' · ')) .. '}')
  end

  for _, k in ipairs(META_ORDER) do
    if keys[k] then
      mid[#mid + 1] = pandoc.RawBlock('latex',
        '\\DndSpellMeta{' .. esc(S.meta[k]) .. '}{' .. esc(keys[k]) .. '}')
    end
  end

  -- concentration / ritual badges
  local tags = {}
  for _, k in ipairs({ 'concentration', 'ritual' }) do
    if keys[k] == 'true' or keys[k] == 'yes' then
      tags[#tags + 1] = S.tags[k]
    end
  end
  if #tags > 0 then
    local raw = '\\par\\noindent'
    for _, t in ipairs(tags) do raw = raw .. '\\DndSpellTag{' .. t .. '}' end
    mid[#mid + 1] = pandoc.RawBlock('latex', raw)
  end

  -- rule separating metadata from the description
  mid[#mid + 1] = pandoc.RawBlock('latex', '\\par\\medskip\\noindent\\DndMonsterLine')

  mid:extend(body)

  -- footer: damage line, then the "how to roll it" save strip
  if keys.damage then
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndSpellDamage{' .. esc(S.damage) .. '}{' .. esc(keys.damage) .. '}')
  end
  if keys.save then
    local ability = S.ability[keys.save:upper()] or keys.save:upper()
    local success_txt = S.success[keys.save_success or 'none'] or keys.save_success
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndSpellSave{' .. esc(ability .. ' ' .. S.saving_throw) .. '}{' ..
      esc(S.dc_formula) .. '}{' .. esc(S.on_success) .. '}{' ..
      esc(success_txt) .. '}')
  end

  div.classes = {}
  div.attributes = {}
  local out = pandoc.List{
    pandoc.RawBlock('latex', '\\begin{DndSpell}{' .. esc(keys.name) .. '}'),
  }
  out:extend(mid)
  out:insert(pandoc.RawBlock('latex', '\\end{DndSpell}'))
  div.content = out
  return div
end

return { Div = div }
