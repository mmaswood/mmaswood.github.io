-- Responsive homepage portrait for www.maswood.study.
-- Quarto runs this file after rendering. Nothing runs in the visitor’s browser.
-- Keep images/portrait.jpg as the Quarto image and social preview.
-- If you change your photo, replace both WebPs and portrait.jpg together.
-- The supplied WebP files were encoded from the full-size PNG at quality 82.

local output = os.getenv("QUARTO_PROJECT_OUTPUT_DIR")
if not output or output == "" then output = "docs" end
local function target(path) return pandoc.path.join({output, path}) end

local function read(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local bytes = assert(f:read("*a"))
  f:close()
  return bytes
end

local function update(path, bytes)
  if read(path) == bytes then return end
  local tmp = path .. ".portrait-tmp"
  local f = assert(io.open(tmp, "wb"))
  assert(f:write(bytes))
  assert(f:close())
  assert(os.rename(tmp, path))
end

local page = target("index.html")
local html = read(page)
-- An incremental render of another page may have no homepage yet.
if not html then return end

local small, large = "images/portrait-480.webp", "images/portrait-800.webp"
local sizes = "(max-width: 991.98px) 220px, 272px"
local candidates = small .. " 480w, " .. large .. " 800w"
local preload = '<link rel="preload" as="image" type="image/webp" imagesrcset="' ..
  candidates .. '" imagesizes="' .. sizes .. '" fetchpriority="high">'
local source = '<source type="image/webp" srcset="' .. candidates ..
  '" sizes="' .. sizes .. '" />'

-- Handle Quarto's single- or double-quoted attributes without changing
-- other attributes such as alt text, CSS classes or the inline width.
local function attr(tag, name)
  local _, value = tag:match("%s" .. name .. "%s*=%s*([\"'])(.-)%1")
  return value or ""
end
local function is_portrait(path)
  path = path:gsub("[?#].*$", ""):gsub("^https://www%.maswood%.study/", "")
  return path:gsub("^%./", ""):gsub("^/", "") == "images/portrait.jpg"
end
local function remove_attr(tag, name)
  return (tag:gsub("%s+" .. name .. "%s*=%s*([\"']).-%1", ""))
end

-- Remove only this script's own wrapper before a repeat render.
html = html:gsub('<picture data%-maswood%-portrait="1"[^>]*>%s*<source%s[^>]*>%s*(<img%s[^>]*>)%s*</picture>', '%1')

local found = 0
html = html:gsub("<img%s[^>]*>", function(tag)
  if not is_portrait(attr(tag, "src")) or
      not (" " .. attr(tag, "class") .. " "):match("%sabout%-image%s") then
    return tag
  end
  found = found + 1
  if attr(tag, "srcset") ~= "" then
    error("The Quarto portrait already has a srcset. Check the homepage before using _portrait.lua.")
  end
  tag = remove_attr(remove_attr(tag, "fetchpriority"), "loading")
  tag = tag:gsub("^<img", '<img fetchpriority="high" loading="eager"')
  return '<picture data-maswood-portrait="1" style="display: contents">' ..
    source .. tag .. '</picture>'
end)
if found ~= 1 then
  error("Expected one Quarto about-image using images/portrait.jpg in " .. page ..
        ". Check the image path and template. No homepage changes were written.")
end

-- Replace the old JPEG hint, including an absolute URL, or add the hint
-- if it was absent. No href means older browsers can skip the preload.
local head_count
html, head_count = html:gsub("(<head[%s>].-)(</head>)", function(head, ending)
  head = head:gsub("<link%s[^>]*>", function(tag)
    if attr(tag, "rel"):lower() == "preload" and attr(tag, "as"):lower() == "image"
       and (is_portrait(attr(tag, "href")) or
            attr(tag, "imagesrcset"):find(small, 1, true)) then
      return ""
    end
    return tag
  end)
  -- Tell the browser the viewport width before asking it to choose an image.
  local inserted = false
  head = head:gsub("(<meta%s[^>]*>)(%s*)", function(tag, space)
    if not inserted and attr(tag, "name"):lower() == "viewport" then
      inserted = true
      return tag .. "\n" .. preload .. space:gsub("^\n", "")
    end
    return tag .. space
  end)
  if not inserted then head = head:gsub("%s+$", "") .. "\n" .. preload .. "\n" end
  return head .. ending
end, 1)
assert(head_count == 1, "No HTML head found in " .. page)

-- Copy the variants after Quarto has assembled the output directory.
local variants = {}
for _, path in ipairs({small, large}) do
  local bytes = read(path)
  assert(bytes and #bytes > 12 and bytes:sub(1,4) == "RIFF" and
         bytes:sub(9,12) == "WEBP", "Missing or invalid WebP file: " .. path)
  variants[path] = bytes
end
pandoc.system.make_directory(target("images"), true)
for path, bytes in pairs(variants) do update(target(path), bytes) end
update(page, html)
print("Portrait ready: 480w and 800w WebP, matching preload and JPEG fallback.")
