-- The website keeps normal Markdown. These wrappers apply only to the print edition.
local function raw(text)
  return pandoc.RawInline("typst", text)
end

local function macro(name, arguments)
  local line = pandoc.Inlines({raw(name)})
  for _, argument in ipairs(arguments) do
    line:insert(raw("["))
    line:extend(argument)
    line:insert(raw("]"))
  end
  return pandoc.Para(line)
end

local function contact(div)
  local lines = {pandoc.Inlines({})}
  for _, inline in ipairs(div.content[1].content) do
    if inline.t == "LineBreak" then
      table.insert(lines, pandoc.Inlines({}))
    elseif inline.t == "Strong" and #lines == 1 then
      lines[1]:extend(inline.content)
    elseif inline.t == "Str" and inline.text == "|" then
      lines[#lines]:insert(raw("#h(6pt)|#h(6pt)"))
    else
      lines[#lines]:insert(inline)
    end
  end
  return macro("#contact", lines)
end

local function title_and_date(block)
  if not block or block.t ~= "Para" then return end
  local title, date = pandoc.Inlines({}), pandoc.Inlines({})
  local target = title
  for _, inline in ipairs(block.content) do
    if inline.t == "Str" and inline.text == "·" then
      target = date
    else
      target:insert(inline)
    end
  end
  if #date == 0 or #title == 0 then return end
  if title[#title].t == "Space" then title:remove() end
  if date[1].t == "Space" then date:remove(1) end
  return title, date
end

local function format_link(link)
  if link.target:match("^https?://doi%.org/") and pandoc.utils.stringify(link) == link.target then
    return pandoc.Link({raw("#article-mark")}, link.target, "Article DOI")
  end
  if link.target:match("newagebd%.net") or link.target:match("unb%.com%.bd") then
    local label = pandoc.Inlines({raw("#text(fill: black)[")})
    label:extend(link.content)
    label:insert(raw("]"))
    return pandoc.Link(label, link.target, link.title)
  end
end

local references = {
  ["Peer-Reviewed Journal Article"] = true,
  ["Peer-Reviewed Journal Articles"] = true,
  ["Working Papers"] = true,
  ["Manuscripts in Preparation"] = true,
  ["Conference Presentations"] = true,
}

function Pandoc(doc)
  doc.meta.title = nil
  doc = doc:walk({Link = format_link})
  local out, section = pandoc.Blocks({}), nil
  local i = 1
  while i <= #doc.blocks do
    local b = doc.blocks[i]
    if b.t == "Div" and b.classes:includes("cv-contact") then
      out:insert(contact(b))
    elseif b.t == "Header" and b.level == 2 then
      local first = section == nil
      if section then out:insert(pandoc.RawBlock("typst", "]")) end
      section = pandoc.utils.stringify(b)
      local line = pandoc.Inlines({raw(first and "#section(first: true)[" or "#section[")})
      line:extend(b.content)
      line:insert(raw("]["))
      out:insert(pandoc.Para(line))
    elseif b.t == "Para" and references[section] then
      out:insert(macro("#citation", {b.content}))
    else
      local title, date = title_and_date(b)
      if title then
        local following = doc.blocks[i + 1]
        local args = {title, date}
        if following and following.t == "Para" and not title_and_date(following)
            and following.content[1].t ~= "Strong" then
          table.insert(args, following.content)
          i = i + 1
        end
        out:insert(macro("#dated", args))
      else
        out:insert(b)
      end
    end
    i = i + 1
  end
  if section then out:insert(pandoc.RawBlock("typst", "]")) end
  doc.blocks = out
  return doc
end
