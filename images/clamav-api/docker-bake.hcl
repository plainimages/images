variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=DevHatRo/ClamAV-API
  default = "v2.0.3"
}
variable "UPSTREAM_COMMIT" {
  default = "411f21fb9a16f22c780540665f9af0140c13e17e"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/DevHatRo/ClamAV-API"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
    GO_IMAGE        = "registry.gitlab.com/pm-group9694646/plainimages/go:1.27"
  }
  tags = ["ghcr.io/plainimages/clamav-api:${UPSTREAM_TAG}"]
}
