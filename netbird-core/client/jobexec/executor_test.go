package jobexec

import (
	"context"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/netbirdio/netbird/client/internal/debug"
)

// A job that names no upload URL has no destination. It must fail with
// ErrNoUploadService straight away, not after the wait it was asked for.
func TestBundleJobWithoutUploadURL(t *testing.T) {
	start := time.Now()

	key, err := NewExecutor().BundleJob(context.Background(), debug.GeneratorDependencies{}, debug.BundleConfig{}, time.Minute, "https://management.example", "")

	require.ErrorIs(t, err, debug.ErrNoUploadService)
	assert.Empty(t, key, "no upload key may be returned without an upload")
	assert.Less(t, time.Since(start), 5*time.Second, "a job with no destination must fail before its wait")
}
