-- Pairs with mirror.R. In the webR version (`webr-version: true`), each cell
-- with a .webr-mirror copy is replaced by that copy; otherwise the copies are
-- dropped.
local function is_mirror(block)
  return block.t == "Div" and block.classes:includes("webr-mirror")
end

function Pandoc(doc)
  local webr = doc.meta["webr-version"] == true
  doc.blocks = doc.blocks:walk({
    Div = function(div)
      if not div.classes:includes("cell") then return nil end
      for _, block in ipairs(div.content) do
        if is_mirror(block) then
          if webr then return block.content end
          div.content = div.content:filter(function(b) return not is_mirror(b) end)
          return div
        end
      end
    end
  })
  return doc
end
