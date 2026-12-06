-- Translate the website's Markdown into the two-column PDF layout.
local function literal(text)
  return pandoc.RawInline("typst", text)
end

local function dated_entry(paragraph)
  local line = paragraph.content
  -- Only a standalone title/date line uses a middle dot in this CV.
  local separator
  for i, inline in ipairs(line) do
    if inline.t == "Str" and inline.text == "·" then separator = i end
  end
  if not separator or separator <= 1 or separator >= #line then return nil end
  local title = pandoc.Inlines({})
  local date = pandoc.Inlines({})
  for i = 1, separator - 1 do title:insert(line[i]) end
  for i = separator + 1, #line do date:insert(line[i]) end
  if title[#title].t == "Space" then title:remove() end
  if date[1].t == "Space" then date:remove(1) end
  local macro = title[1] and title[1].t == "Strong" and "#dated[" or "#award["
  local output = pandoc.Inlines({ literal(macro) })
  output:extend(title)
  output:insert(literal("]["))
  output:extend(date)
  output:insert(literal("]"))
  return pandoc.Para(output)
end

local function contact_header(div)
  if not div.classes:includes("cv-contact") then return nil end
  local header = div:walk({ Strong = function(name)
    local text = pandoc.Inlines({ literal('#text(size: 19pt, weight: "bold", smallcaps[') })
    text:extend(name.content)
    text:insert(literal("])"))
    return text
  end })
  local blocks = pandoc.Blocks({ pandoc.RawBlock("typst", "#align(center)[") })
  blocks:extend(header.content)
  blocks:insert(pandoc.RawBlock("typst", "]\n#v(6pt)\n#line(length: 100%, stroke: 0.55pt + luma(75))"))
  return blocks
end

function Pandoc(document)
  document.meta.title = nil -- use the contact header in the PDF
  document = document:walk({ Para = dated_entry, Div = contact_header })
  local output = pandoc.Blocks({})
  local section_open = false
  for _, block in ipairs(document.blocks) do
    if block.t == "Header" and block.level == 2 then
      if section_open then output:insert(pandoc.RawBlock("typst", "]")) end
      local heading = pandoc.Inlines({ literal("#section[") })
      heading:extend(block.content)
      heading:insert(literal("]["))
      output:insert(pandoc.Para(heading))
      section_open = true
    else
      output:insert(block)
    end
  end
  if section_open then output:insert(pandoc.RawBlock("typst", "]")) end
  document.blocks = output
  return document
end
