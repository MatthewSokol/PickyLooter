-- Dev only: /picky demo shots hides the DEMO markers for listing screenshots. Loaded from the TOC's
-- #@do-not-package@ block, so packaged builds don't have it (package.ps1 leaves it out and
-- tools/verify-zip.ps1 fails if it ships). Players never see a demo without its marker.
local _, ns = ...

function ns.DemoShotsToggle()
  ns.demoShots = not ns.demoShots
  if PickyLooterTour then PickyLooterTour.mark:SetShown(not ns.demoShots) end
  if PickyLooterDemoLoot then PickyLooterDemoLoot.mark:SetShown(not ns.demoShots) end
  if ns.RefreshPanel then ns.RefreshPanel() end
  ns.Print("Screenshot mode " .. (ns.demoShots and "on: DEMO markers hidden." or "off: DEMO markers back."))
end
