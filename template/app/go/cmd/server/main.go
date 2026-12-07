// Application entry point for goRO (Read-Only).
package main

import (
	"embed"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"strings"
	"sync"

	"github.com/x2v0/goshell-android/shell/go/pkg/repository"
	"github.com/x2v0/goshell-android/shell/go/pkg/repository/fs"
	"github.com/x2v0/goshell-android/shell/go/pkg/server"
)

//go:embed ui/*
var uiFS embed.FS

var logMu sync.Mutex
var logBuf []string
var logMax = 500

type ringWriter struct{}

func (ringWriter) Write(p []byte) (int, error) {
	logMu.Lock()
	defer logMu.Unlock()
	logBuf = append(logBuf, strings.TrimRight(string(p), "\n"))
	if len(logBuf) > logMax {
		logBuf = logBuf[len(logBuf)-logMax:]
	}
	return len(p), nil
}

func setupMux(repo repository.Repository, root string, token string) *http.ServeMux {
	s := server.New(repo)
	mux := s.Mux

	auth := func(h http.HandlerFunc) http.HandlerFunc {
		return func(w http.ResponseWriter, r *http.Request) {
			if token == "" {
				h(w, r)
				return
			}
			t := r.Header.Get("Authorization")
			if strings.HasPrefix(t, "Bearer ") {
				t = strings.TrimPrefix(t, "Bearer ")
			} else {
				t = r.URL.Query().Get("token")
			}
			if t != token {
				http.Error(w, "Unauthorized", http.StatusUnauthorized)
				return
			}
			h(w, r)
		}
	}

	mux.HandleFunc("/api/logs", auth(func(w http.ResponseWriter, r *http.Request) {
		logMu.Lock()
		buf := strings.Join(logBuf, "\n")
		logMu.Unlock()
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]string{"logs": buf})
	}))

	mux.HandleFunc("/api/files", auth(func(w http.ResponseWriter, r *http.Request) {
		dir := r.URL.Query().Get("dir")
		entries, err := repo.List(r.Context(), dir)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(entries)
	}))

	mux.HandleFunc("/api/options", auth(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]interface{}{
			"root":      root,
			"endpoints": []string{"/api/logs", "/api/files", "/api/options"},
		})
	}))

	// Serve static UI files
	mux.Handle("/ui/", http.FileServer(http.FS(uiFS)))

	// Serve index.html with injected token
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" {
			http.NotFound(w, r)
			return
		}
		data, err := uiFS.ReadFile("ui/index.html")
		if err != nil {
			http.Error(w, "UI not found", http.StatusInternalServerError)
			return
		}
		html := strings.Replace(string(data), "</head>", fmt.Sprintf("<script>window.API_TOKEN = '%s';</script></head>", token), 1)
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		w.Write([]byte(html))
	})

	return mux
}

func main() {
	root := flag.String("root", "content", "content directory")
	port := flag.Int("port", {{PORT}}, "HTTP listen port")
	token := flag.String("token", "", "API token")
	_ = flag.String("storage-url", "", "ignored in goRO")
	_ = flag.String("log-level", "info", "ignored")
	flag.Parse()

	log.SetOutput(io.MultiWriter(os.Stdout, ringWriter{}))

	repo, err := fs.NewFS(*root)
	if err != nil {
		log.Fatalf("fs.NewFS: %v", err)
	}

	mux := setupMux(repo, *root, *token)
	addr := fmt.Sprintf("127.0.0.1:%d", *port)
	log.Printf("listening on %s", addr)
	log.Fatal(http.ListenAndServe(addr, mux))
}
