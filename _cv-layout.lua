-- Transform the site's CV Markdown for the PDF.
local function raw(s) return pandoc.RawInline("typst", s) end
local function append(out, content)
  if type(content) == "string" then
    out:insert(pandoc.Str(content))
  else
    out:extend(content)
  end
end

local function macro(name, ...)
  local v = pandoc.Inlines({raw("#" .. name)})
  for _, part in ipairs({...}) do
    v:insert(raw("["))
    append(v, part)
    v:insert(raw("]"))
  end
  return pandoc.Para(v)
end

local function trim(s) return s:match("^%s*(.-)%s*$") end
local function split(s, sep)
  local a = {}
  for v in s:gmatch("[^" .. sep .. "]+") do
    if trim(v) ~= "" then table.insert(a, trim(v)) end
  end
  return a
end

-- Keep the email and website as clickable links from the source.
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
  return macro("contact", table.unpack(lines))
end

local function entry(b, section)
  if not b or b.t ~= "Para" then return nil end
  local name, date = pandoc.Inlines({}), pandoc.Inlines({})
  local dest = name
  for _, el in ipairs(b.content) do
    if el.t == "Str" and el.text == "·" then
      dest = date
    else
      dest:insert(el)
    end
  end
  if #date == 0 or #name == 0 then return nil end
  if name[#name].t == "Space" then name:remove() end
  if date[1].t == "Space" then date:remove(1) end
  -- Let the new column width control line breaks within titles.
  local title = pandoc.Span(name):walk({LineBreak = function() return pandoc.Space() end})
  local range = pandoc.utils.stringify(date)
  local start, finish = range:match("^(.-%d%d%d%d–)(%a+ %d%d%d%d)$")
  if start then
    date = pandoc.Inlines({pandoc.Str(start), pandoc.LineBreak(), pandoc.Str(finish)})
  end
  -- Keep intentional breaks before long course subtitles or affiliations.
  if section == "Professional Affiliations" or section == "Teaching Experience" or
     (section == "Awards, Fellowships and Scholarships" and
      pandoc.utils.stringify(name):match("^Merit List")) then
    return name, date
  end
  return title.content, date
end

local function education(title)
  -- Bold the degree only.
  if title[1].t == "Strong" then
    local degree, field = pandoc.utils.stringify(title[1]):match("^(.-,)%s+(.+)$")
    if degree then
      local parts = pandoc.Inlines({pandoc.Strong(degree),pandoc.Space(),pandoc.Str(field)})
      for i = 2, #title do parts:insert(title[i]) end
      return parts
    end
  end
  return title
end

local function interest_grid(blocks, i)
  local cols = {}
  while blocks[i] and blocks[i].t == "Para" do
    local label, data = pandoc.utils.stringify(blocks[i]):match("^(.-):%s+(.+)$")
    if not label then break end
    local col = pandoc.Inlines({pandoc.Emph(label)})
    for _, item in ipairs(split(data, ";")) do
      col:insert(pandoc.LineBreak())
      col:insert(pandoc.Str(item))
    end
    table.insert(cols,col)
    i = i + 1
  end
  if #cols == 3 then return macro("interests", cols[1], cols[2], cols[3]), i end
end

local citations = {
  ["Peer-Reviewed Journal Article"] = true,
  ["Peer-Reviewed Journal Articles"] = true,
  ["Working Papers"] = true,
  ["Manuscripts in Preparation"] = true,
  ["Conference Presentations"] = true,
}

local function format_link(link)
  -- Show the full, clickable DOI URL in print, including links labeled "DOI".
  if link.target:lower():match("^https?://doi%.org/") or
     link.target:lower():match("^https?://dx%.doi%.org/") then
    local label = trim(pandoc.utils.stringify(link))
    if label == link.target then return link end
    local full = pandoc.Link({pandoc.Str(link.target)}, link.target, link.title)
    if label:lower() == "doi" or label:match("^10%.%d+/") then return full end
    -- Keep an article title if the author used it as the link text.
    return pandoc.Inlines({link, pandoc.Space(), full})
  end
  if link.target:match("newagebd%.net") or link.target:match("unb%.com%.bd") then
    local label = pandoc.Inlines({raw("#text(fill: black)[")})
    label:extend(link.content)
    label:insert(raw("]"))
    return pandoc.Link(label, link.target, link.title)
  end
end

function Pandoc(doc)
  doc.meta.title = nil
  doc = doc:walk({Link=format_link})
  local out, s, i = pandoc.Blocks({}), "", 1
  local function emit(b) out:insert(b) end
  while i <= #doc.blocks do
    local b = doc.blocks[i]
    if b.t == "Div" and b.classes:includes("cv-contact") then
      emit(contact(b))
    elseif b.t == "Header" and b.level == 2 then
      s = pandoc.utils.stringify(b)
      if s == "Manuscripts in Preparation" or s == "Conference Presentations" or
         s == "Awards, Fellowships and Scholarships" then
        emit(pandoc.RawBlock("typst", "#pagebreak(weak: true)"))
      end
      if s:match("^Peer%-Reviewed Journal Article") then
        emit(macro("section", "Publications"))
        emit(macro("subhead", b.content))
      else
        emit(macro("section", b.content))
      end
      if s == "Research Interests" then
        local grid, next_i = interest_grid(doc.blocks, i+1)
        if grid then emit(grid) i = next_i - 1 end
      end
    elseif b.t == "Para" and citations[s] then
      local tag = s:match("^Peer") and "article" or "citation"
      if s == "Manuscripts in Preparation" then tag = "manuscript" end
      if s == "Conference Presentations" then tag = "conference" end
      emit(macro(tag, b.content))
    elseif b.t == "Para" then
      local title, date = entry(b, s)
      if title then
        if s == "Education" then title = education(title) end
        local following, details = doc.blocks[i+1], nil
        if following and following.t == "Para" and not entry(following)
           and following.content[1].t ~= "Strong" then
          details = following.content
          if s == "Research Funding" or s == "Research Experience" then
            -- Put the funder on a new line after the role and PI.
            for j = #details, 1, -1 do
              if details[j].t == "Str" and details[j].text == "|" then
                details[j] = pandoc.LineBreak()
                if details[j+1] and details[j+1].t == "Space" then details:remove(j+1) end
                if details[j-1] and details[j-1].t == "Space" then details:remove(j-1) end
                break
              end
            end
          end
          i = i + 1
        end
        local name = "dated"
        if s == "Education" then name = "degree" end
        if s == "Teaching Experience" then name = "teaching" end
        if s == "Research Funding" or s == "Research Experience" then name = "project" end
        if s == "Awards, Fellowships and Scholarships" then name = "award" end
        emit(macro(name, date, title, details or ""))
      elseif s == "Leadership and Service" then
        emit(macro("dated", "", b.content, ""))
      elseif s == "Teaching Areas" then
        local items = split(pandoc.utils.stringify(b), ";")
        local cols, n = {}, math.ceil(#items / 3)
        for k=1,3 do
          local col = pandoc.Inlines({})
          for j=(k-1)*n+1,math.min(k*n,#items) do
            if #col > 0 then col:insert(pandoc.LineBreak()) end
            col:insert(pandoc.Str(items[j]))
          end
          table.insert(cols, col)
        end
        emit(macro("teachingareas", cols[1],cols[2],cols[3]))
      elseif s == "References" then
        emit(macro("person", b.content))
      elseif s == "Dissertation" and b.content[1].t == "Strong" then
        emit(macro("disstitle", b.content))
      else
        emit(macro("prose", b.content))
      end
    elseif b.t ~= "RawBlock" or b.format == "typst" then
      emit(b)
    end
    i = i+1
  end
  doc.blocks = out
  return doc
end
