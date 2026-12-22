// PocketBase with only the parts this app uses: JavaScript hooks and
// migrations. It is compiled here instead of downloaded, so security fixes in
// Go and in libraries do not have to wait for the next PocketBase release.
package main

import (
	"log"

	"ganigeorgiev.com/pocketbase/pocketbase"
	"ganigeorgiev.com/pocketbase/pocketbase/plugins/jsvm"
)

func main() {
	app := pocketbase.New()

	// Reads pb_hooks and pb_migrations next to pb_data.
	jsvm.MustRegister(app, jsvm.Config{
		HooksWatch:    true,
		HooksPoolSize: 15,
	})

	if err := app.Start(); err != nil {
		log.Fatal(err)
	}
}
