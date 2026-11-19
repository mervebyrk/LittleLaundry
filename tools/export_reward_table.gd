extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
const Rules = preload("res://scripts/economy_rules.gd")
func _init() -> void:
	var report := "# Ödül maliyet tablosu — v1\n\nKaynak: game_state.PRODUCTS, stain_catalog.STAINS, economy_rules (taban 42874ac).\nBu çıktı fiyat önerisi değildir; mevcut sabitleri karşılaştırır.\nTek doğru bakım / tek lekeli parça, başlangıç stok=0. Süre ölçülmedi; altın/dakika hesaplanmaz.\nPaket alım bedeli nakit gereksinimidir; doz maliyeti ve netten ikinci kez düşülmez.\n\n| Tarif | Dozlar | Sarf C | İlk paketler | Ana brüt | Ana net | 12 brüt leke kıyası net |\n|---|---|---:|---:|---:|---:|---:|\n"
	var count := 0
	for stain in Catalog.STAINS:
		for variant in stain.variants:
			var key := str(stain.id)+":"+str(variant.id)
			var quote := Game.material_quote_for_recipes([key])
			var doses: Array[String] = []
			for item in quote.items: doses.append("%s×%d" % [item.product_id,item.needed])
			report += "| %s | %s | %.4f | %d | %d | %.4f | %.4f |\n" % [key,", ".join(doses),quote.dose_value,quote.gold,Rules.STAINED_PIECE_PRICE,Rules.net_reward(Rules.STAINED_PIECE_PRICE,quote.dose_value),Rules.net_reward(Rules.SIDE_CARE_REWARD,quote.dose_value)]
			count += 1
	report += "\nÇorap / raf: sarf 0, mevcut brüt=net %d / %d altın. Geçici değerlerdir.\nPaketleme/düğme/ütü yürütümü ve süre ölçümü henüz yok; ödül uydurulmadı.\nKalite kesintileri mevcut parça ödeme hesabında korunur; çok hatada sarf artabilir ve net negatif olabilir.\nReklam/IAP fiyatları, kira ve kapasite amortismanı, tüm seed/kalite simülasyonu bu çıktı kapsamında değildir.\n" % [Rules.RECOVERY_SOCK_REWARD,Rules.RECOVERY_SORT_REWARD]
	var file := FileAccess.open("res://docs/research/reward-cost-table-v1.md",FileAccess.WRITE)
	if file == null:
		push_error("Cannot write reward table")
		quit(1)
		return
	file.store_string(report)
	file.close()
	print("Reward table: %d recipe variants exported" % count)
	quit()
