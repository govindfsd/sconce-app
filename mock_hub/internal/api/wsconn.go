package api

import (
	"context"
	"net"

	"github.com/coder/websocket"
)

// WSConn turns a WebSocket that carries raw bytes in binary frames into a net.Conn.
// It goes through net.Pipe so that read and write deadlines (which net/http and
// crypto/tls set, for example while upgrading a request) behave like a socket's
// instead of closing the WebSocket.
func WSConn(ws *websocket.Conn) net.Conn {
	inner, outer := net.Pipe()
	ctx, cancel := context.WithCancel(context.Background())
	go func() { // WebSocket → pipe
		defer cancel()
		defer outer.Close()
		for {
			_, data, err := ws.Read(ctx)
			if err != nil {
				return
			}
			if _, err := outer.Write(data); err != nil {
				return
			}
		}
	}()
	go func() { // pipe → WebSocket
		defer cancel()
		defer ws.Close(websocket.StatusNormalClosure, "")
		buf := make([]byte, 32<<10)
		for {
			n, err := outer.Read(buf)
			if err != nil {
				return
			}
			if err := ws.Write(ctx, websocket.MessageBinary, buf[:n]); err != nil {
				return
			}
		}
	}()
	return inner
}
