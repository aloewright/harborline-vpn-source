package types

const (
	// ClientHeader is the header used to identify the client
	ClientHeader = "x-nb-client"
	// ClientHeaderValue is the value of the ClientHeader
	ClientHeaderValue = "netbird"
	// GetURLPath is the path for the GetURL request
	GetURLPath = "/upload-url"

	// DefaultBundleURL is the upload service used when a caller names none. It
	// is empty: a bundle holds logs and network state, so it leaves the machine
	// only for a service the operator names.
	DefaultBundleURL = ""
)

// GetURLResponse is the response for the GetURL request
type GetURLResponse struct {
	URL string
	Key string
}
