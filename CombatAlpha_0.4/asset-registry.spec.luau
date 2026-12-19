for name, entry in Registry.Weapons do
	assert(not Registry.approved(name))
	entry.Enabled = true
	assert(not Registry.approved(name))
	entry.SourceUrl = "https://example.invalid/unverified"
	entry.License = "review test"
	entry.ReviewedBy = "test reviewer"
	assert(not Registry.approved(name))
	-- Synthetic URL tests parsing only, never used in the shipped registry.
	entry.SourceUrl = "https://create.roblox.com/store/asset/1"
	assert(Registry.approved(name) == "Approved_" .. name)
	entry.Kit = "Untrusted"
	assert(not Registry.approved(name))
end
assert(not Registry.approved("Invented"))
print("Passed disabled asset registry, provenance prerequisites and kit allowlist")
