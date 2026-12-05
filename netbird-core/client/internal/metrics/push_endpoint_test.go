package metrics

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"sync/atomic"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// unsetEnv removes key for the test and restores its previous value afterwards.
func unsetEnv(t *testing.T, key string) {
	t.Helper()
	t.Setenv(key, "")
	require.NoError(t, os.Unsetenv(key))
}

// No destination is built in, so a push asked for by the environment, by the
// management server or by forced sending must not start without one.
func TestStartPush_WithoutOperatorEndpointStartsNothing(t *testing.T) {
	unsetEnv(t, EnvMetricsServerURL)
	unsetEnv(t, EnvMetricsConfigURL)
	unsetEnv(t, EnvMetricsPushEnabled)
	unsetEnv(t, EnvMetricsForceSending)

	cm := NewClientMetrics(AgentInfo{Version: "1.0.0"})
	t.Cleanup(cm.StopPush)

	cm.StartPush(context.Background(), PushConfigFromEnv())
	assert.Nil(t, cm.push.Load(), "a push requested by the environment must not start without a destination")

	cm.UpdatePushFromMgm(context.Background(), true)
	assert.Nil(t, cm.push.Load(), "a push requested by management must not start without a destination")

	t.Setenv(EnvMetricsForceSending, "true")
	cm.StartPush(context.Background(), PushConfigFromEnv())
	assert.Nil(t, cm.push.Load(), "forced sending must not fall back to a built-in destination")
}

// Forced sending used to fall back to a built-in server when none was given.
func TestNewPush_ForceSendingWithoutAddressSkipsPush(t *testing.T) {
	push, err := NewPush(&mockMetrics{exportData: "test_metric 1\n"}, &mockConfigProvider{}, PushConfig{ForceSending: true}, "1.0.0")
	require.NoError(t, err)

	pushURL, _ := push.resolve(context.Background())
	assert.Empty(t, pushURL, "forced sending without a server address must have nowhere to push")
}

func TestStartPush_SendsToOperatorServer(t *testing.T) {
	var pushCount atomic.Int32
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		pushCount.Add(1)
		w.WriteHeader(http.StatusNoContent)
	}))
	t.Cleanup(server.Close)

	unsetEnv(t, EnvMetricsConfigURL)
	unsetEnv(t, EnvMetricsForceSending)
	t.Setenv(EnvMetricsServerURL, server.URL)
	t.Setenv(EnvMetricsInterval, "50ms")

	cm := NewClientMetrics(AgentInfo{Version: "1.0.0"})
	t.Cleanup(cm.StopPush)
	cm.RecordLoginDuration(context.Background(), time.Second, true)

	cm.StartPush(context.Background(), PushConfigFromEnv())
	require.NotNil(t, cm.push.Load(), "a push must start for an operator-set server")

	require.Eventually(t, func() bool {
		return pushCount.Load() >= 1
	}, 2*time.Second, 10*time.Millisecond, "metrics must reach the operator-set server")
}
