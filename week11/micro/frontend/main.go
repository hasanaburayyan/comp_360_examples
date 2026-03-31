package main

import (
	"html/template"
	"log"
	"net/http"
	"os"
)

type PageData struct {
	UserServiceURL string
	TaskServiceURL string
}

func main() {
	// Get service URLs from environment variables or use defaults
	userServiceURL := os.Getenv("USER_SERVICE_URL")
	userServiceURL = "http://localhost:8081/users"
	// if userServiceURL == "" {
	// }

	taskServiceURL := os.Getenv("TASK_SERVICE_URL")
	taskServiceURL = "http://localhost:8082/tasks"
	// if taskServiceURL == "" {
	// }

	pageData := PageData{
		UserServiceURL: userServiceURL,
		TaskServiceURL: taskServiceURL,
	}

	// Serve static files
	fs := http.FileServer(http.Dir("./static"))

	// Handle root path with template substitution
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == "/" {
			// Read the HTML template
			htmlContent, err := os.ReadFile("./static/index.html")
			if err != nil {
				log.Printf("Error reading HTML file: %v", err)
				http.Error(w, "Internal Server Error", http.StatusInternalServerError)
				return
			}

			// Create template and substitute variables
			tmpl, err := template.New("index").Parse(string(htmlContent))
			if err != nil {
				log.Printf("Error parsing template: %v", err)
				http.Error(w, "Internal Server Error", http.StatusInternalServerError)
				return
			}

			w.Header().Set("Content-Type", "text/html")
			err = tmpl.Execute(w, pageData)
			if err != nil {
				log.Printf("Error executing template: %v", err)
				http.Error(w, "Internal Server Error", http.StatusInternalServerError)
				return
			}
		} else {
			// Serve other static files normally
			fs.ServeHTTP(w, r)
		}
	})

	log.Println("Frontend running on :3000")
	log.Printf("User Service URL: %s", userServiceURL)
	log.Printf("Task Service URL: %s", taskServiceURL)
	log.Fatal(http.ListenAndServe(":3000", nil))
}
