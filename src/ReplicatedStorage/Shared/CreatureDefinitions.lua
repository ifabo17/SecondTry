--!strict
-- Six original species (spec §7, D12, docs/TOWER_SPEC.md). Colors are hex strings, converted by consumers.

-- chirpPitch = PlaybackSpeed for the shared unlock chirp, so each species has its own voice (D17).
local function c(id: string, name: string, line: string, shell: string, core: string, chirpPitch: number)
	return table.freeze({ id = id, name = name, card = line, voiceLine = line, capsuleShell = shell, capsuleCore = core, chirpPitch = chirpPitch })
end

return table.freeze({
	toastobot = c("toastobot", "Tostolino Bip Bop", "Pane tostato, cervello bruciato.", "#E9B66C", "#FFD35B", 1.25),
	melongator = c("melongator", "Angurino Snappalino", "Lento ma succoso.", "#75CC65", "#B3F06D", 0.85),
	fridgeshark = c("fridgeshark", "Squalino Ghiacciolo", "Chiudi. Il. Frigo.", "#41E6F1", "#ECF6FF", 0.7),
	bulbowl = c("bulbowl", "Lampadino Gufetto", "Idea? Nessuna. Solo luce.", "#FFE27A", "#FFF7C2", 1.45),
	fanguin = c("fanguin", "Ventolino Pinguino", "Troppo caldo per pensare.", "#7FA8FF", "#E8F1FF", 1.1),
	slothpiano = c("slothpiano", "Bradipiano Lentissimo", "Do... re... dormo.", "#B08A6A", "#F3E3C8", 0.55),
})
