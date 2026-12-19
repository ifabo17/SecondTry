--!strict
-- Six original species (spec §7, D12, docs/TOWER_SPEC.md). Colors are hex strings, converted by consumers.

local function c(id: string, name: string, line: string, shell: string, core: string)
	return table.freeze({ id = id, name = name, card = line, voiceLine = line, capsuleShell = shell, capsuleCore = core })
end

return table.freeze({
	toastobot = c("toastobot", "Tostolino Bip Bop", "Bip bop, croccante croccante!", "#E9B66C", "#FFD35B"),
	melongator = c("melongator", "Angurino Snappalino", "Snap snap, anguria!", "#75CC65", "#B3F06D"),
	fridgeshark = c("fridgeshark", "Squalino Ghiacciolo", "Ghiaccio ghiaccio, Squalino!", "#41E6F1", "#ECF6FF"),
	bulbowl = c("bulbowl", "Lampadino Gufetto", "Blink blink, Gufetto!", "#FFE27A", "#FFF7C2"),
	fanguin = c("fanguin", "Ventolino Pinguino", "Whirr whirr, Ventolino!", "#7FA8FF", "#E8F1FF"),
	slothpiano = c("slothpiano", "Bradipiano Lentissimo", "Plinnnk... Bradipiano...", "#B08A6A", "#F3E3C8"),
})
