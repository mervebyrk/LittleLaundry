extends SceneTree
const Rules = preload("res://scripts/paid_care_rules.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
func _init() -> void:
	var lines := PackedStringArray([
		"# Ücretli bakım ücretleri — cost-plus-five v1",
		"",
		"Kullanıcı kararı: doğru tarifin kesirli doz maliyeti + en az 5 altın net; brüt yukarı yuvarlanır.",
		"Kaynak: scripts/paid_care_rules.gd / COSTS, quote(); katalog sürümü1. Üretici: tools/export_paid_care_fees.gd.",
		"",
		"| Tarif | Dozlar | Doz maliyeti | Brüt altın | Tahmini net |",
		"|---|---|---:|---:|---:|"
	])
	for stain in Catalog.STAINS:
		for variant in stain.variants:
			var key: String = stain.id+":"+variant.id
			var quote := Rules.quote(key)
			var doses := PackedStringArray()
			for product in quote.demand: doses.append("%s×%d" % [product,quote.demand[product]])
			lines.append("| %s | %s | %.4f | %d | %.4f |" % [key,", ".join(doses),quote.cost,quote.gross,quote.net])
	lines.append("")
	lines.append("C = Σ(doz × paket fiyatı / paket dozu); G = ceil(C+5); N = G−C. Kabulde v1 ücret sabitlenir.")
	lines.append("Malzeme değeri ikinci kez cüzdandan kesilmez. Tüm paketlerin ilk alım nakdi farklıdır; elde kalan dozların değeri korunur.")
	lines.append("Bu tablo yalnız yeni ücretli bakım içindir. Eski kabul edilmiş leke işi12, ana sipariş ve çorap/raf sözleşmeleri yeniden fiyatlanmaz.")
	lines.append("İptalde harcanan dozlar iade edilmez, ücret ödenmez. Net tabanı tamamlanan doğru tarif içindir.")
	lines.append("Gerçek insan süresi/net dakika, reklam-IAP/kira/kapasite ve uzun dönem denge henüz ölçülmüş sayılmaz; #15 açık kalır.")
	var file := FileAccess.open("res://docs/research/paid-care-fees-v1.md",FileAccess.WRITE)
	if file == null:
		push_error("Cannot write fee table")
		quit(1)
		return
	file.store_string("\n".join(lines)+"\n")
	file.close()
	print("Paid care fee table: 12 variants exported")
	quit()
