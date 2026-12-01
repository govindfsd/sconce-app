package relay

import (
	"fmt"
	"io"
	"net/http"
	"slices"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// ---- account (5.1) ----

type meResponse struct {
	UID              string            `json:"uid"`
	Email            string            `json:"email"`
	EmailVerified    bool              `json:"emailVerified"`
	DisplayName      string            `json:"displayName"`
	Phone            string            `json:"phone"`
	PhotoURL         *string           `json:"photoUrl"`
	EmergencyContact *EmergencyContact `json:"emergencyContact"`
	CreatedAt        time.Time         `json:"createdAt"`
}

func meOf(u *User) meResponse {
	return meResponse{u.UID, u.Email, u.EmailVerified, u.DisplayName, u.Phone, u.PhotoURL, u.EmergencyContact, u.CreatedAt}
}

func (r *Relay) getMe(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	api.WriteJSON(w, 200, meOf(r.st.Users[p.UID]))
	return nil
}

func (r *Relay) patchMe(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		DisplayName      *string           `json:"displayName"`
		Phone            *string           `json:"phone"`
		EmergencyContact *EmergencyContact `json:"emergencyContact"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	if body.DisplayName != nil && len(*body.DisplayName) > 80 {
		return api.Validation("displayName", "Name is too long.")
	}
	if body.Phone != nil && *body.Phone != "" && !validPhone(*body.Phone) {
		return api.Validation("phone", "Phone number must look like +919876543210.")
	}
	if body.EmergencyContact != nil && body.EmergencyContact.Phone != "" && !validPhone(body.EmergencyContact.Phone) {
		return api.Validation("emergencyContact.phone", "Phone number must look like +919876543210.")
	}
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	u := r.st.Users[p.UID]
	if body.DisplayName != nil {
		u.DisplayName = strings.TrimSpace(*body.DisplayName)
	}
	if body.Phone != nil {
		u.Phone = *body.Phone
	}
	if body.EmergencyContact != nil {
		if body.EmergencyContact.Name == "" && body.EmergencyContact.Phone == "" {
			u.EmergencyContact = nil
		} else {
			u.EmergencyContact = body.EmergencyContact
		}
	}
	r.saveLocked()
	api.WriteJSON(w, 200, meOf(u))
	return nil
}

func validPhone(s string) bool {
	if !strings.HasPrefix(s, "+") || len(s) < 8 || len(s) > 16 {
		return false
	}
	for _, c := range s[1:] {
		if c < '0' || c > '9' {
			return false
		}
	}
	return true
}

func (r *Relay) putPhoto(w http.ResponseWriter, req *http.Request) error {
	if ct := req.Header.Get("Content-Type"); ct != "image/jpeg" {
		return api.Validation("Content-Type", "Photo must be image/jpeg.")
	}
	data, err := io.ReadAll(io.LimitReader(req.Body, 1<<20+1))
	if err != nil || len(data) == 0 {
		return api.Validation("", "Photo is missing.")
	}
	if len(data) > 1<<20 {
		return api.Validation("", "Photo must be 1 MB or smaller.")
	}
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	r.st.Photos[p.UID] = data
	url := fmt.Sprintf("%s/v1/photos/%s.jpg?v=%d", r.cfg.PublicURL, p.UID, time.Now().Unix())
	r.st.Users[p.UID].PhotoURL = &url
	r.saveLocked()
	api.WriteJSON(w, 200, map[string]string{"photoUrl": url})
	return nil
}

func (r *Relay) deletePhoto(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	delete(r.st.Photos, p.UID)
	r.st.Users[p.UID].PhotoURL = nil
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) getPhoto(w http.ResponseWriter, req *http.Request) error {
	uid := strings.TrimSuffix(req.PathValue("file"), ".jpg")
	r.mu.Lock()
	data := r.st.Photos[uid]
	r.mu.Unlock()
	if data == nil {
		return api.NotFound()
	}
	w.Header().Set("Content-Type", "image/jpeg")
	_, _ = w.Write(data)
	return nil
}

func (r *Relay) postDevice(w http.ResponseWriter, req *http.Request) error {
	var d Device
	if err := api.ReadJSON(req, &d); err != nil {
		return err
	}
	if d.DeviceID == "" || d.FCMToken == "" {
		return api.Validation("deviceId", "deviceId and fcmToken are required.")
	}
	if d.Platform != "ios" && d.Platform != "android" {
		return api.Validation("platform", "Platform must be ios or android.")
	}
	d.UpdatedAt = time.Now()
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	r.st.Users[p.UID].Devices[d.DeviceID] = &d
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) deleteDevice(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	delete(r.st.Users[p.UID].Devices, req.PathValue("deviceId"))
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) revokeAll(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	now := time.Now().Unix()
	r.mu.Lock()
	defer r.mu.Unlock()
	u := r.st.Users[p.UID]
	// +1 so that tokens minted in this same second are cut too.
	u.TokensValidAfter = now + 1
	u.Devices = map[string]*Device{}
	for _, h := range r.st.Hubs {
		if h.Members[p.UID] != nil {
			r.revokeLocked(h.ID, api.Control{UID: p.UID, Before: u.TokensValidAfter})
			r.syncMembersLocked(h)
		}
	}
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) deleteMe(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	if time.Now().Unix()-p.AuthTime > 300 {
		return api.Err(403, "RECENT_LOGIN_REQUIRED", "Sign in again to delete your account.")
	}
	r.mu.Lock()
	defer r.mu.Unlock()
	for _, h := range r.st.Hubs {
		if h.Owner == p.UID {
			r.releaseLocked(h, false)
		} else if h.Members[p.UID] != nil {
			delete(h.Members, p.UID)
			r.revokeLocked(h.ID, api.Control{UID: p.UID, Before: time.Now().Unix() + 1})
			r.syncMembersLocked(h)
		}
	}
	for id, inv := range r.st.Invites {
		if inv.InvitedBy == p.UID || strings.EqualFold(inv.Email, p.Email) {
			delete(r.st.Invites, id)
		}
	}
	delete(r.st.Users, p.UID)
	delete(r.st.Photos, p.UID)
	r.saveLocked()
	api.WriteJSON(w, 202, map[string]any{"completesBy": time.Now().Add(time.Hour)})
	return nil
}

// ---- hubs (5.2) ----

type myHub struct {
	HubID      string     `json:"hubId"`
	Name       string     `json:"name"`
	Role       string     `json:"role"`
	Online     bool       `json:"online"`
	LastSeenAt *time.Time `json:"lastSeenAt"`
	CertSHA256 string     `json:"certSha256"`
	// NotifyHubOffline is this member's choice for the relay's "hub offline" alert.
	NotifyHubOffline bool `json:"notifyHubOffline"`
}

func (r *Relay) myHubs(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	out := []myHub{}
	for _, h := range r.st.Hubs {
		if m := h.Members[p.UID]; m != nil {
			out = append(out, myHub{h.ID, h.Name, m.Role, r.conns[h.ID] != nil, h.LastSeenAt, h.CertSHA256, m.NotifyHubOffline})
		}
	}
	slices.SortFunc(out, func(a, b myHub) int { return strings.Compare(a.HubID, b.HubID) })
	api.WriteJSON(w, 200, api.Items[myHub]{Items: out})
	return nil
}

func (r *Relay) claim(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		HubID      string `json:"hubId"`
		ClaimCode  string `json:"claimCode"`
		SetupNonce []byte `json:"setupNonce"`
		Name       string `json:"name"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	if body.HubID == "" || body.ClaimCode == "" || len(body.SetupNonce) == 0 {
		return api.Validation("hubId", "hubId, claimCode and setupNonce are required.")
	}
	name := strings.TrimSpace(body.Name)
	if name == "" {
		name = "Home"
	}
	p := principal(req)
	if !p.EmailVerified {
		return api.Err(403, "EMAIL_NOT_VERIFIED", "Verify your email first.")
	}
	if after, ok := r.limiter.allow("claim-user:"+p.UID, 5, 10*time.Minute); !ok {
		return api.RateLimited(after)
	}
	if after, ok := r.limiter.allow("claim-hub:"+body.HubID, 10, time.Hour); !ok {
		return api.RateLimited(after)
	}
	r.mu.Lock()
	h := r.st.Hubs[body.HubID]
	c := r.conns[body.HubID]
	if h != nil && h.Owner != "" {
		r.mu.Unlock()
		return api.Err(409, "HUB_ALREADY_OWNED", "This hub already has an owner. Reset the hub to set it up again.")
	}
	r.mu.Unlock()
	if h == nil || c == nil {
		return api.Err(503, "HUB_OFFLINE", "The hub is not connected yet.")
	}
	res, err := c.request(req.Context(), api.Control{Type: "claim.verify", UID: p.UID, ClaimCode: body.ClaimCode, SetupNonce: body.SetupNonce}, 10*time.Second)
	if err != nil {
		return api.Err(503, "HUB_OFFLINE", "The hub did not answer.")
	}
	if res.OK == nil || !*res.OK {
		switch res.Error {
		case "HUB_ALREADY_OWNED":
			return api.Err(409, "HUB_ALREADY_OWNED", "This hub already has an owner.")
		default:
			return api.Err(400, "CLAIM_CODE_INVALID", "The code does not match this hub.")
		}
	}
	r.mu.Lock()
	defer r.mu.Unlock()
	h.Owner = p.UID
	h.Name = name
	h.PendingRelease = false
	h.Members = map[string]*MemberRec{p.UID: {Role: api.RoleOwner, JoinedAt: time.Now(), NotifyHubOffline: true}}
	r.syncMembersLocked(h)
	r.saveLocked()
	api.WriteJSON(w, 201, map[string]string{"hubId": h.ID, "name": h.Name, "role": api.RoleOwner})
	return nil
}

func (r *Relay) patchHub(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		Name string `json:"name"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	name := strings.TrimSpace(body.Name)
	if name == "" || len(name) > 40 {
		return api.Validation("name", "Name must be 1 to 40 characters.")
	}
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	if !api.RoleAtLeast(role, api.RoleAdmin) {
		return api.Forbidden()
	}
	h.Name = name
	r.saveLocked()
	api.WriteJSON(w, 200, map[string]string{"hubId": h.ID, "name": h.Name})
	return nil
}

func (r *Relay) deleteHub(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	if role != api.RoleOwner {
		return api.Forbidden()
	}
	r.releaseLocked(h, false)
	r.saveLocked()
	w.WriteHeader(202)
	return nil
}

// releaseLocked removes every member and tells the hub to wipe itself (5.4).
func (r *Relay) releaseLocked(h *HubRec, forgetWiFi bool) {
	before := time.Now().Unix() + 1
	for uid := range h.Members {
		r.revokeLocked(h.ID, api.Control{UID: uid, Before: before})
	}
	h.Members = map[string]*MemberRec{}
	r.dropAllLocked(h.ID) // backups go with the hub (real deletion)
	h.Owner = ""
	h.Name = ""
	h.PendingRelease = true
	h.ForgetWiFi = forgetWiFi
	for id, inv := range r.st.Invites {
		if inv.HubID == h.ID {
			delete(r.st.Invites, id)
		}
	}
	r.syncMembersLocked(h)
	if c := r.conns[h.ID]; c != nil {
		go r.sendRelease(c, h.ID, forgetWiFi)
	}
}

func (r *Relay) sendRelease(c *hubConn, hubID string, forget bool) {
	ctx, cancel := contextTimeout(30 * time.Second)
	defer cancel()
	if _, err := c.request(ctx, api.Control{Type: "release", ForgetWiFi: forget}, 30*time.Second); err != nil {
		return
	}
	r.mu.Lock()
	defer r.mu.Unlock()
	if h := r.st.Hubs[hubID]; h != nil && h.Owner == "" {
		h.PendingRelease = false
		r.saveLocked()
	}
}

func (r *Relay) token(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		SID     string `json:"sid"`
		Offline bool   `json:"offline"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	if body.SID == "" || len(body.SID) > 64 {
		return api.Validation("sid", "sid is required.")
	}
	p := principal(req)
	if after, ok := r.limiter.allow("token:"+p.UID, 60, time.Minute); !ok {
		return api.RateLimited(after)
	}
	r.mu.Lock()
	h, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	r.mu.Unlock()
	if err != nil {
		return err
	}
	if body.Offline && !api.RoleAtLeast(role, api.RoleAdmin) {
		return api.Forbidden()
	}
	tok, exp, err := r.mintHubToken(h.ID, p.UID, role, body.SID, body.Offline)
	if err != nil {
		return err
	}
	api.WriteJSON(w, 200, map[string]any{"token": tok, "expiresAt": exp})
	return nil
}

// ---- members and invites (5.3) ----

type memberOut struct {
	UID         string    `json:"uid"`
	DisplayName string    `json:"displayName"`
	Email       string    `json:"email"`
	PhotoURL    *string   `json:"photoUrl"`
	Role        string    `json:"role"`
	JoinedAt    time.Time `json:"joinedAt"`
}

func (r *Relay) listMembers(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, _, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	out := []memberOut{}
	for uid, m := range h.Members {
		u := r.st.Users[uid]
		mo := memberOut{UID: uid, DisplayName: displayName(u), Role: m.Role, JoinedAt: m.JoinedAt}
		if u != nil {
			mo.Email, mo.PhotoURL = u.Email, u.PhotoURL
		}
		out = append(out, mo)
	}
	rank := map[string]int{api.RoleOwner: 0, api.RoleAdmin: 1, api.RoleViewer: 2}
	slices.SortFunc(out, func(a, b memberOut) int {
		if rank[a.Role] != rank[b.Role] {
			return rank[a.Role] - rank[b.Role]
		}
		return a.JoinedAt.Compare(b.JoinedAt)
	})
	api.WriteJSON(w, 200, api.Items[memberOut]{Items: out})
	return nil
}

func (r *Relay) patchMember(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		Role             *string `json:"role"`
		NotifyHubOffline *bool   `json:"notifyHubOffline"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	target := req.PathValue("uid")
	if target == "me" {
		if body.NotifyHubOffline != nil {
			h.Members[p.UID].NotifyHubOffline = *body.NotifyHubOffline
		}
		r.saveLocked()
		w.WriteHeader(204)
		return nil
	}
	m := h.Members[target]
	if m == nil {
		return api.NotFound()
	}
	if !api.RoleAtLeast(role, api.RoleAdmin) || m.Role == api.RoleOwner {
		return api.Forbidden()
	}
	if body.Role == nil || (*body.Role != api.RoleAdmin && *body.Role != api.RoleViewer) {
		return api.Validation("role", "Role must be admin or viewer.")
	}
	m.Role = *body.Role
	r.syncMembersLocked(h)
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) deleteMember(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	target := req.PathValue("uid")
	if target == "me" {
		target = p.UID
	}
	m := h.Members[target]
	if m == nil {
		return api.NotFound()
	}
	if m.Role == api.RoleOwner {
		return api.Err(403, "FORBIDDEN", "The owner cannot be removed. Release the hub instead.")
	}
	if target != p.UID && !api.RoleAtLeast(role, api.RoleAdmin) {
		return api.Forbidden()
	}
	delete(h.Members, target)
	r.revokeLocked(h.ID, api.Control{UID: target, Before: time.Now().Unix() + 1})
	r.syncMembersLocked(h)
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

type inviteOut struct {
	ID        string `json:"id"`
	HubID     string `json:"hubId"`
	HubName   string `json:"hubName"`
	Email     string `json:"email"`
	Role      string `json:"role"`
	Status    string `json:"status"`
	InvitedBy struct {
		DisplayName string `json:"displayName"`
	} `json:"invitedBy"`
	ExpiresAt time.Time `json:"expiresAt"`
	Link      string    `json:"link"`
}

func (r *Relay) inviteOutLocked(inv *Invite) inviteOut {
	o := inviteOut{ID: inv.ID, HubID: inv.HubID, Email: inv.Email, Role: inv.Role, Status: inv.Status, ExpiresAt: inv.ExpiresAt,
		Link: r.cfg.PublicURL + "/i/" + inv.ID}
	if h := r.st.Hubs[inv.HubID]; h != nil {
		o.HubName = h.Name
	}
	o.InvitedBy.DisplayName = displayName(r.st.Users[inv.InvitedBy])
	return o
}

func (r *Relay) createInvite(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		Email string `json:"email"`
		Role  string `json:"role"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	email := strings.ToLower(strings.TrimSpace(body.Email))
	if at := strings.Index(email, "@"); at < 1 || at == len(email)-1 || strings.ContainsAny(email, " ,;") {
		return api.Validation("email", "Enter a valid email address.")
	}
	if body.Role != api.RoleAdmin && body.Role != api.RoleViewer {
		return api.Validation("role", "Role must be admin or viewer.")
	}
	p := principal(req)
	hubID := req.PathValue("hubId")
	r.mu.Lock()
	defer r.mu.Unlock()
	h, role, err := r.hubAndRoleLocked(hubID, p.UID)
	if err != nil {
		return err
	}
	if !api.RoleAtLeast(role, api.RoleAdmin) {
		return api.Forbidden()
	}
	for uid := range h.Members {
		if u := r.st.Users[uid]; u != nil && strings.EqualFold(u.Email, email) {
			return api.Err(409, "CONFLICT", "This person is already a member.")
		}
	}
	if after, ok := r.limiter.allow("invite:"+hubID, 20, 24*time.Hour); !ok {
		return api.RateLimited(after)
	}
	inv := &Invite{ID: api.RandomID("inv_"), HubID: hubID, Email: email, Role: body.Role, InvitedBy: p.UID,
		Status: "pending", CreatedAt: time.Now(), ExpiresAt: time.Now().Add(7 * 24 * time.Hour)}
	r.st.Invites[inv.ID] = inv
	r.saveLocked()
	api.WriteJSON(w, 201, r.inviteOutLocked(inv))
	return nil
}

func (r *Relay) listInvites(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	if _, _, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID); err != nil {
		return err
	}
	var pending []*Invite
	for _, inv := range r.st.Invites {
		if inv.HubID == req.PathValue("hubId") && inv.Status == "pending" && time.Now().Before(inv.ExpiresAt) {
			pending = append(pending, inv)
		}
	}
	// Oldest first, so the list does not reorder between refreshes.
	slices.SortFunc(pending, func(a, b *Invite) int { return a.CreatedAt.Compare(b.CreatedAt) })
	out := []inviteOut{}
	for _, inv := range pending {
		out = append(out, r.inviteOutLocked(inv))
	}
	api.WriteJSON(w, 200, api.Items[inviteOut]{Items: out})
	return nil
}

func (r *Relay) cancelInvite(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	_, role, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	inv := r.st.Invites[req.PathValue("inviteId")]
	if inv == nil || inv.HubID != req.PathValue("hubId") {
		return api.NotFound()
	}
	if !api.RoleAtLeast(role, api.RoleAdmin) {
		return api.Forbidden()
	}
	delete(r.st.Invites, inv.ID)
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) myInvites(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	out := []inviteOut{}
	if p.EmailVerified {
		for _, inv := range r.st.Invites {
			if strings.EqualFold(inv.Email, p.Email) && inv.Status == "pending" && time.Now().Before(inv.ExpiresAt) {
				out = append(out, r.inviteOutLocked(inv))
			}
		}
	}
	api.WriteJSON(w, 200, api.Items[inviteOut]{Items: out})
	return nil
}

// inviteForMeLocked finds a pending invite addressed to the caller.
func (r *Relay) inviteForMeLocked(id string, p Principal) (*Invite, error) {
	inv := r.st.Invites[id]
	if inv == nil || inv.Status != "pending" || time.Now().After(inv.ExpiresAt) || !strings.EqualFold(inv.Email, p.Email) {
		return nil, api.NotFound()
	}
	if !p.EmailVerified {
		return nil, api.Err(403, "EMAIL_NOT_VERIFIED", "Verify your email to accept this invite.")
	}
	return inv, nil
}

func (r *Relay) acceptInvite(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	inv, err := r.inviteForMeLocked(req.PathValue("inviteId"), p)
	if err != nil {
		return err
	}
	h := r.st.Hubs[inv.HubID]
	if h == nil || h.Owner == "" {
		return api.NotFound()
	}
	if h.Members[p.UID] == nil {
		h.Members[p.UID] = &MemberRec{Role: inv.Role, JoinedAt: time.Now(), NotifyHubOffline: true}
	}
	inv.Status = "accepted"
	delete(r.st.Invites, inv.ID)
	r.syncMembersLocked(h)
	r.saveLocked()
	api.WriteJSON(w, 200, map[string]string{"hubId": h.ID, "name": h.Name, "role": h.Members[p.UID].Role})
	return nil
}

func (r *Relay) declineInvite(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	inv, err := r.inviteForMeLocked(req.PathValue("inviteId"), p)
	if err != nil {
		return err
	}
	delete(r.st.Invites, inv.ID)
	r.saveLocked()
	w.WriteHeader(204)
	return nil
}

func (r *Relay) invitePage(w http.ResponseWriter, req *http.Request) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	fmt.Fprint(w, `<!doctype html><meta name=viewport content="width=device-width"><title>Sconce invite</title>
<body style="font-family:sans-serif;padding:24px;max-width:480px"><h1>You have been invited</h1>
<p>Open the Sconce app and sign in with the email address this invite was sent to. The invite appears on the first screen.</p></body>`)
}

func (r *Relay) getBlob(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	b := r.blobs[req.PathValue("blobId")]
	var allowed bool
	if b != nil {
		h := r.st.Hubs[b.hubID]
		allowed = h != nil && h.Members[p.UID] != nil && time.Now().Before(b.expires)
	}
	r.mu.Unlock()
	if !allowed {
		return api.NotFound()
	}
	w.Header().Set("Content-Type", "application/octet-stream")
	w.Header().Set("Cache-Control", "no-store")
	_, _ = w.Write(b.data)
	return nil
}

// putPresence passes a phone's "left home" / "arrived home" to the hub (section 7.12). The
// relay keeps nothing: the location itself never leaves the phone.
func (r *Relay) putPresence(w http.ResponseWriter, req *http.Request) error {
	var body struct {
		DeviceID string `json:"deviceId"`
		State    string `json:"state"`
	}
	if err := api.ReadJSON(req, &body); err != nil {
		return err
	}
	if body.State != "home" && body.State != "away" && body.State != "off" {
		return api.Validation("state", "State must be home, away or off.")
	}
	if body.DeviceID == "" || len(body.DeviceID) > 64 {
		return api.Validation("deviceId", "deviceId is required.")
	}
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, _, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	c := r.conns[h.ID]
	if c == nil {
		return api.Err(503, "HUB_OFFLINE", "The hub is not connected.")
	}
	c.send(api.Control{Type: "presence", UID: p.UID, DeviceID: body.DeviceID, State: body.State, TS: time.Now().Unix()})
	w.WriteHeader(204)
	return nil
}
