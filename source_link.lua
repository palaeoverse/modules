-- source_link.lua
--
-- Add a link to the module's .qmd source on palaeoverse/modules to the top of
-- every module's long-form page. Registered for the whole project in
-- _quarto.yml.
--
-- The source path is the input file relative to this filter's directory, which
-- is the root of the modules (here and in the website repo alike).
--
-- The branch defaults to main and can be overridden with the SOURCE_LINK_REF
-- environment variable (used by the PR preview workflow to link to the PR's
-- branch).

local repo = "https://github.com/palaeoverse/modules/blob/" .. (os.getenv("SOURCE_LINK_REF") or "main") .. "/"

function Pandoc(doc)
  if quarto.doc.is_format("revealjs") or quarto.doc.input_file == quarto.utils.resolve_path("index.qmd") then return nil end

  -- canonical path of the filter's directory (resolve_path() can contain "..")
  local root = pandoc.system.with_working_directory(quarto.utils.resolve_path("."), pandoc.system.get_working_directory)
  local rel = pandoc.path.make_relative(quarto.doc.input_file, root):gsub("\\", "/")

  -- same markup as Quarto's repo-actions, which we can't use because they would
  -- point to the website repo; the TOC is built by the template, out of a
  -- filter's reach, so the link is moved below it client-side (and stays at
  -- the top of the page when there's no TOC)
  doc.blocks:insert(1, pandoc.RawBlock("html", string.format([[
<div id="source-link" class="toc-actions"><ul><li><a href="%s" class="toc-action" target="_blank"><i class="bi bi-github"></i>View source file</a></li></ul></div>
<script>
  document.addEventListener("DOMContentLoaded", () => {
    document.getElementById("TOC")?.appendChild(document.getElementById("source-link"));
  });
</script>]], repo .. rel)))
  return doc
end
