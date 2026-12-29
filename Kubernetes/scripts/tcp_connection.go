package main 

import ( 
	"fmt"
	"net"
	"time"
)

func tcpConnection(host string, port int)(bool, float64, error) {
	address := net.JoinHostPort(host, fmt.Sprint(port))
	start := time.Now()

	conn, err := net.DialTimeout("tcp", address, 3*time.Second)
	latency := float64(time.Since(start).Milliseconds()) / 1000

	if err != nil {
		return false, latency, err
	}

	defer conn.Close()
	return true, latency, nil
}

func main() {
	host := "127.0.0.1"
	port := 3000

	status, latency, err := tcpConnection(host, port)

	if err != nil {
		fmt.Printf("[ERROR] %v\n", err)
		return
	}

	fmt.Printf("[INFO] Host: %s\n", host)
	fmt.Printf("[INFO] Port: %d\n", port)
	fmt.Printf("[INFO] Status: %t\n", status)
	fmt.Printf("[INFO] Latency: %.2f ms\n", latency)

}