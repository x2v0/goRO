// Application entry point. Copy-and-edit this file for your app.
package main

import (
	"flag"
	"fmt"
	"log"
	"net/http"

	"github.com/x2v0/goshell-android/shell/go/pkg/repository/fs"
	"github.com/x2v0/goshell-android/shell/go/pkg/server"
)

func main() {
	root := flag.String("root", "content", "content directory")
	port := flag.Int("port", {{PORT}}, "HTTP listen port")
	flag.Parse()

	repo, err := fs.NewFS(*root)
	if err != nil {
		log.Fatalf("fs.NewFS: %v", err)
	}

	s := server.New(repo)

	s.Mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" {
			http.NotFound(w, r)
			return
		}
		entries, err := repo.List(r.Context(), "")
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		fmt.Fprintf(w, "<h1>Hello from shell</h1>\n<ul>\n")
		for _, e := range entries {
			kind := "file"
			if e.IsDir {
				kind = "dir"
			}
			fmt.Fprintf(w, "<li>%s (%s, %d bytes)</li>\n", e.Path, kind, e.Size)
		}
		fmt.Fprintf(w, "</ul>\n")
	})

	addr := fmt.Sprintf("127.0.0.1:%d", *port)
	log.Fatal(s.Run(addr))
}
