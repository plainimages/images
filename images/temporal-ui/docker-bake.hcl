variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/ui
  default = "v2.61.0"
}
variable "UPSTREAM_COMMIT" {
  default = "c6d1aa5241bad0651215c935ba18fcca237f8733"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/temporalio/ui"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/temporal-ui:${UPSTREAM_TAG}"]
}
