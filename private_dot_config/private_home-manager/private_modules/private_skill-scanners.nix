# Skill security scanners (Cisco skill-scanner, NVIDIA SkillSpector).
#
# Not packaged in nixpkgs; wrapped through `uvx` so they resolve from PyPI at
# first run and live in the uv cache. LLM config comes from the shell env
# (see dot_zshenv: SKILL_SCANNER_LLM_* and SKILLSPECTOR_*).
{ pkgs, ... }:
let
  uvxTool =
    {
      name,
      from,
      python ? "3.13",
    }:
    pkgs.writeShellScriptBin name ''
      exec ${pkgs.uv}/bin/uvx --python ${python} --from ${from} ${name} "$@"
    '';
in
{
  home.packages = [
    (uvxTool {
      name = "skillspector";
      from = "skillspector";
    })
    (uvxTool {
      name = "skill-scanner";
      from = "cisco-ai-skill-scanner";
    })
  ];
}
