-- cards.lua — Pandoc Lua filter: ::: dndspell ::: / ::: dndweapon ::: blocks
-- -> A6 card boxes.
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
--   roll: Target rolls a saving throw on WIS against your DC: 8 + ...
--
--   ---
--   Body: regular markdown (description).
--   :::
--
--   ::: dndweapon
--   name: Shortsword
--   type: Martial melee weapon
--   cost: 2 gp
--   damage: 1d6 slashing
--   weight: 2 lb
--   properties: Finesse, Light
--   roll: You attack with 1d20 + Strength or Dexterity Modifier + ...
--
--   ---
--   Body: regular markdown (description).
--   :::
--
-- Keys: name (required), plus per-type keys below. Metadata becomes
-- \DndSpell*/\DndWeapon* commands; `roll` becomes the "How to roll:" strip;
-- the body stays real markdown.
--
-- dndspell keys: name, level, school, casting_time, range, components,
--   duration, concentration, ritual, damage, roll.
-- dndweapon keys: name, type, cost, damage, weight, properties, roll.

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

-- Localized card chrome: metadata labels, subtitle, badges, and the
-- "How to roll:" strip. The active variant is picked from the input filename
-- -- the repo convention for a Czech variant is `*-cz.md` (cf.
-- adventure-cz.md); everything else renders English. (Pandoc runs Div
-- callbacks before Meta, so the frontmatter `lang:` is not yet available
-- inside this filter; the template still reads it for babel/hyphenation.)
-- Czech terms mirror template/dndczech.sty and the adventure translations.
local STRINGS = {
  english = {
    meta = {
      casting_time = 'Casting Time',
      range = 'Range',
      components = 'Components',
      duration = 'Duration',
      cost = 'Cost',
      weight = 'Weight',
      properties = 'Properties',
      range = 'Range',
      mastery = 'Mastery',
    },
    cantrip = 'Cantrip',
    level = 'Level ',
    tags = { concentration = 'Concentration', ritual = 'Ritual' },
    damage = 'Damage:',
    how_to_roll = 'How to roll:',
  },
  czech = {
    meta = {
      casting_time = 'Čas seslání',
      range = 'Dosah',
      components = 'Komponenty',
      duration = 'Trvání',
      cost = 'Cena',
      weight = 'Váha',
      properties = 'Vlastnosti',
      range = 'Dosah',
      mastery = 'Mistrovství',
    },
    cantrip = 'Kantrip',
    level = 'Úroveň ',
    tags = { concentration = 'Soustředění', ritual = 'Rituál' },
    damage = 'Zranění:',
    how_to_roll = 'Jak házet:',
  },
}
-- Document language for the card chrome. Three filenaming conventions are
-- recognized: old `*-cz.md`, the tool's `*-cs-<index>.md` (kind first,
-- e.g. weapon-cs-short-sword.md), and the prefix convention used in this
-- repo's cards/ (lang first, e.g. cs-spells-shield.md, cs-monster-grick.md).
-- The basename is matched, so a `cs-`/`cz-` inside a parent directory path
-- cannot cause a false positive. (Pandoc runs Div callbacks before Meta,
-- so the frontmatter `lang:` is not yet available inside this filter; the
-- template still reads it for babel/hyphenation.)
local function detect_lang()
  local files = PANDOC_STATE and PANDOC_STATE.input_files or {}
  local name = files[1] and tostring(files[1]) or ''
  local base = name:match('[^/]+$') or name
  if base:match('^cs[%-.]') or base:match('^cz[%-.]') or
     base:match('%-cs[%-.]') or base:match('%-cz%.md$') then
    return 'czech'
  end
  return 'english'
end
local S = STRINGS[detect_lang()]

-- Card type configs. Each entry knows how to assemble one card flavour from
-- its parsed keys; everything else (rule line, "How to roll:" strip, body)
-- is shared below.
local CARDS = {
  dndspell = {
    env = 'DndSpell',
    meta = { 'casting_time', 'range', 'components', 'duration' },
    tags = { 'concentration', 'ritual' },
    subtitle = function(keys)
      local sub = {}
      if keys.level == '0' then
        sub[#sub + 1] = S.cantrip
      elseif keys.level then
        sub[#sub + 1] = S.level .. keys.level
      end
      if keys.school then sub[#sub + 1] = keys.school end
      return table.concat(sub, ' · ')
    end,
  },
  dndweapon = {
    env = 'DndWeapon',
    meta = { 'cost', 'weight', 'properties', 'range', 'mastery' },
    subtitle = function(keys)
      return keys.type or ''
    end,
  },
}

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

-- Assemble one card: \begin{DndX}{name} + subtitle + metadata + tags +
-- rule + body + damage line + how-to-roll strip + \end{DndX}.
local function build(div, cfg)
  local first = div.content[1]
  if not (first and (first.t == 'Para' or first.t == 'Plain')) then
    pandoc.log.warn(cfg.env .. ': first block must be plain key: value lines')
    return nil
  end
  local lines = {}
  for line in (blocktext(first) .. '\n'):gmatch('([^\n]*)\n') do
    lines[#lines + 1] = line
  end
  local keys = parse_keys(lines)
  if not keys.name then
    pandoc.log.warn(cfg.env .. ': missing required key "name"')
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

  -- subtitle: spell "Cantrip · Enchantment" / weapon type, etc.
  local sub = cfg.subtitle(keys)
  if sub ~= '' then
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndCardSubtitle{' .. esc(sub) .. '}')
  end

  for _, k in ipairs(cfg.meta) do
    if keys[k] then
      mid[#mid + 1] = pandoc.RawBlock('latex',
        '\\DndCardMeta{' .. esc(S.meta[k] or k) .. '}{' .. esc(keys[k]) .. '}')
    end
  end

  -- concentration / ritual badges (spells only)
  if cfg.tags then
    local tags = {}
    for _, k in ipairs(cfg.tags) do
      if keys[k] == 'true' or keys[k] == 'yes' then
        tags[#tags + 1] = S.tags[k]
      end
    end
    if #tags > 0 then
      local raw = '\\par\\noindent'
      for _, t in ipairs(tags) do raw = raw .. '\\DndCardTag{' .. t .. '}' end
      mid[#mid + 1] = pandoc.RawBlock('latex', raw)
    end
  end

  -- rule separating metadata from the description
  mid[#mid + 1] = pandoc.RawBlock('latex',
    '\\par\\medskip\\noindent\\DndMonsterLine')

  mid:extend(body)

  -- footer: damage line, then the "how to roll" strip
  if keys.damage then
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndCardDamage{' .. esc(S.damage) .. '}{' .. esc(keys.damage) .. '}')
  end
  if keys.roll then
    mid[#mid + 1] = pandoc.RawBlock('latex',
      '\\DndHowToRoll{' .. esc(S.how_to_roll) .. '}{' .. esc(keys.roll) .. '}')
  end

  div.classes = {}
  div.attributes = {}
  local out = pandoc.List{
    pandoc.RawBlock('latex', '\\begin{' .. cfg.env .. '}{' .. esc(keys.name) .. '}'),
  }
  out:extend(mid)
  out:insert(pandoc.RawBlock('latex', '\\end{' .. cfg.env .. '}'))
  div.content = out
  return div
end

local function div(div)
  local cls = div.classes[1]
  local cfg = CARDS[cls]
  if not cfg or #div.content == 0 then return nil end
  return build(div, cfg)
end

return { Div = div }
