variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/ui
  default = "v2.59.0"
}
variable "UPSTREAM_COMMIT" {
  default = "2b3289e4b8e39b58e229267ca700ce1dc9fe12c3"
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
