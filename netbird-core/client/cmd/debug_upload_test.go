package cmd

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestRequireUploadURL(t *testing.T) {
	tests := []struct {
		name    string
		upload  bool
		url     string
		wantErr bool
	}{
		{name: "no upload requested", upload: false, url: ""},
		{name: "upload without a url", upload: true, url: "", wantErr: true},
		{name: "upload with a url", upload: true, url: "https://upload.example/upload-url"},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			previousFlag, previousURL := uploadBundleFlag, uploadBundleURLFlag
			t.Cleanup(func() { uploadBundleFlag, uploadBundleURLFlag = previousFlag, previousURL })
			uploadBundleFlag, uploadBundleURLFlag = tc.upload, tc.url

			err := requireUploadURL()

			if tc.wantErr {
				assert.Error(t, err)
				return
			}
			assert.NoError(t, err)
		})
	}
}

// A non-empty flag default would send every `debug bundle -U` to that service.
func TestUploadBundleURLFlagHasNoDefault(t *testing.T) {
	for _, command := range []string{"bundle", "for"} {
		t.Run(command, func(t *testing.T) {
			sub, _, err := debugCmd.Find([]string{command})
			require.NoError(t, err)

			flag := sub.Flags().Lookup("upload-bundle-url")
			require.NotNil(t, flag, "the upload URL flag must exist")
			assert.Empty(t, flag.DefValue, "no upload service may be built in as the flag default")
		})
	}
}
