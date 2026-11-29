// Package api holds the wire types, error codes and small helpers shared by the
// mock hub and mock relay. It mirrors docs/api-contract.md.
package api

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"strings"
)

// Error is a contract error (section 1.2).
type Error struct {
	Status      int    `json:"-"`
	Code        string `json:"code"`
	Message     string `json:"message"`
	Field       string `json:"field,omitempty"`
	RetryAfterS int    `json:"retryAfterS,omitempty"`
}

func (e *Error) Error() string { return e.Code + ": " + e.Message }

// Err builds an *Error.
func Err(status int, code, msg string) *Error {
	return &Error{Status: status, Code: code, Message: msg}
}

// Common errors.
func Validation(field, msg string) *Error {
	return &Error{Status: 400, Code: "VALIDATION", Message: msg, Field: field}
}
func NotFound() *Error        { return Err(404, "NOT_FOUND", "Not found.") }
func Forbidden() *Error       { return Err(403, "FORBIDDEN", "Your role does not allow this.") }
func Unauthenticated() *Error { return Err(401, "UNAUTHENTICATED", "Sign in again.") }
func RateLimited(after int) *Error {
	return &Error{Status: 429, Code: "RATE_LIMITED", Message: "Too many attempts.", RetryAfterS: after}
}

// WriteJSON writes v as JSON with the given status.
func WriteJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	if v != nil {
		_ = json.NewEncoder(w).Encode(v)
	}
}

// WriteErr writes err in the contract error shape. Non-contract errors become INTERNAL.
func WriteErr(w http.ResponseWriter, err error) {
	var e *Error
	if !errors.As(err, &e) {
		log.Printf("internal error: %v", err)
		e = Err(500, "INTERNAL", "Something went wrong.")
	}
	if e.RetryAfterS > 0 {
		w.Header().Set("Retry-After", fmt.Sprint(e.RetryAfterS))
	}
	WriteJSON(w, e.Status, map[string]any{"error": e})
}

// ReadJSON decodes a JSON body (max 1 MB) into v.
func ReadJSON(r *http.Request, v any) error {
	body, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
	if err != nil {
		return Validation("", "Could not read the request body.")
	}
	if len(strings.TrimSpace(string(body))) == 0 {
		return Validation("", "Request body is required.")
	}
	if err := json.Unmarshal(body, v); err != nil {
		return Validation("", "Request body is not valid JSON: "+err.Error())
	}
	return nil
}

// Handler adapts a func that returns an error to http.HandlerFunc.
func Handler(f func(w http.ResponseWriter, r *http.Request) error) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if err := f(w, r); err != nil {
			WriteErr(w, err)
		}
	}
}

// Page is a paged list.
type Page[T any] struct {
	Items      []T     `json:"items"`
	NextCursor *string `json:"nextCursor"`
}

// Items is an unpaged list.
type Items[T any] struct {
	Items []T `json:"items"`
}

// Roles.
const (
	RoleOwner  = "owner"
	RoleAdmin  = "admin"
	RoleViewer = "viewer"
)

// RoleAtLeast reports whether role has at least the rights of min.
func RoleAtLeast(role, min string) bool {
	rank := map[string]int{RoleViewer: 1, RoleAdmin: 2, RoleOwner: 3}
	return rank[role] >= rank[min] && rank[min] > 0
}
