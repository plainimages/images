variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/temporal
  default = "v1.32.3"
}
variable "UPSTREAM_COMMIT" {
  default = "c8674d7ed1aca1ffa9836bfb66e39e9d35c7745f"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/temporalio/temporal"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/temporal-server:${UPSTREAM_TAG}"]
}
