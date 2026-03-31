package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
)

type User struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

type Task struct {
	ID     int    `json:"id"`
	Title  string `json:"title"`
	UserID int    `json:"user_id"`
}

var users = []User{
	{ID: 1, Name: "Hasan"},
	{ID: 2, Name: "Colin"},
}

var tasks = []Task{
	{ID: 1, Title: "Write slides", UserID: 1},
	{ID: 2, Title: "Build demo", UserID: 1},
	{ID: 3, Title: "Review code", UserID: 2},
}

func main() {
	http.HandleFunc("/", handleFrontend)
	http.HandleFunc("/users", handleUsers)
	http.HandleFunc("/tasks", handleTasks)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Println("Monolith running on port " + port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}

func handleFrontend(w http.ResponseWriter, r *http.Request) {
	http.ServeFile(w, r, "static/index.html")
}

func handleUsers(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(users)
}

func handleTasks(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(tasks)
}
