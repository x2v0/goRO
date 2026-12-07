package main

import (
	"flag"
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"
)

func check(name, url string, token string, expected int, header bool) string {
	req, _ := http.NewRequest("GET", url, nil)
	if token != "" {
		if header {
			req.Header.Set("Authorization", "Bearer "+token)
		} else {
			req.URL.RawQuery = "token=" + token
		}
	}
	res, err := http.DefaultClient.Do(req)
	if err != nil {
		fmt.Printf("FAIL: %s - %v\n", name, err)
		os.Exit(1)
	}
	defer res.Body.Close()
	body, _ := io.ReadAll(res.Body)
	if res.StatusCode != expected {
		fmt.Printf("FAIL: %s - expected %d, got %d\n", name, expected, res.StatusCode)
		os.Exit(1)
	}
	fmt.Printf("PASS: %s\n", name)
	return string(body)
}

func main() {
	port := flag.Int("port", 8333, "HTTP port")
	token := flag.String("token", "secret123", "API token")
	flag.Parse()

	base := fmt.Sprintf("http://127.0.0.1:%d", *port)
	fmt.Printf("=== Testing REST API on %s (Go) ===\n", base)

	check("401 Unauthorized (no token)", base+"/api/options", "", 401, false)
	check("200 OK (Bearer token)", base+"/api/options", *token, 200, true)
	check("200 OK (Query token)", base+"/api/options", *token, 200, false)

	body := check("200 OK (files)", base+"/api/files", *token, 200, true)
	body = strings.TrimSpace(body)
	if !strings.HasPrefix(body, "[") {
		fmt.Printf("FAIL: unexpected /api/files body: %s\n", body)
		os.Exit(1)
	}

	fmt.Println("=== ALL GO TESTS PASSED ===")
}


