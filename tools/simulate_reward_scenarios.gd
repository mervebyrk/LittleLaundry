extends "res://tools/test_chapter_delivery.gd"
# Bounded, deterministic model scenarios. Initial state fixtures are explicit;
# afterwards only shipped public actions move stock, wallet and chapter goals.
const SimGame = preload("res://tools/economy_simulation_clock.gd")
const REPORT_PATH := "res://docs/research/reward-scenario-report-v1.md"
var checks := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func fund_order(game, stats: Dictionary, recovery: bool) -> bool:
	var quote: Dictionary = game.order_material_quote()
	for item in quote.items:
		for pack_index in range(int(item.packs)):
			var price: int = Game.PRODUCTS[item.product_id].price
			var attempts := 0
			while game.coins < price and recovery and attempts < 100:
				attempts += 1
				if not game.start_supply_sort(): return false
				var id: String = game.supply_sort_job().id
				var wallet: int = game.coins
				for step in range(3):
					if not game.shelve_supply_item(id,step,game.supply_sort_item()):
						check(false,"Recovery action failed")
						return false
				stats.recovery_jobs += 1
				stats.recovery_gold += game.coins-wallet
				check(game.coins-wallet == 5,"Each real shelf job pays exactly five")
			if game.coins < price: return false
			var before: int = game.coins
			if not game.buy_product(item.product_id): return false
			stats.pack_cash += before-game.coins
	return int(game.order_material_quote().gold) == 0

func care(game, stats: Dictionary, recovery: bool, mistakes: bool) -> bool:
	var injected := false
	for bounded_step in range(500):
		if game.phase not in [Game.PHASE_FEEL,Game.PHASE_FORMULA,Game.PHASE_PREPARE]: return true
		if not fund_order(game,stats,recovery): return false
		if game.phase == Game.PHASE_FEEL:
			game.perform_fabric_test("pinch")
			game.identify_fabric(game.current_stain().fabric)
		elif game.phase == Game.PHASE_PREPARE:
			game.flip_garment()
		else:
			var stain: Dictionary = game.current_stain()
			if game.stain_step in [Game.STAIN_PRODUCT_ONE,Game.STAIN_PRODUCT_TWO]:
				var expected: String = stain.product_one if game.stain_step == Game.STAIN_PRODUCT_ONE else stain.product_two
				if mistakes and not injected:
					for product_id in Game.PRODUCTS:
						if product_id != expected and game.product_unlocked(product_id) and game.stock[product_id] > 0 and not game.StainCatalog.damages_fabric(product_id,stain.fabric):
							var stock_before: int = game.stock[product_id]
							game.toggle_product(product_id)
							check(not game.apply_formula() and game.stock[product_id] == stock_before-1,"Wrong public action consumes one real dose")
							stats.wrong_doses += 1
							injected = true
							break
					if injected: continue
				game.toggle_product(expected)
				if not game.apply_formula(): return false
			elif game.stain_step == Game.STAIN_ACTION_ONE:
				game.perform_stain_action(stain.action_one)
			elif game.stain_step == Game.STAIN_ACTION_TWO:
				game.perform_stain_action(stain.action_two)
			else: game.continue_from_formula()
	check(false,"Care exceeded its finite step limit")
	return false

func finish_simulated_basket(game) -> void:
	for garment in game.active_garments(): game.sort_current(garment.group)
	for group in game.active_wash_order():
		game.select_wash_group(group,game.simulated_now)
		check(game.run_wash_program(game.load_program(group),game.simulated_now),"Correct program starts a real simulated washer")
		var finish: int = game.simulated_now
		for job in game.wash_queue.jobs_for_order(game.completed_orders):
			finish = maxi(finish,int(job.finishes_at))
		game.simulated_now = finish+1
		game.refresh_time(game.simulated_now)
	for garment in game.active_garments(): game.dry_current(garment.dry_method)

func simulate(seed_value: int, mode: String) -> Dictionary:
	seed(seed_value)
	var game = SimGame.new()
	var empty: bool = mode in ["zero-stock-recovery","zero-all-one-order"]
	var recovery: bool = empty
	if empty:
		game.coins = 0
		for product_id in game.stock: game.stock[product_id] = 0
	if mode == "zero-all-one-order":
		game.hearts = 0
		game.next_life_at = game.simulated_now+7200
		game.product_ads_used = 3
		game.product_ad_day = game.EconomyRules.local_day(game.simulated_now)
	var start_gold: int = game.coins
	var stats: Dictionary = {"mode":mode,"seed":seed_value,"start_gold":start_gold,"pack_cash":0,"recovery_jobs":0,"recovery_gold":0,"wrong_doses":0,"gross":0,"cost":0.0,"net":0.0,"deliveries":0,"status":"order-limit","order_seeds":[],"recipes":[]}
	for order_index in range(40):
		stats.order_seeds.append(game.order_seed)
		var recipes: Array[String] = []
		for stain in game.order_stains: recipes.append(str(stain.id)+":"+str(stain.variant))
		stats.recipes.append(",".join(recipes))
		if not care(game,stats,recovery,mode == "one-mistake-per-order"):
			stats.status = "wallet-blocked"
			break
		finish_simulated_basket(game)
		if mode == "unpaid-first-order":
			var expected: String = game.active_garments()[0].fold[0]
			var wrong := "right" if expected != "right" else "left"
			for mistake in range(25): check(not game.fold_current(wrong),"Wrong folding lowers quality without delivering")
		var before: int = game.coins
		deliver(game)
		var receipt: Dictionary = game.order_economy_receipt()
		check(game.phase == Game.PHASE_DELIVERY and receipt.get("known",false),"Real care/wash/dry/fold produces known receipt")
		if receipt.is_empty():
			stats.status = "invalid-receipt"
			break
		stats.deliveries += 1
		stats.gross += int(receipt.gross)
		stats.cost += float(receipt.cost)
		stats.net += float(receipt.net)
		check(game.coins == before+int(receipt.gross),"Only gross payment is credited")
		check(not game.fold_current("left") and game.coins == before+int(receipt.gross),"Replay cannot pay twice")
		check(game.coins == start_gold+int(stats.gross)+int(stats.recovery_gold)-int(stats.pack_cash),"Wallet conservation with separate package cash")
		for product_id in game.stock: check(game.stock[product_id] >= 0,"Stock never goes negative")
		if mode == "unpaid-first-order":
			check(receipt.gross == 0 and receipt.net < 0,"Unpaid real delivery retains negative net")
			stats.status = "one-delivery"
			break
		if mode == "zero-all-one-order":
			check(not game.reset(),"Zero-life player cannot start another order without life recovery")
			stats.status = "life-blocked"
			break
		if game.chapter_summary().finished:
			stats.status = "completed"
			break
		if not game.reset():
			stats.status = "life-blocked"
			break
	stats.wallet = game.coins
	stats.chapter = game.chapter_summary().index+1
	stats.chapter_finished = game.chapter_summary().finished
	stats.hearts = game.hearts
	stats.model_seconds = game.simulated_now-1700000000
	check(is_equal_approx(float(stats.net),float(stats.gross)-float(stats.cost)),"Dose net equals gross minus consumption, not package cash")
	check(game.processed_transactions.is_empty() and game.side_tasks_completed == 0,"No provider grants or material-consuming side work used")
	if not recovery: check(stats.recovery_jobs == 0,"Main-only scenario never injects recovery income")
	if mode in ["perfect-main-only","zero-stock-recovery"]: check(stats.chapter_finished,"Correct-care scenario completes all six chapters without provider grants")
	if empty: check(stats.recovery_jobs >= 10 and stats.recovery_gold >= 50,"Zero-resource scenario earns actual package money through shelf work")
	return stats

func run_suite() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for seed_value in [101,202,303]: rows.append(simulate(seed_value,"perfect-main-only"))
	rows.append(simulate(404,"zero-stock-recovery"))
	rows.append(simulate(505,"one-mistake-per-order"))
	rows.append(simulate(606,"unpaid-first-order"))
	rows.append(simulate(707,"zero-all-one-order"))
	# Matched-seed controls expose scenario differences without changing orders.
	rows.append(simulate(404,"perfect-main-only"))
	rows.append(simulate(505,"perfect-main-only"))
	rows.append(simulate(707,"zero-stock-recovery"))
	return rows

func _init() -> void:
	var unfunded = SimGame.new()
	unfunded.coins = 0
	for id in unfunded.stock: unfunded.stock[id] = 0
	var probe := {"pack_cash":0,"recovery_jobs":0,"recovery_gold":0}
	check(not fund_order(unfunded,probe,false) and unfunded.coins == 0,"Unaffordable package returns immediately without an endless purchase loop or free grant")
	var rows := run_suite()
	var repeated := run_suite()
	check(rows == repeated,"Same seeds reproduce complete results, not random job identifiers")
	check(rows[0].order_seeds != rows[1].order_seeds and rows[1].order_seeds != rows[2].order_seeds,"Multiple seeds actually drive generated order sequences")
	check(rows[3].order_seeds == rows[7].order_seeds,"Recovery and fresh matched-seed controls generate identical orders")
	check(rows[4].order_seeds == rows[8].order_seeds.slice(0,rows[4].deliveries),"Mistake scenario shares generated order seeds with its correct-care control")
	check(rows[6].order_seeds[0] == rows[9].order_seeds[0],"Zero-life recovery matches the same initial order with five-life control")
	var text := "# Ödül/net senaryo simülasyonu — v1\n\nÇalıştırma: fix/29-comprehensive-regression, taban5759606. Kullanıcı kararıyla zararsız yanlış üründe yalnız kalite/doz cezası uygulanır. Başlangıç fixture'ından sonra gerçek GameState bakım, satın alma, raf, yıkama/kurutma/katlama/teslim eylemleri kullanılır; faz/adım geri alınmaz, ödül elle eklenmez. Üç ana koşuda oyun kendi siparişlerini ve hedeflerini üretir; sabit kahve set_order fixture'ı yoktur.\n\n"
	text += "| Senaryo | Seed | İlk altın | Paket nakdi | Raf iş/altın | Ana brüt | Sarf C | Ana net | Son cüzdan | Teslim | Bölüm | Sonuç |\n|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|\n"
	for item in rows:
		text += "| %s | %d | %d | %d | %d / %d | %d | %.6f | %.6f | %d | %d | %d | %s |\n" % [item.mode,item.seed,item.start_gold,item.pack_cash,item.recovery_jobs,item.recovery_gold,item.gross,item.cost,item.net,item.wallet,item.deliveries,item.chapter,item.status]
	text += "\n## Bulgular\n\n"
	var low_wallet := mini(int(rows[0].wallet),mini(int(rows[1].wallet),int(rows[2].wallet)))
	var high_wallet := maxi(int(rows[0].wallet),maxi(int(rows[1].wallet),int(rows[2].wallet)))
	text += "- Üç gerçek tohumda yalnız ana işler altı bölümü tamamladı; son cüzdan %d–%d altın. Bu üç örnektir, bütün tohumların denge kanıtı değildir.\n" % [low_wallet,high_wallet]
	text += "- Sıfır stok/altın koşusu bölüm sonuna kadar %d gerçek raf işi / %d altınla %d teslim yaptı.\n" % [rows[3].recovery_jobs,rows[3].recovery_gold,rows[3].deliveries]
	text += "- Sipariş başına bir yanlış doz: %d teslim, %d altın, %d can; sonuç %s. Onaylanan ürün/can düzeltmesi #29'da izlenir. Aktif eylemler süre0 kabul edildiği için bu her insan oyuncuda aynı sonuç veya kalıcı kilitlenme iddiası değildir.\n" % [rows[4].deliveries,rows[4].wallet,rows[4].hearts,rows[4].status]
	text += "- Ödemesiz teslim: sarf %.6f, net %.6f. Sıfır kaynak/can koşusu %d gerçek raf işiyle paketi alıp mevcut siparişi teslim eder; sonraki siparişte can kapısını atlamaz.\n" % [rows[5].cost,rows[5].net,rows[6].recovery_jobs]
	text += "- Eş tohumlu kontroller de çalışır: seed404 doğru başlangıç cüzdanı%d, sıfır kaynak cüzdanı%d; seed505 doğru bakım%d teslim/%d can, hatalı bakım%d teslim/%d can. Başlangıç altın/stok koşulları tabloda ayrı verilir; farklar yalnız stok etkisi diye yorumlanmaz.\n" % [rows[7].wallet,rows[3].wallet,rows[8].deliveries,rows[8].hearts,rows[4].deliveries,rows[4].hearts]
	text += "\n## Denetlenebilir sipariş üretimi\n\n"
	for item in rows:
		text += "- %s / %d: seed dizisi `%s`; tarif dizisi `%s`.\n" % [item.mode,item.seed,str(item.order_seeds),str(item.recipes)]
		text += "  Can=%d, yanlış doz=%d, model saati ilerlemesi=%d sn (aktif süre ölçümü değil).\n" % [item.hearts,item.wrong_doses,item.model_seconds]
	text += "\n## Kapsam ve anlam\n\n- İlk üç satır gerçek yeni kurulumdaki 12 altın / 4 gliserin / 6 sabun ile başlar; diğer ürünler sıfırdır. Reklam, IAP veya yan gelir olmadan altı bölüm hedeflenir. Bölüm altınla açılmaz.\n- zero-stock-recovery sıfır stok/altın ve 5 canla başlar; gerçek raf işleri yalnız paket bütçesi eksikken kullanılır. zero-all-one-order ayrıca 0 can ve bitmiş günlük reklam hakkıyla başlar; mevcut siparişten sonra yeni siparişin can kapısında durduğu doğrulanır. Sonsuz can veya fazladan can hibesi yoktur; mevcut doğal yenilenme kuralı model saatinde aynen çalışır.\n- Hatalı ürün mümkünse her siparişte bir kez gerçekten tüketilir; doğru bakım ardından sürer. unpaid-first-order'da 25 yanlış katlama girdisiyle kalitesi düşen ilk sipariş gerçekten teslim edilir; negatif net gizlenmez.\n- C yalnız gerçek ana bakım doz değeridir, paket nakdi değildir. Cüzdan = ilk altın + ana brüt + raf altını − paket nakdi. Ana net = ana brüt − C; raf sarfı0 olduğu için rafın kendi neti brütüne eşittir. Artan stokun değeri nedeniyle ana net ile son cüzdan aynı sayı olmak zorunda değildir.\n- Test-only saat alt sınıfı yalnız _resolve_time kaynağını değiştirir; tüm örtük çağrılar aynı monoton çizgidedir. Her yıkama gerçek bitiş zamanına ilerletilir, doğal can yenilenmesi bastırılmaz; aktif eylemler için süre tahmini eklenmez. Bu bir süre ölçümü veya insan oynanışı değildir. Yavaş/erişilebilir oynama, net altın/dakika, kira/kapasite, dört rastgele iş ve provider fiyatları bu raporda yoktur.\n- Her döngü sınırlıdır (40 sipariş, bakımda500 adım, eksik paket başına100 raf işi); başarısız alım ilerlemeden dönmez. wallet-blocked/life-blocked sonuçları hata gizlemek için para eklenmeden raporlanır.\n"
	text += "\nDoğrulama: %d senaryo iki kez çalıştı; %d invariant kontrolü, %d hata. Rapor ancak hatasız koşuda yazılır.\n" % [rows.size(),checks,failures]
	if failures == 0:
		var file := FileAccess.open(REPORT_PATH,FileAccess.WRITE)
		if file == null:
			check(false,"Cannot write scenario report")
		else:
			file.store_string(text)
			file.close()
	print("Scenario simulation: %d rows repeated twice, %d checks, %d failures" % [rows.size(),checks,failures])
	for item in rows: print(JSON.stringify(item))
	quit(1 if failures else 0)
