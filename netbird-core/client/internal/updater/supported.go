package updater

// isAutoUpdateSupported reports whether the daemon may install a release by
// itself. The installer only knows the upstream release packages, and those
// would replace this build, so it is off on every platform.
func isAutoUpdateSupported() bool {
	return false
}
