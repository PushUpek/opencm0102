#+build !js
package main

main :: proc() {
	app_init()
	defer app_shutdown()
	for app_update_and_draw() {}
}
