package main

import (
	"encoding/json"
	"log"
	"net/http"
)

type Task struct {
	ID     int    `json:"id"`
	Title  string `json:"title"`
	UserID int    `json:"user_id"`
}

var tasks = []Task{
	{ID: 1, Title: "Write slides", UserID: 1},
	{ID: 2, Title: "Build demo", UserID: 1},
	{ID: 3, Title: "Review code", UserID: 2},
}

func main() {
	http.HandleFunc("/tasks", tasksHandler)

	log.Println("Task service running on :8082")
	log.Fatal(http.ListenAndServe(":8082", nil))
}

func tasksHandler(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(tasks)
}

func enableCORS(w http.ResponseWriter) {
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "GET, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
}
