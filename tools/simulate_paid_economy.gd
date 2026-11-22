extends "res://tools/simulate_reward_scenarios.gd"
const Paid = preload("res://scripts/paid_care_rules.gd")
const Lesson = preload("res://scripts/notebook_practice.gd")
const PAID_REPORT := "res://docs/research/paid-economy-scenarios-v1.md"

func stock_value(game) -> float:
	var value := 0.0
	for id in game.stock: value += int(game.stock[id])*float(Game.PRODUCTS[id].price)/int(Game.PRODUCTS[id].doses)
	return value

func restore(game):
	var restored = SimGame.new()
	restored.simulated_now = game.simulated_now
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Long-run snapshot decodes")
	check(restored.paid_care_job() == game.paid_care_job() and restored.stock == game.stock and restored.coins == game.coins,"Customer, doses and wallet survive reload")
	return restored

func buy_paid_supplies(game, stats: Dictionary) -> bool:
	for attempt in range(100):
		var quote: Dictionary = game.paid_care_recovery_quote()
		if quote.is_empty(): return true
		if game.coins < int(quote.gold):
			if not game.start_supply_sort(): return false
			var job: Dictionary = game.supply_sort_job()
			for step in range(3):
				if not game.shelve_supply_item(job.id,step,game.supply_sort_item()): return false
			stats.recovery_jobs += 1
			stats.recovery_gold += 5
		else:
			for item in quote.items:
				for pack in range(int(item.packs)):
					var before: int = game.coins
					if not game.buy_product(item.product_id,game.order_job_id): return false
					stats.pack_cash += before-game.coins
	return false

func paid_job(game, stats: Dictionary, cancel: bool):
	var old: Dictionary = game.paid_care_job()
	if old.get("status") in ["completed","cancelled","declined"]:
		check(game.next_paid_care(old.id),"Explicit next paid customer within origin quota")
	else: check(game.ensure_paid_care_offer(),"Create eligible paid customer")
	var offered: Dictionary = game.paid_care_job()
	if offered.is_empty():
		check(false,"Missing offered customer")
		return game
	check(buy_paid_supplies(game,stats),"Fund actual paid packages without grants")
	check(game.begin_paid_care(),"Stocked paid customer starts")
	var snapshot := {"main":game.order_job_id,"chapter":game.chapter_summary(),"quality":game.order_quality,"hearts":game.hearts}
	for step in range(24):
		var job: Dictionary = game.paid_care_job()
		if job.status != "accepted": break
		var wallet: int = game.coins
		var cost_before := Paid.consumed_cost(job)
		check(game.advance_paid_care(job.id,job.cursor),"Actual paid recipe step")
		var after: Dictionary = game.paid_care_job()
		check(not game.advance_paid_care(job.id,job.cursor),"Duplicate cursor never consumes or pays again")
		stats.paid_cost += Paid.consumed_cost(after)-cost_before
		stats.paid_gross += game.coins-wallet
		game = restore(game)
		if cancel and Paid.consumed_cost(after) > 0:
			check(game.cancel_paid_care(after.id),"Cancel after one genuine product dose")
			check(game.coins == wallet and game.paid_care_count(after.order_id) == int(stats.origin_done),"Cancellation pays nothing and spends no origin completion")
			stats.cancelled += 1
			break
	var result: Dictionary = game.paid_care_job()
	if not cancel:
		check(result.status == "completed" and Paid.consumed_cost(result) > 0,"Complete real customer")
		check(result.gross-Paid.consumed_cost(result) >= 5.0-0.000001,"Completed correct recipe retains approved five-gold net floor")
		stats.paid_jobs += 1
		stats.origin_done += 1
		stats.variants[result.recipe] = int(stats.variants.get(result.recipe,0))+1
		check(game.paid_care_count(result.order_id) == int(stats.origin_done),"Origin quota follows actual completed customers")
	check(snapshot == {"main":game.order_job_id,"chapter":game.chapter_summary(),"quality":game.order_quality,"hearts":game.hearts},"Paid work cannot advance main goals/quality/lives")
	return game

func long_run(seed_value: int, mode: String) -> Dictionary:
	seed(seed_value)
	var game = SimGame.new()
	# Explicit experienced-player access fixture, not earned chapter progress.
	var keys: Array = []
	for stain in game.StainCatalog.STAINS:
		for variant in stain.variants: keys.append(stain.id+":"+variant.id)
	game.permanent_unlocks = {"products":Game.PRODUCTS.keys(),"garments":game.StainCatalog.garment_ids(),"recipes":keys}
	game.chapters.apply_permanent_unlocks(game.permanent_unlocks)
	game.cleaned_variants.assign(keys)
	game.completed_orders = 2
	game.coins = 0
	for id in game.stock: game.stock[id] = 0
	var start_value := stock_value(game)
	var stats := {"seed":seed_value,"mode":mode,"main_jobs":0,"paid_jobs":0,"cancelled":0,"main_gross":0,"main_cost":0.0,"paid_gross":0,"paid_cost":0.0,"pack_cash":0,"recovery_jobs":0,"recovery_gold":0,"variants":{},"origin_done":0}
	for order in range(30):
		check(care(game,stats,true,false),"Real main care is funded and completed")
		for garment in game.active_garments(): game.sort_current(garment.group)
		var groups: Array[String] = game.active_wash_order()
		var origin: String = game.order_job_id
		stats.origin_done = 0
		for group in groups:
			game.select_wash_group(group)
			check(game.run_wash_program(game.load_program(group)),"Real main wash starts")
			if mode != "main-only" and int(stats.origin_done) == 0:
				if mode == "with-cancellation" and order % 5 == 0: game = paid_job(game,stats,true)
				for customer in range(game.side_care_limit()): game = paid_job(game,stats,false)
				var done: Dictionary = game.paid_care_job()
				check(not game.next_paid_care(done.id),"Quota cannot be reset by another proposal")
			var finish: int = game.simulated_now
			for machine in game.wash_queue.jobs_for_order(game.completed_orders): finish = maxi(finish,int(machine.finishes_at))
			game.simulated_now = finish+1
			game.refresh_time()
		for garment in game.active_garments(): game.dry_current(garment.dry_method)
		var before: int = game.coins
		deliver(game)
		var receipt: Dictionary = game.order_economy_receipt()
		check(receipt.get("known",false) and game.phase == Game.PHASE_DELIVERY,"Real main delivery has a known receipt")
		stats.main_jobs += 1
		stats.main_gross += game.coins-before
		stats.main_cost += float(receipt.get("cost",0.0))
		check(game.coins == int(stats.main_gross)+int(stats.paid_gross)+int(stats.recovery_gold)-int(stats.pack_cash),"Wallet conservation includes main, paid, shelf and package cash")
		check(is_equal_approx(stock_value(game),start_value+float(stats.pack_cash)-float(stats.main_cost)-float(stats.paid_cost)),"Stock value conservation includes cancelled doses and package leftovers")
		check(game.processed_transactions.is_empty(),"No ad or IAP grants")
		if order < 29:
			check(game.reset(),"Next main basket uses actual reset after delivery")
			check(game.order_job_id != origin and game.paid_care_count(game.order_job_id) == 0,"New real main order owns a fresh quota")
	stats.erase("origin_done")
	stats["wallet"] = game.coins
	stats["remaining_stock_value"] = stock_value(game)
	stats["dose_net"] = float(stats.main_gross)+float(stats.paid_gross)+float(stats.recovery_gold)-float(stats.main_cost)-float(stats.paid_cost)
	check(is_equal_approx(float(stats.wallet)+float(stats.remaining_stock_value),float(stats.dose_net)+start_value),"Net wealth equals wallet plus unspent stock value")
	return stats

func _init() -> void:
	var rows: Array[Dictionary] = []
	var coverage := {}
	for config in [[101,"main-only"],[101,"with-paid"],[202,"with-paid"],[303,"with-cancellation"]]:
		var first := long_run(config[0],config[1])
		var again := long_run(config[0],config[1])
		check(first == again,"Same seed reproduces aggregate economics, excluding random UUIDs")
		rows.append(first)
		for key in first.variants: coverage[key] = true
	var total := 0
	for row in rows: total += int(row.paid_jobs)
	check(total >= 100 and coverage.size() == 12,"Long audit completes at least 100 paid jobs across all 12 variants")
	if failures == 0:
		var report := "# Ücretli bakımın tekrarlı ekonomi simülasyonu — v1\n\n#57 / #15. Üretim fiyatı/ücreti değiştirilmedi. Her satır iki kez aynı tohumla çalıştırılır.\n\n"
		report += "| Mod | Seed | Ana iş | Bakım | İptal | Ana brüt | Bakım brüt | Sarf toplamı | Paket nakdi | Raf iş/altın | Cüzdan | Kalan stok değeri | Net varlık |\n|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n"
		for row in rows:
			report += "| %s | %d | %d | %d | %d | %d | %d | %.6f | %d | %d / %d | %d | %.6f | %.6f |\n" % [row.mode,row.seed,row.main_jobs,row.paid_jobs,row.cancelled,row.main_gross,row.paid_gross,row.main_cost+row.paid_cost,row.pack_cash,row.recovery_jobs,row.recovery_gold,row.wallet,row.remaining_stock_value,row.dose_net]
		report += "\n## Kapsam ve yorum\n\n- Başlangıç fixture’ı:0 altın/stok,5 can; tüm katalog erişimleri ve bilinen tarifler,2 tarihsel teslim sayacı. Bölüm hedefleri tamamlanmış sayılmaz. Bu yeni oyuncunun erişim veya insan oynanışı testi değildir.\n- Sonrasında yalnız gerçek ana bakım, raf, paket alımı, ücretli bakım, makine, kurutma, katlama, teslim ve reset kullanılır. Her ücretli adımda gerçek JSON kayıt/yükleme vardır. İptal ilk gerçek dozdan sonra yapılır; iade/ücret yoktur.\n- Model saati yalnız gerçek makine bitişine ilerler. Aktif hareketler süre0 kabul edilir: altın/dakika, insan kolaylığı veya makine bekleme süresine kaç iş sığdığı ölçülmez.\n- Cüzdan = ana brüt + bakım brüt + raf geliri − paket nakdi. Sarf değeri tekrar cüzdandan kesilmez. Net varlık = cüzdan + kalan dozların kesirli paket değeri. İptal dozları sarfa dahildir.\n- Eş seed ana sipariş sayısını kontrol eder; ücretli bakım ustalığı sonraki sepetin dolgu seçimini etkileyebilir. Mod farkları yalnız yan gelir etkisi diye yorumlanmaz.\n- İptal dahil toplam netin her zaman5 altın olması beklenmez. En az5 kuralı yalnız doğru tamamlanmış tek bakım sözleşmesidir.\n- Bu120 gerçek model teslimi ve %d tamamlanmış bakımın tekrarlanabilir örneğidir; tüm tohumlar, insan süresi, fiyat optimizasyonu, reklam/IAP, kira ve kapasite dengesi değildir. #15 ve #7 bu kabuller için açık kalır.\n\n" % total
		report += "## Bakım geliri ve gerçek sarf\n\nTek-tarif ücretleri [paid-care-fees-v1.md](paid-care-fees-v1.md) içinde korunur. Aşağıdaki bakım sarfına iptal edilen işlerin dozları da dahildir; paket nakdiyle karıştırılmaz.\n\n"
		for row in rows:
			report += "- %s / %d: bakım brütü%d, bakım sarfı%.6f, bakım neti%.6f altın.\n" % [row.mode,row.seed,row.paid_gross,row.paid_cost,float(row.paid_gross)-float(row.paid_cost)]
		for row in rows: report += "- %s / %d varyant sayıları: `%s`.\n" % [row.mode,row.seed,JSON.stringify(row.variants)]
		var file := FileAccess.open(PAID_REPORT,FileAccess.WRITE)
		check(file != null,"Report file opens only after successful invariants")
		if file != null: file.store_string(report)
	print("Paid economy audit: %d rows repeated twice, %d paid jobs, %d checks, %d failures" % [rows.size(),total,checks,failures])
	quit(1 if failures else 0)
