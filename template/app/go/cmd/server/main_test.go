package main

import (
	"context"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/x2v0/goshell-android/shell/go/pkg/repository"
)

type mockRepo struct{}

func (m *mockRepo) Get(ctx context.Context, path string) ([]byte, error) { return nil, nil }
func (m *mockRepo) List(ctx context.Context, dir string) ([]repository.Entry, error) {
	return []repository.Entry{{Path: "test.md", Size: 10, IsDir: false}}, nil
}
func (m *mockRepo) Save(ctx context.Context, path string, data []byte) error { return nil }
func (m *mockRepo) Refresh() repository.RefreshResult                      { return repository.RefreshResult{} }
func (m *mockRepo) LastModified() time.Time                                { return time.Time{} }
func (m *mockRepo) Close() error                                           { return nil }

func TestAuth(t *testing.T) {
	repo := &mockRepo{}
	token := "secret123"
	mux := setupMux(repo, "content", token)

	// 1. Без токена (должен быть 401)
	req := httptest.NewRequest("GET", "/api/options", nil)
	rr := httptest.NewRecorder()
	mux.ServeHTTP(rr, req)
	if rr.Code != http.StatusUnauthorized {
		t.Errorf("expected 401, got %d", rr.Code)
	}

	// 2. С токеном в заголовке (должен быть 200)
	req = httptest.NewRequest("GET", "/api/options", nil)
	req.Header.Set("Authorization", "Bearer "+token)
	rr = httptest.NewRecorder()
	mux.ServeHTTP(rr, req)
	if rr.Code != http.StatusOK {
		t.Errorf("expected 200, got %d", rr.Code)
	}

	// 3. С токеном в query (должен быть 200)
	req = httptest.NewRequest("GET", "/api/options?token="+token, nil)
	rr = httptest.NewRecorder()
	mux.ServeHTTP(rr, req)
	if rr.Code != http.StatusOK {
		t.Errorf("expected 200, got %d", rr.Code)
	}
}

func TestApiFiles(t *testing.T) {
	repo := &mockRepo{}
	mux := setupMux(repo, "content", "")
	req := httptest.NewRequest("GET", "/api/files", nil)
	rr := httptest.NewRecorder()
	mux.ServeHTTP(rr, req)
	if rr.Code != http.StatusOK {
		t.Errorf("expected 200, got %d", rr.Code)
	}
	if !strings.Contains(rr.Body.String(), "test.md") {
		t.Errorf("expected test.md in response, got: %s", rr.Body.String())
	}
}
