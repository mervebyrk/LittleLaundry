extends "res://tools/test_packing_animation_ui.gd"
var transfers := 0
var trajectory: Array=[]
func rect_matches(first: Rect2, second: Rect2) -> bool:
	return first.get_center().distance_to(second.get_center())<1.0 and first.size.distance_to(second.size)<1.0
func data(rect: Rect2) -> Dictionary:
	return {"center":[rect.get_center().x,rect.get_center().y],"size":[rect.size.x,rect.size.y]}
func _run() -> void:
	output="/tmp/ll-packing-geometry-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		root.content_scale_size=extent
		root.size=extent
		for language in ["tr","en"]:
			cases+=1
			await setup_packing(false)
			main.settings.language=language
			main.Localization.set_language(language)
			main._open_recovery_job()
			await wait_ui()
			for step in range(3):
				var task: Dictionary=main.game.customer_small_job()
				var choice: String=main.game.SmallJob.target(task)
				var source=main.modal_stack.find_child("SmallJobArt",true,false)
				var button: Control=named("SmallJobChoice_"+choice)
				var parcel=button.find_child("SmallJobParcelArt",true,false)
				var expected_start: Rect2=source.packing_garment_global_rect()
				var expected_end: Rect2=parcel.packing_garment_global_rect()
				await fast_tap("SmallJobChoice_"+choice)
				var layer: Node=main.modal_stack.find_child("PackingMotion",true,false)
				require(layer!=null,"Flight exists for measured transfer")
				if layer==null:
					quit(1)
					return
				require(source.is_visible_in_tree() and is_equal_approx(source.modulate.a, 1.0), "The worktop stays visible while the garment moves")
				require(not source.piece_visible and not parcel.parcel_has_contents, "Only the moving garment is visible before landing")
				var flight: Control=layer.find_child("PackingFlight",true,false)
				require(rect_matches(layer.get_meta("flight_start_rect"),expected_start),"Flight begins at exact rendered garment bounds")
				var direction: Vector2=expected_end.get_center()-expected_start.get_center()
				var previous := -0.01
				var samples: Array=[]
				for frame in range(90):
					if layer.has_meta("flight_landing_rect"):break
					var actual: Rect2=flight.get_global_rect()
					var weight: float=(actual.get_center()-expected_start.get_center()).dot(direction)/direction.length_squared()
					var on_path: Vector2=expected_start.get_center()+direction*weight
					require(actual.get_center().distance_to(on_path)<1.5,"Flight centre stays on parcel path without pivot drift")
					require(weight>=previous-0.005 and weight>=-0.01 and weight<=1.01,"Flight advances smoothly without reverse jump or overshoot")
					require(actual.size.distance_to(expected_start.size.lerp(expected_end.size,weight))<1.5,"Flight scales consistently with actual garment frames")
					previous=weight
					samples.append(data(actual))
					if cases==1 and step==0 and weight>0.3 and weight<0.8:
						var picture := rendered_frame()
						require(picture != null and not picture.is_empty() and picture.save_png(output.path_join("aligned-flight.png")) == OK, "Aligned flight frame saved")
					await process_frame
				require(samples.size()>=2,"Multiple actual frames were measured")
				require(layer.has_meta("flight_landing_rect"),"Flight reaches parcel before closing")
				require(rect_matches(layer.get_meta("flight_landing_rect"),expected_end),"Flight lands at exact parcel garment centre and size")
				require(rect_matches(layer.get_meta("flight_landing_rect"),layer.get_meta("parcel_landing_rect")),"Handoff to parcel content has no position or scale snap")
				require(parcel.parcel_has_contents, "The parcel displays the garment after the handoff")
				trajectory.append({"extent":[extent.x,extent.y],"language":language,"choice":choice,"start":data(expected_start),"end":data(expected_end),"frames":samples})
				transfers+=1
				await finish_motion()
				require(main.game.customer_small_job().step==step+1,"Visual handoff advances exactly one already-committed step")
				require(main.game.coins==(17 if step==2 else 12),"Geometry does not change the once-only reward")
			await capture("%d-%s-completed"%[extent.x,language])
			main.queue_free()
			await process_frame
	var file:=FileAccess.open(output+"/trajectories.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(trajectory,"\t"))
	print("Packing geometry UI: %d checks, %d failures, %d cases, %d transfers"%[checks,failures,cases,transfers])
	quit(1 if failures else 0)
