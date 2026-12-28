-- Quarto runs this on every page of the website. The pages are written to read
-- well on GitHub, and this changes the two things that a website needs
-- differently:
--
-- 1. Links to files that aren't on the website, such as data and scripts, go
--    to GitHub. A link to a file that doesn't exist stops the build.
-- 2. An equation inside a sentence stays in the sentence. Both kinds are
--    written as $$x$$, and Quarto would give each one its own line.

local github = "https://github.com/rdinter/CAUV/"
local repo = os.getenv("CAUV_REPO") -- set by website/build.sh

local function is_folder(path)
  return (pcall(pandoc.system.list_directory, path))
end

local function exists(path)
  local file = io.open(path, "r")
  if file then file:close() end
  return file ~= nil
end

function Link(link)
  local target = link.target
  if target:match("^%a[%w+.-]*:") or target:match("^#") then return nil end

  local path, anchor = target:match("^([^#]*)(.*)$")
  path = path:gsub("%%20", " ")

  if path == "README.md" then
    link.target = "index.md" .. anchor
    return link
  end
  -- Copied to the website by build.sh, so leave the link as it is
  if exists(path) then return nil end

  if not exists(repo .. "/" .. path) then
    error("Broken link to " .. target)
  end
  local kind = is_folder(repo .. "/" .. path) and "tree/main/" or "blob/main/"
  link.target = github .. kind .. path:gsub(" ", "%%20") .. anchor
  return link
end

local function keep_in_sentence(block)
  local text = false
  for _, part in ipairs(block.content) do
    if part.t ~= "Math" and part.t ~= "Space" and part.t ~= "SoftBreak" then
      text = true
    end
  end
  if not text then return nil end
  return block:walk({
    Math = function(math)
      math.mathtype = "InlineMath"
      return math
    end
  })
end

Para = keep_in_sentence
Plain = keep_in_sentence
